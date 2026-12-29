import 'dart:convert';

import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/data/backup_codec.dart';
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

/// Reference implementation of [LedgerRepository] (used by tests). Stores
/// everything as JSON so it round-trips like a real database.
class InMemoryLedgerRepository implements LedgerRepository {
  final Map<String, Map<String, dynamic>> _accounts = {};
  final Map<String, Map<String, dynamic>> _categories = {};
  final Map<String, Map<String, dynamic>> _transactions = {};
  final Map<String, Map<String, dynamic>> _budgets = {};
  final Map<DocKind, Map<String, Map<String, dynamic>>> _docs = {
    for (final k in DocKind.values) k: {},
  };
  final Map<String, String> _settings = {};

  @override
  final List<LoadWarning> loadWarnings = [];

  Map<String, dynamic> _copy(Map<String, dynamic> m) =>
      jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

  @override
  Future<BackupData> loadData() async {
    List<T> docs<T>(DocKind k, T Function(Map<String, dynamic>) f) =>
        _docs[k]!.values.map((j) => f(_copy(j))).toList();
    final txs =
        _transactions.values
            .map((j) => TransactionItem.fromJson(_copy(j)))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return BackupData(
      accounts: _accounts.values
          .map((j) => Account.fromJson(_copy(j)))
          .toList(),
      categories: _categories.values
          .map((j) => Category.fromJson(_copy(j)))
          .toList(),
      transactions: txs,
      budgets: _budgets.values.map((j) => Budget.fromJson(_copy(j))).toList(),
      goals: docs(DocKind.goals, SavingsGoal.fromJson),
      subscriptions: docs(DocKind.subscriptions, Subscription.fromJson),
      loans: docs(DocKind.loans, LoanItem.fromJson),
      billSplits: docs(DocKind.billSplits, BillSplit.fromJson),
      assets: docs(DocKind.assets, AssetItem.fromJson),
      templates: docs(DocKind.templates, TransactionTemplate.fromJson),
      currency: _settings[SettingKeys.currency],
      currencySymbol: _settings[SettingKeys.currencySymbol],
    );
  }

  @override
  Future<Map<String, String>> loadSettings({
    bool includeSnapshot = true,
  }) async {
    final copy = Map.of(_settings);
    if (!includeSnapshot) copy.remove(SettingKeys.preRestoreSnapshot);
    return copy;
  }

  @override
  Future<String?> getSetting(String key) async => _settings[key];

  @override
  Future<bool> hasSetting(String key) async =>
      (_settings[key] ?? '').isNotEmpty;

  @override
  Future<void> setSetting(String key, String value) async =>
      _settings[key] = value;

  @override
  Future<void> setSettings(Map<String, String> entries) async {
    final backup = Map.of(_settings);
    try {
      for (final e in entries.entries) {
        await setSetting(e.key, e.value);
      }
    } catch (_) {
      _settings
        ..clear()
        ..addAll(backup);
      rethrow;
    }
  }

  // ----------------------------------------------------------- transactions

  /// Applies deltas to a *copy*, so a failure leaves the real data untouched.
  Map<String, Map<String, dynamic>> _withDeltas(Map<String, int> deltas) {
    final next = {for (final e in _accounts.entries) e.key: _copy(e.value)};
    deltas.forEach((id, d) {
      final a = next[id];
      if (a == null) throw StateError('Unknown account "$id"');
      final minor = Money.toMinor((a['balance'] as num).toDouble()) + d;
      a['balance'] = Money.fromMinor(minor);
    });
    return next;
  }

  void _checkAccounts(TransactionItem t) {
    if (!_accounts.containsKey(t.accountId) ||
        (t.toAccountId != null && !_accounts.containsKey(t.toAccountId))) {
      throw StateError('Transaction "${t.id}" references a missing account');
    }
  }

  @override
  Future<void> insertTransactions(List<TransactionItem> items) async {
    for (final t in items) {
      _checkAccounts(t);
    }
    final accounts = _withDeltas(combineDeltas(items.map(balanceDeltasMinor)));
    _accounts
      ..clear()
      ..addAll(accounts);
    for (final t in items) {
      _transactions[t.id] = _copy(t.toJson());
    }
  }

  @override
  Future<void> replaceTransaction(
    TransactionItem previous,
    TransactionItem updated,
  ) async {
    final existingJson = _transactions[updated.id];
    if (existingJson == null) {
      throw StateError('Transaction "${updated.id}" does not exist');
    }
    final storedPrevious = TransactionItem.fromJson(_copy(existingJson));
    _checkAccounts(updated);
    final accounts = _withDeltas(
      combineDeltas([
        balanceDeltasMinor(storedPrevious, reverse: true),
        balanceDeltasMinor(updated),
      ]),
    );
    _accounts
      ..clear()
      ..addAll(accounts);
    _transactions[updated.id] = _copy(updated.toJson());
  }

  @override
  Future<void> removeTransactions(List<TransactionItem> items) async {
    final ids = {for (final t in items) t.id};
    final stored = <TransactionItem>[];
    for (final id in ids) {
      final json = _transactions[id];
      if (json != null) stored.add(TransactionItem.fromJson(_copy(json)));
    }
    if (stored.isEmpty) return;
    final accounts = _withDeltas(
      combineDeltas(stored.map((t) => balanceDeltasMinor(t, reverse: true))),
    );
    _accounts
      ..clear()
      ..addAll(accounts);
    for (final t in stored) {
      _transactions.remove(t.id);
    }
  }

