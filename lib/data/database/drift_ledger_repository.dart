import 'dart:convert';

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
  final List<String> loadWarnings = [];

  Future<void> close() => _db.close();

  // ------------------------------------------------------------------ reads

  @override
  Future<BackupData> loadData() async {
    loadWarnings.clear();

    List<T> rows<T, R>(List<R> source, T Function(R) map, String label) {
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
        loadWarnings.add('$skipped unreadable $label record(s) were skipped.');
      }
      return out;
    }

    List<T> docs<T>(
      List<String> json,
      T Function(Map<String, dynamic>) from,
      String label,
    ) => rows<T, String>(
      json,
      (s) => from(jsonDecode(s) as Map<String, dynamic>),
      label,
    );

    final accounts = await _db.select(_db.accounts).get();
    final categories = await _db.select(_db.categories).get();
    final txs = await (_db.select(
      _db.transactions,
    )..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
    final budgets = await _db.select(_db.budgets).get();
    final settings = await loadSettings();

    return BackupData(
      accounts: rows(accounts, _toAccount, 'account'),
      categories: rows(categories, _toCategory, 'category'),
      transactions: rows(txs, _toTransaction, 'transaction'),
      budgets: rows(budgets, _toBudget, 'budget'),
      goals: docs(
        (await _db.select(_db.goals).get()).map((r) => r.data).toList(),
        SavingsGoal.fromJson,
        'goal',
      ),
      subscriptions: docs(
        (await _db.select(_db.subscriptions).get()).map((r) => r.data).toList(),
        Subscription.fromJson,
        'subscription',
      ),
      loans: docs(
        (await _db.select(_db.loans).get()).map((r) => r.data).toList(),
        LoanItem.fromJson,
        'loan',
      ),
      billSplits: docs(
        (await _db.select(_db.billSplits).get()).map((r) => r.data).toList(),
        BillSplit.fromJson,
        'bill split',
      ),
      assets: docs(
        (await _db.select(_db.assets).get()).map((r) => r.data).toList(),
        AssetItem.fromJson,
        'asset',
      ),
      templates: docs(
        (await _db.select(_db.templates).get()).map((r) => r.data).toList(),
        TransactionTemplate.fromJson,
        'template',
      ),
      currency: settings[SettingKeys.currency],
      currencySymbol: settings[SettingKeys.currencySymbol],
    );
  }

  @override
  Future<Map<String, String>> loadSettings() async {
    final rows = await _db.select(_db.appSettings).get();
    return {for (final r in rows) r.settingKey: r.settingValue};
  }

  @override
  Future<void> setSetting(String key, String value) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(settingKey: key, settingValue: value),
        );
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
      await _db
          .into(_db.transactions)
          .insertOnConflictUpdate(_txCompanion(updated));
      await _applyDeltas(
        combineDeltas([
          balanceDeltasMinor(previous, reverse: true),
          balanceDeltasMinor(updated),
        ]),
      );
    });
  }

  @override
  Future<void> removeTransaction(TransactionItem tx) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.transactions,
      )..where((t) => t.id.equals(tx.id))).go();
      await _applyDeltas(balanceDeltasMinor(tx, reverse: true));
    });
  }

  @override
  Future<void> removeTransactions(List<TransactionItem> items) {
    return _db.transaction(() async {
      for (final t in items) {
        await removeTransaction(t);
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
        final j = jsonDecode(r.data) as Map<String, dynamic>;
        if (j['categoryId'] == fromId) {
          j['categoryId'] = intoId;
          await (_db.update(_db.subscriptions)..where((x) => x.id.equals(r.id)))
              .write(SubscriptionsCompanion(data: Value(jsonEncode(j))));
        }
      }
      for (final r in await _db.select(_db.templates).get()) {
        final j = jsonDecode(r.data) as Map<String, dynamic>;
        if (j['categoryId'] == fromId) {
          j['categoryId'] = intoId;
          await (_db.update(_db.templates)..where((x) => x.id.equals(r.id)))
              .write(TemplatesCompanion(data: Value(jsonEncode(j))));
        }
      }
      for (final b in await _db.select(_db.budgets).get()) {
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
  ) => _db.transaction(() async {
    for (final e in docs.entries) {
      await upsertDoc(kind, e.key, e.value);
    }
  });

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
      for (final a in d.accounts) {
        await upsertAccount(a);
      }
      for (final c in d.categories) {
        await _upsertCategory(c);
      }
      await _db.batch(
        (b) => b.insertAll(
          _db.transactions,
          d.transactions.map(_txCompanion).toList(),
        ),
      );
      for (final b in d.budgets) {
        await upsertBudget(b);
      }
      for (final e in d.goals) {
        await upsertDoc(DocKind.goals, e.id, e.toJson());
      }
      for (final e in d.subscriptions) {
        await upsertDoc(DocKind.subscriptions, e.id, e.toJson());
      }
      for (final e in d.loans) {
        await upsertDoc(DocKind.loans, e.id, e.toJson());
      }
      for (final e in d.billSplits) {
        await upsertDoc(DocKind.billSplits, e.id, e.toJson());
      }
      for (final e in d.assets) {
        await upsertDoc(DocKind.assets, e.id, e.toJson());
      }
      for (final e in d.templates) {
        await upsertDoc(DocKind.templates, e.id, e.toJson());
      }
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
