import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';

import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/balance_effects.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

/// SQLite (Drift) implementation of [LedgerRepository].
///
/// Every multi-step write runs inside `db.transaction`, so a transaction row
/// and the balance changes it causes either both happen or neither does.
class DriftLedgerRepository implements LedgerRepository {
  DriftLedgerRepository(this._db);

  final AppDatabase _db;

  /// Rows that could not be read (shown to the user once at startup).
  @override
  final List<LoadWarning> loadWarnings = [];

  Future<void> close() => _db.close();

  // ------------------------------------------------------------------ reads

  @override
  Future<BackupData> loadData() async {
    loadWarnings.clear();

    List<T> rows<T, R>(
      List<R> source,
      T Function(R) map,
      String collectionKey,
    ) {
      final out = <T>[];
      var skipped = 0;
      for (final r in source) {
        try {
          out.add(map(r));
        } catch (_) {
          skipped++;
        }
      }
      if (skipped > 0) {
        loadWarnings.add(
          LoadWarning(collectionKey: collectionKey, count: skipped),
        );
      }
      return out;
    }

    List<T> docs<T>(
      List<String> json,
      T Function(Map<String, dynamic>) from,
      String collectionKey,
    ) => rows<T, String>(
      json,
      (s) => from(jsonDecode(s) as Map<String, dynamic>),
      collectionKey,
    );

    final results = await Future.wait<Object>([
      _db.select(_db.accounts).get(),
      _db.select(_db.categories).get(),
      (_db.select(
        _db.transactions,
      )..orderBy([(t) => OrderingTerm.desc(t.date)])).get(),
      _db.select(_db.budgets).get(),
      _db.select(_db.goals).get(),
      _db.select(_db.subscriptions).get(),
      _db.select(_db.loans).get(),
      _db.select(_db.billSplits).get(),
      _db.select(_db.assets).get(),
      _db.select(_db.templates).get(),
      (_db.select(_db.appSettings)..where(
            (s) => s.settingKey.isIn([
              SettingKeys.currency,
              SettingKeys.currencySymbol,
            ]),
          ))
          .get(),
    ]);
    final accounts = results[0] as List<AccountRow>;
    final categories = results[1] as List<CategoryRow>;
    final txs = results[2] as List<TransactionRow>;
    final budgets = results[3] as List<BudgetRow>;
    final goalRows = results[4] as List<GoalRow>;
    final subRows = results[5] as List<SubscriptionRow>;
    final loanRows = results[6] as List<LoanRow>;
    final splitRows = results[7] as List<BillSplitRow>;
    final assetRows = results[8] as List<AssetRow>;
    final templateRows = results[9] as List<TemplateRow>;
    final settingRows = results[10] as List<SettingRow>;
    final settings = {
      for (final r in settingRows) r.settingKey: r.settingValue,
    };

    return BackupData(
      accounts: rows(accounts, _toAccount, 'accounts'),
      categories: rows(categories, _toCategory, 'categories'),
      transactions: rows(txs, _toTransaction, 'transactions'),
      budgets: rows(budgets, _toBudget, 'budgets'),
      goals: docs(
        goalRows.map((r) => r.data).toList(),
        SavingsGoal.fromJson,
        'goals',
      ),
      subscriptions: docs(
        subRows.map((r) => r.data).toList(),
        Subscription.fromJson,
        'subscriptions',
      ),
      loans: docs(
        loanRows.map((r) => r.data).toList(),
        LoanItem.fromJson,
        'loans',
      ),
      billSplits: docs(
        splitRows.map((r) => r.data).toList(),
        BillSplit.fromJson,
        'billSplits',
      ),
      assets: docs(
        assetRows.map((r) => r.data).toList(),
        AssetItem.fromJson,
        'assets',
      ),
      templates: docs(
        templateRows.map((r) => r.data).toList(),
        TransactionTemplate.fromJson,
        'templates',
      ),
      currency: settings[SettingKeys.currency],
      currencySymbol: settings[SettingKeys.currencySymbol],
    );
  }