  @override
  Future<void> removeTransaction(TransactionItem tx) async {
    final existingJson = _transactions[tx.id];
    if (existingJson == null) return;
    final stored = TransactionItem.fromJson(_copy(existingJson));
    final accounts = _withDeltas(balanceDeltasMinor(stored, reverse: true));
    _accounts
      ..clear()
      ..addAll(accounts);
    _transactions.remove(tx.id);
  }

  // --------------------------------------------------------------- accounts

  @override
  Future<void> upsertAccount(Account account) async =>
      _accounts[account.id] = _copy(account.toJson());

  @override
  Future<void> deleteAccount(String id) async {
    final used = _transactions.values.any(
      (t) => t['accountId'] == id || t['toAccountId'] == id,
    );
    if (used) throw StateError('Account "$id" still has transactions');
    _accounts.remove(id);
  }

  // ------------------------------------------------------------- categories

  @override
  Future<void> upsertCategory(Category category) async =>
      _categories[category.id] = _copy(category.toJson());

  @override
  Future<void> mergeCategory({
    required String fromId,
    required String intoId,
    Category? ensureTarget,
  }) async {
    if (ensureTarget != null && !_categories.containsKey(intoId)) {
      _categories[intoId] = _copy(ensureTarget.toJson());
    }
    if (!_categories.containsKey(intoId)) {
      throw StateError('Target category "$intoId" does not exist');
    }
    for (final t in _transactions.values) {
      if (t['categoryId'] == fromId) t['categoryId'] = intoId;
    }
    for (final kind in [DocKind.subscriptions, DocKind.templates]) {
      for (final d in _docs[kind]!.values) {
        if (d['categoryId'] == fromId) d['categoryId'] = intoId;
      }
    }
    for (final b in _budgets.values) {
      final ids = (b['categoryIds'] as List).cast<String>();
      if (ids.contains(fromId)) {
        b['categoryIds'] = ids
            .map((c) => c == fromId ? intoId : c)
            .toSet()
            .toList();
      }
    }
    _categories.remove(fromId);
  }

  // ---------------------------------------------------------------- budgets

  @override
  Future<void> upsertBudget(Budget budget) async =>
      _budgets[budget.id] = _copy(budget.toJson());

  @override
  Future<void> deleteBudget(String id) async => _budgets.remove(id);

  // -------------------------------------------------------------------- docs

  @override
  Future<void> upsertDoc(
    DocKind kind,
    String id,
    Map<String, dynamic> json,
  ) async => _docs[kind]![id] = _copy(json);

  @override
  Future<void> upsertDocs(
    DocKind kind,
    Map<String, Map<String, dynamic>> docs,
  ) async {
    final copies = {for (final e in docs.entries) e.key: _copy(e.value)};
    _docs[kind]!.addAll(copies);
  }

  @override
  Future<void> deleteDoc(DocKind kind, String id) async =>
      _docs[kind]!.remove(id);

  // ---------------------------------------------------------------- bulk ops

  @override
  Future<void> replaceAll(BackupData d, {String? undoSnapshot}) async {
    final accountIds = d.accounts.map((a) => a.id).toSet();
    for (final t in d.transactions) {
      if (!accountIds.contains(t.accountId) ||
          (t.toAccountId != null && !accountIds.contains(t.toAccountId))) {
        throw StateError('Transaction "${t.id}" references a missing account');
      }
    }
    await clearData();
    for (final a in d.accounts) {
      _accounts[a.id] = _copy(a.toJson());
    }
    for (final c in d.categories) {
      _categories[c.id] = _copy(c.toJson());
    }
    for (final t in d.transactions) {
      _transactions[t.id] = _copy(t.toJson());
    }
    for (final b in d.budgets) {
      _budgets[b.id] = _copy(b.toJson());
    }
    void docs(
      DocKind k,
      Iterable<Map<String, dynamic>> js,
      String Function(Map<String, dynamic>) id,
    ) {
      for (final j in js) {
        _docs[k]![id(j)] = _copy(j);
      }
    }

    docs(
      DocKind.goals,
      d.goals.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    docs(
      DocKind.subscriptions,
      d.subscriptions.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    docs(
      DocKind.loans,
      d.loans.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    docs(
      DocKind.billSplits,
      d.billSplits.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    docs(
      DocKind.assets,
      d.assets.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    docs(
      DocKind.templates,
      d.templates.map((e) => e.toJson()),
      (j) => j['id'] as String,
    );
    if (d.currency != null) _settings[SettingKeys.currency] = d.currency!;
    if (d.currencySymbol != null) {
      _settings[SettingKeys.currencySymbol] = d.currencySymbol!;
    }
    if (undoSnapshot != null) {
      _settings[SettingKeys.preRestoreSnapshot] = undoSnapshot;
    }
  }

  @override
  Future<void> clearData({String? undoSnapshot}) async {
    _accounts.clear();
    _categories.clear();
    _transactions.clear();
    _budgets.clear();
    for (final m in _docs.values) {
      m.clear();
    }
    for (final k in const [
      SettingKeys.accountOrder,
      SettingKeys.categoryOrder,
      SettingKeys.budgetOrder,
      SettingKeys.goalOrder,
    ]) {
      _settings.remove(k);
    }
    if (undoSnapshot != null) {
      _settings[SettingKeys.preRestoreSnapshot] = undoSnapshot;
    }
  }
}