  @override
  Future<Map<String, String>> loadSettings({
    bool includeSnapshot = true,
  }) async {
    final query = _db.select(_db.appSettings);
    if (!includeSnapshot) {
      query.where(
        (s) => s.settingKey.isNotValue(SettingKeys.preRestoreSnapshot),
      );
    }
    final rows = await query.get();
    return {for (final r in rows) r.settingKey: r.settingValue};
  }

  @override
  Future<String?> getSetting(String key) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.settingKey.equals(key))).getSingleOrNull();
    return row?.settingValue;
  }

  @override
  Future<bool> hasSetting(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM app_settings WHERE setting_key = ? AND length(setting_value) > 0 LIMIT 1',
          variables: [Variable.withString(key)],
          readsFrom: {_db.appSettings},
        )
        .get();
    return rows.isNotEmpty;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(settingKey: key, settingValue: value),
        );
  }

  @override
  Future<void> setSettings(Map<String, String> entries) {
    if (entries.isEmpty) return Future.value();
    return _db.transaction(() async {
      await _db.batch((b) {
        b.insertAllOnConflictUpdate(_db.appSettings, [
          for (final e in entries.entries)
            AppSettingsCompanion.insert(
              settingKey: e.key,
              settingValue: e.value,
            ),
        ]);
      });
    });
  }

  // ----------------------------------------------------------- transactions

  Future<void> _applyDeltas(Map<String, int> deltas) async {
    for (final e in deltas.entries) {
      final changed = await _db.customUpdate(
        'UPDATE accounts SET balance_minor = balance_minor + ? WHERE id = ?',
        variables: [Variable.withInt(e.value), Variable.withString(e.key)],
        updates: {_db.accounts},
      );
      if (changed == 0) throw StateError('Unknown account "${e.key}"');
    }
  }

  @override
  Future<void> insertTransactions(List<TransactionItem> items) {
    if (items.isEmpty) return Future.value();
    return _db.transaction(() async {
      await _db.batch(
        (b) => b.insertAll(_db.transactions, items.map(_txCompanion).toList()),
      );
      await _applyDeltas(combineDeltas(items.map(balanceDeltasMinor)));
    });
  }

  @override
  Future<void> replaceTransaction(
    TransactionItem previous,
    TransactionItem updated,
  ) {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.transactions,
      )..where((t) => t.id.equals(updated.id))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Transaction "${updated.id}" does not exist');
      }
      final storedPrevious = _toTransaction(existing);
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(updated.id))).write(_txCompanion(updated));
      await _applyDeltas(
        combineDeltas([
          balanceDeltasMinor(storedPrevious, reverse: true),
          balanceDeltasMinor(updated),
        ]),
      );
    });
  }

  @override
  Future<void> removeTransaction(TransactionItem tx) {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.transactions,
      )..where((t) => t.id.equals(tx.id))).getSingleOrNull();
      if (existing == null) return;
      final stored = _toTransaction(existing);
      await (_db.delete(
        _db.transactions,
      )..where((t) => t.id.equals(tx.id))).go();
      await _applyDeltas(balanceDeltasMinor(stored, reverse: true));
    });
  }

  @override
  Future<void> removeTransactions(List<TransactionItem> items) {
    if (items.isEmpty) return Future.value();
    final ids = {for (final t in items) t.id}.toList();
    return _db.transaction(() async {
      final deltas = <Map<String, int>>[];
      const chunkSize = 500;
      for (var i = 0; i < ids.length; i += chunkSize) {
        final end = (i + chunkSize < ids.length) ? i + chunkSize : ids.length;
        final chunk = ids.sublist(i, end);
        final existing = await (_db.select(
          _db.transactions,
        )..where((t) => t.id.isIn(chunk))).get();
        if (existing.isEmpty) continue;
        final deleteIds = existing.map((r) => r.id).toList();
        await (_db.delete(
          _db.transactions,
        )..where((t) => t.id.isIn(deleteIds))).go();
        for (final row in existing) {
          deltas.add(balanceDeltasMinor(_toTransaction(row), reverse: true));
        }
      }
      if (deltas.isNotEmpty) {
        await _applyDeltas(combineDeltas(deltas));
      }
    });
  }

  // --------------------------------------------------------------- accounts

  @override
  Future<void> upsertAccount(Account a) async {
    // insertOnConflictUpdate (not "replace"): REPLACE deletes the row first,
    // which would violate the foreign keys of its transactions.
    await _db
        .into(_db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion.insert(
            id: a.id,
            name: a.name,
            type: a.type.name,
            colorValue: a.colorValue,
            iconCode: a.iconCode,
            balanceMinor: Value(Money.toMinor(a.balance)),
            isExcludedFromTotal: Value(a.isExcludedFromTotal),
          ),
        );
  }

  @override
  Future<void> deleteAccount(String id) async {
    final used =
        await (_db.select(_db.transactions)
              ..where((t) => t.accountId.equals(id) | t.toAccountId.equals(id))
              ..limit(1))
            .get();
    if (used.isNotEmpty) {
      throw StateError('Account "$id" still has transactions');
    }
    await (_db.delete(_db.accounts)..where((a) => a.id.equals(id))).go();
  }

  // ------------------------------------------------------------- categories

  Future<void> _upsertCategory(Category c) => _db
      .into(_db.categories)
      .insertOnConflictUpdate(
        CategoriesCompanion.insert(
          id: c.id,
          name: c.name,
          iconCode: c.iconCode,
          colorValue: c.colorValue,
          isIncome: Value(c.isIncome),
          isDefault: Value(c.isDefault),
        ),
      );

  @override
  Future<void> upsertCategory(Category c) => _upsertCategory(c);

  @override
  Future<void> mergeCategory({
    required String fromId,
    required String intoId,
    Category? ensureTarget,
  }) {
    return _db.transaction(() async {
      Future<CategoryRow?> find(String id) => (_db.select(
        _db.categories,
      )..where((c) => c.id.equals(id))).getSingleOrNull();

      if (ensureTarget != null && await find(intoId) == null) {
        await _upsertCategory(ensureTarget);
      }
      if (await find(intoId) == null) {
        throw StateError('Target category "$intoId" does not exist');
      }

      await (_db.update(_db.transactions)
            ..where((t) => t.categoryId.equals(fromId)))
          .write(TransactionsCompanion(categoryId: Value(intoId)));

      for (final r in await _db.select(_db.subscriptions).get()) {
        try {
          final j = jsonDecode(r.data) as Map<String, dynamic>;
          if (j['categoryId'] == fromId) {
            j['categoryId'] = intoId;
            await (_db.update(_db.subscriptions)
                  ..where((x) => x.id.equals(r.id)))
                .write(SubscriptionsCompanion(data: Value(jsonEncode(j))));
          }
        } catch (e) {
          developer.log(
            'Skipping unreadable subscription "${r.id}" during mergeCategory: $e',
            name: 'coinpath',
          );
        }
      }
      for (final r in await _db.select(_db.templates).get()) {
        try {
          final j = jsonDecode(r.data) as Map<String, dynamic>;
          if (j['categoryId'] == fromId) {
            j['categoryId'] = intoId;
            await (_db.update(_db.templates)..where((x) => x.id.equals(r.id)))
                .write(TemplatesCompanion(data: Value(jsonEncode(j))));
          }
        } catch (e) {
          developer.log(
            'Skipping unreadable template "${r.id}" during mergeCategory: $e',
            name: 'coinpath',
          );
        }
      }
      for (final b in await _db.select(_db.budgets).get()) {
        try {
          final ids = (jsonDecode(b.categoryIdsJson) as List).cast<String>();
          if (ids.contains(fromId)) {
            // De-duplicate; never leave it empty (empty would mean "all categories").
            final merged = ids
                .map((c) => c == fromId ? intoId : c)
                .toSet()
                .toList();
            await (_db.update(
              _db.budgets,
            )..where((x) => x.id.equals(b.id))).write(
              BudgetsCompanion(categoryIdsJson: Value(jsonEncode(merged))),
            );
          }
        } catch (e) {
          developer.log(
            'Skipping unreadable budget "${b.id}" during mergeCategory: $e',
            name: 'coinpath',
          );
        }
      }
      await (_db.delete(
        _db.categories,
      )..where((c) => c.id.equals(fromId))).go();
    });
  }

  // ---------------------------------------------------------------- budgets

  @override
  Future<void> upsertBudget(Budget b) async {
    await _db
        .into(_db.budgets)
        .insertOnConflictUpdate(
          BudgetsCompanion.insert(
            id: b.id,
            name: b.name,
            limitMinor: Money.toMinor(b.limitAmount),
            period: b.period.name,
            createdAt: b.createdAt,
            categoryIdsJson: Value(jsonEncode(b.categoryIds)),
            rolloverEnabled: Value(b.rolloverEnabled),
            rolloverMinor: Value(Money.toMinor(b.rolloverAmount)),
          ),
        );
  }

  @override
  Future<void> deleteBudget(String id) async {
    await (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();
  }

  // -------------------------------------------------------------------- docs

  @override
  Future<void> upsertDoc(
    DocKind kind,
    String id,
    Map<String, dynamic> json,
  ) async {
    final data = jsonEncode(json);
    switch (kind) {
      case DocKind.goals:
        await _db
            .into(_db.goals)
            .insertOnConflictUpdate(GoalsCompanion.insert(id: id, data: data));
      case DocKind.subscriptions:
        await _db
            .into(_db.subscriptions)
            .insertOnConflictUpdate(
              SubscriptionsCompanion.insert(id: id, data: data),
            );
      case DocKind.loans:
        await _db
            .into(_db.loans)
            .insertOnConflictUpdate(LoansCompanion.insert(id: id, data: data));
      case DocKind.billSplits:
        await _db
            .into(_db.billSplits)
            .insertOnConflictUpdate(
              BillSplitsCompanion.insert(id: id, data: data),
            );
      case DocKind.assets:
        await _db
            .into(_db.assets)
            .insertOnConflictUpdate(AssetsCompanion.insert(id: id, data: data));
      case DocKind.templates:
        await _db
            .into(_db.templates)
            .insertOnConflictUpdate(
              TemplatesCompanion.insert(id: id, data: data),
            );
    }
  }

  @override
  Future<void> upsertDocs(
    DocKind kind,
    Map<String, Map<String, dynamic>> docs,
  ) {
    if (docs.isEmpty) return Future.value();
    return _db.batch((b) {
      switch (kind) {
        case DocKind.goals:
          b.insertAllOnConflictUpdate(_db.goals, [
            for (final e in docs.entries)
              GoalsCompanion.insert(id: e.key, data: jsonEncode(e.value)),
          ]);
        case DocKind.subscriptions:
          b.insertAllOnConflictUpdate(_db.subscriptions, [
            for (final e in docs.entries)
              SubscriptionsCompanion.insert(
                id: e.key,
                data: jsonEncode(e.value),
              ),
          ]);
        case DocKind.loans:
          b.insertAllOnConflictUpdate(_db.loans, [
            for (final e in docs.entries)
              LoansCompanion.insert(id: e.key, data: jsonEncode(e.value)),
          ]);
        case DocKind.billSplits:
          b.insertAllOnConflictUpdate(_db.billSplits, [
            for (final e in docs.entries)
              BillSplitsCompanion.insert(id: e.key, data: jsonEncode(e.value)),
          ]);
        case DocKind.assets:
          b.insertAllOnConflictUpdate(_db.assets, [
            for (final e in docs.entries)
              AssetsCompanion.insert(id: e.key, data: jsonEncode(e.value)),
          ]);
        case DocKind.templates:
          b.insertAllOnConflictUpdate(_db.templates, [
            for (final e in docs.entries)
              TemplatesCompanion.insert(id: e.key, data: jsonEncode(e.value)),
          ]);
      }
    });
  }

  @override
  Future<void> deleteDoc(DocKind kind, String id) async {
    switch (kind) {
      case DocKind.goals:
        await (_db.delete(_db.goals)..where((r) => r.id.equals(id))).go();
      case DocKind.subscriptions:
        await (_db.delete(
          _db.subscriptions,
        )..where((r) => r.id.equals(id))).go();
      case DocKind.loans:
        await (_db.delete(_db.loans)..where((r) => r.id.equals(id))).go();
      case DocKind.billSplits:
        await (_db.delete(_db.billSplits)..where((r) => r.id.equals(id))).go();
      case DocKind.assets:
        await (_db.delete(_db.assets)..where((r) => r.id.equals(id))).go();
      case DocKind.templates:
        await (_db.delete(_db.templates)..where((r) => r.id.equals(id))).go();
    }
  }

  // ---------------------------------------------------------------- bulk ops

  Future<void> _deleteAllData() async {
    // Children first: transactions reference accounts.
    await _db.delete(_db.transactions).go();
    await _db.delete(_db.budgets).go();
    await _db.delete(_db.accounts).go();
    await _db.delete(_db.categories).go();
    await _db.delete(_db.goals).go();
    await _db.delete(_db.subscriptions).go();
    await _db.delete(_db.loans).go();
    await _db.delete(_db.billSplits).go();
    await _db.delete(_db.assets).go();
    await _db.delete(_db.templates).go();
  }

  @override
  Future<void> clearData({String? undoSnapshot}) => _db.transaction(() async {
    await _deleteAllData();
    await (_db.delete(_db.appSettings)..where(
          (s) => s.settingKey.isIn([
            SettingKeys.accountOrder,
            SettingKeys.categoryOrder,
            SettingKeys.budgetOrder,
            SettingKeys.goalOrder,
          ]),
        ))
        .go();
    if (undoSnapshot != null) {
      await setSetting(SettingKeys.preRestoreSnapshot, undoSnapshot);
    }
  });

  @override
  Future<void> replaceAll(BackupData d, {String? undoSnapshot}) {
    return _db.transaction(() async {
      final ids = d.accounts.map((a) => a.id).toSet();
      for (final t in d.transactions) {
        if (!ids.contains(t.accountId) ||
            (t.toAccountId != null && !ids.contains(t.toAccountId))) {
          throw StateError(
            'Transaction "${t.id}" references a missing account',
          );
        }
      }
      await _deleteAllData();
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.accounts, [
          for (final a in d.accounts)
            AccountsCompanion.insert(
              id: a.id,
              name: a.name,
              type: a.type.name,
              colorValue: a.colorValue,
              iconCode: a.iconCode,
              balanceMinor: Value(Money.toMinor(a.balance)),
              isExcludedFromTotal: Value(a.isExcludedFromTotal),
            ),
        ]);
        batch.insertAllOnConflictUpdate(_db.categories, [
          for (final c in d.categories)
            CategoriesCompanion.insert(
              id: c.id,
              name: c.name,
              iconCode: c.iconCode,
              colorValue: c.colorValue,
              isIncome: Value(c.isIncome),
              isDefault: Value(c.isDefault),
            ),
        ]);
        batch.insertAll(
          _db.transactions,
          d.transactions.map(_txCompanion).toList(),
        );
        batch.insertAllOnConflictUpdate(_db.budgets, [
          for (final b in d.budgets)
            BudgetsCompanion.insert(
              id: b.id,
              name: b.name,
              limitMinor: Money.toMinor(b.limitAmount),
              period: b.period.name,
              createdAt: b.createdAt,
              categoryIdsJson: Value(jsonEncode(b.categoryIds)),
              rolloverEnabled: Value(b.rolloverEnabled),
              rolloverMinor: Value(Money.toMinor(b.rolloverAmount)),
            ),
        ]);
        batch.insertAllOnConflictUpdate(_db.goals, [
          for (final e in d.goals)
            GoalsCompanion.insert(id: e.id, data: jsonEncode(e.toJson())),
        ]);
        batch.insertAllOnConflictUpdate(_db.subscriptions, [
          for (final e in d.subscriptions)
            SubscriptionsCompanion.insert(
              id: e.id,
              data: jsonEncode(e.toJson()),
            ),
        ]);
        batch.insertAllOnConflictUpdate(_db.loans, [
          for (final e in d.loans)
            LoansCompanion.insert(id: e.id, data: jsonEncode(e.toJson())),
        ]);
        batch.insertAllOnConflictUpdate(_db.billSplits, [
          for (final e in d.billSplits)
            BillSplitsCompanion.insert(id: e.id, data: jsonEncode(e.toJson())),
        ]);
        batch.insertAllOnConflictUpdate(_db.assets, [
          for (final e in d.assets)
            AssetsCompanion.insert(id: e.id, data: jsonEncode(e.toJson())),
        ]);
        batch.insertAllOnConflictUpdate(_db.templates, [
          for (final e in d.templates)
            TemplatesCompanion.insert(id: e.id, data: jsonEncode(e.toJson())),
        ]);
      });
      if (d.currency != null) {
        await setSetting(SettingKeys.currency, d.currency!);
      }
      if (d.currencySymbol != null) {
        await setSetting(SettingKeys.currencySymbol, d.currencySymbol!);
      }
      if (undoSnapshot != null) {
        await setSetting(SettingKeys.preRestoreSnapshot, undoSnapshot);
      }
    });
  }

  // ----------------------------------------------------------------- mapping

  TransactionsCompanion _txCompanion(TransactionItem t) =>
      TransactionsCompanion.insert(
        id: t.id,
        title: t.title,
        amountMinor: Money.toMinor(t.amount),
        type: t.type.name,
        accountId: t.accountId,
        categoryId: t.categoryId,
        date: t.date,
        toAccountId: Value(t.toAccountId),
        notes: Value(t.notes),
        tagsJson: Value(jsonEncode(t.tags)),
        person: Value(t.person),
        place: Value(t.place),
        hasAttachment: Value(t.hasAttachment),
        isRecurring: Value(t.isRecurring),
      );

  Account _toAccount(AccountRow r) => Account(
    id: r.id,
    name: r.name,
    type: AccountType.values.byName(r.type),
    balance: Money.fromMinor(r.balanceMinor),
    colorValue: r.colorValue,
    iconCode: r.iconCode,
    isExcludedFromTotal: r.isExcludedFromTotal,
  );

  Category _toCategory(CategoryRow r) => Category(
    id: r.id,
    name: r.name,
    iconCode: r.iconCode,
    colorValue: r.colorValue,
    isIncome: r.isIncome,
    isDefault: r.isDefault,
  );

  TransactionItem _toTransaction(TransactionRow r) => TransactionItem(
    id: r.id,
    title: r.title,
    amount: Money.fromMinor(r.amountMinor),
    type: TransactionType.values.byName(r.type),
    accountId: r.accountId,
    toAccountId: r.toAccountId,
    categoryId: r.categoryId,
    date: r.date,
    notes: r.notes,
    tags: (jsonDecode(r.tagsJson) as List).cast<String>(),
    person: r.person,
    place: r.place,
    hasAttachment: r.hasAttachment,
    isRecurring: r.isRecurring,
  );

  Budget _toBudget(BudgetRow r) => Budget(
    id: r.id,
    name: r.name,
    limitAmount: Money.fromMinor(r.limitMinor),
    categoryIds: (jsonDecode(r.categoryIdsJson) as List).cast<String>(),
    period: BudgetPeriod.values.byName(r.period),
    rolloverEnabled: r.rolloverEnabled,
    rolloverAmount: Money.fromMinor(r.rolloverMinor),
    createdAt: r.createdAt,
  );
}
