import 'dart:async';
import 'dart:developer' as developer;
import 'dart:isolate';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/restore_preview.dart';
import 'package:coinpath/app/state/saved_order.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/balance_effects.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

/// Commands only. `state` is an immutable [AppData]; every command builds a new
/// one (so Riverpod notifies and `select` works), then persists the *targeted*
/// change through the [LedgerRepository]. Reads live in `app_providers.dart`
/// and `ledger_math.dart`.
class AppController extends Notifier<AppData> {
  late final LedgerRepository _repo = ref.read(ledgerRepositoryProvider);
  late final String Function() _newId = ref.read(idGeneratorProvider);
  DateTime _now() => ref.read(clockProvider)();
  AppLocalizations get _l10n =>
      lookupSafeAppLocalizations(ref.read(resolvedLocaleProvider));

  @override
  AppData build() => ref.read(initialAppDataProvider);

  // ------------------------------------------------------------ persistence

  Future<void> _writeChain = Future.value();

  /// Writes queued or running.
  int _queued = 0;

  /// Memory may differ from disk; reload once the queue is empty.
  bool _stale = false;

  /// A failed write that the user has not been told about yet.
  bool _unreported = false;

  /// Epoch tracking so writes enqueued during a restore/reset are dropped once
  /// the database is replaced, while writes queued before it still run first.
  int _writeGate = 0;
  int _blockedThrough = -1;

  /// The single serial queue every write goes through. [job] must not throw.
  Future<void> _enqueue(Future<void> Function() job) {
    _queued++;
    return _writeChain = _writeChain.then((_) async {
      await job();
      _queued--;
      await _resyncIfIdle();
    });
  }

  /// Reloading while writes are still queued would hide them from the UI even
  /// though they go on to be saved, so this waits for the last one.
  Future<void> _resyncIfIdle() async {
    if (!_stale || _queued > 0) return;
    try {
      final data = await AppBootstrap.load(_repo);
      // A command issued during the load queued a write; it will reload.
      if (_queued > 0 || !ref.mounted) return;
      state = data;
      _stale = false;
    } catch (e) {
      developer.log('Coinpath: re-sync failed: $e', name: 'coinpath');
    }
    if (_unreported && ref.mounted) {
      _unreported = false;
      ref.read(saveFailureProvider.notifier).report();
    }
  }

  /// Runs [op] after every write queued so far, and holds back writes queued
  /// meanwhile, so a restore can never interleave with ordinary edits. Unlike
  /// [_persist], errors are delivered to the caller.
  Future<T> _exclusive<T>(Future<T> Function(void Function() markReplaced) op) {
    final gate = _writeGate;
    final done = Completer<T>();
    _enqueue(() async {
      try {
        done.complete(
          await op(() {
            if (gate > _blockedThrough) _blockedThrough = gate;
            if (_writeGate <= gate) _writeGate = gate + 1;
          }),
        );
      } catch (e, st) {
        done.completeError(e, st);
      }
    });
    return done.future;
  }

  /// Queues a write and completes with whether it reached the database. If it
  /// failed, memory is re-synced so the UI never shows unsaved data.
  Future<bool> _persist(Future<void> Function() op) async {
    final jobGate = _writeGate;
    var saved = true;
    await _enqueue(() async {
      if (jobGate <= _blockedThrough) {
        // Enqueued before a restore/reset replaced the database: drop it.
        saved = false;
        _stale = true;
        return;
      }
      try {
        await op();
      } catch (e) {
        saved = false;
        _stale = _unreported = true;
        developer.log('Coinpath: write failed: $e', name: 'coinpath');
      }
    });
    return saved;
  }

  Future<void> _setting(String key, String value) =>
      _persist(() => _repo.setSetting(key, value));

  /// Loads the data a restore or reset has just written.
  Future<void> _reload() async {
    _stale = true;
    final data = await AppBootstrap.load(_repo);
    if (!ref.mounted) return;
    state = data;
    // Reload again for edits queued behind this one, or an unreported failure.
    _stale = _unreported || _queued > 1;
  }

  // --------------------------------------------------------------- settings

  void togglePrivacyMode() {
    final next = !state.isPrivacyMode;
    state = state.copyWith(isPrivacyMode: next);
    _setting(SettingKeys.privacyMode, '$next');
  }

  void setCurrency(String code, String symbol) {
    state = state.copyWith(currency: code, currencySymbol: symbol);
    _persist(
      () => _repo.setSettings({
        SettingKeys.currency: code,
        SettingKeys.currencySymbol: symbol,
      }),
    );
  }

  void setThemeMode(AppThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _setting(SettingKeys.themeMode, mode.name);
  }

  // ----------------------------------------------------------- transactions

  /// Same balance effect the database applies (shared pure function), so memory
  /// and disk cannot disagree.
  List<Account> _withDeltas(List<Account> accounts, Map<String, int> deltas) {
    if (deltas.isEmpty) return accounts;
    return [
      for (final a in accounts)
        deltas.containsKey(a.id)
            ? a.copyWith(
                balance: Money.fromMinor(
                  Money.toMinor(a.balance) + deltas[a.id]!,
                ),
              )
            : a,
    ];
  }

  List<TransactionItem> _sorted(List<TransactionItem> list) =>
      list..sort((a, b) => b.date.compareTo(a.date));

  /// Inserts [item] into a list already sorted descending by `date`.
  List<TransactionItem> _insertSorted(
    List<TransactionItem> sorted,
    TransactionItem item,
  ) {
    var low = 0;
    var high = sorted.length;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (item.date.compareTo(sorted[mid].date) >= 0) {
        high = mid;
      } else {
        low = mid + 1;
      }
    }
    return List<TransactionItem>.of(sorted)..insert(low, item);
  }

  Future<void> addTransaction(TransactionItem item) => _insert([item]).saved;

  /// Adds many transactions in ONE database transaction.
  Future<void> addTransactions(List<TransactionItem> items) =>
      _insert(items).saved;

  /// Adds imported transactions and reports honestly whether they reached the
  /// database. [ImportOutcome.ids] lets the caller offer "Undo" via
  /// [removeTransactions].
  Future<ImportOutcome> importTransactions(List<TransactionItem> items) async {
    final insert = _insert(items);
    return ImportOutcome(ids: insert.ids, saved: await insert.saved);
  }

  ({List<String> ids, Future<bool> saved}) _insert(
    List<TransactionItem> items,
  ) {
    if (items.isEmpty) return (ids: const [], saved: Future.value(true));
    final seen = {for (final t in state.transactions) t.id};
    final stamped = <TransactionItem>[];
    for (final i in items) {
      final t = i.id.isEmpty ? i.copyWith(id: _newId()) : i;
      if (seen.add(t.id)) stamped.add(t);
    }
    if (stamped.isEmpty) return (ids: const [], saved: Future.value(true));
    final nextTransactions = stamped.length == 1
        ? _insertSorted(state.transactions, stamped.first)
        : _sorted([...state.transactions, ...stamped]);
    state = state.copyWith(
      transactions: nextTransactions,
      accounts: _withDeltas(
        state.accounts,
        combineDeltas(stamped.map(balanceDeltasMinor)),
      ),
    );
    return (
      ids: [for (final t in stamped) t.id],
      saved: _persist(() => _repo.insertTransactions(stamped)),
    );
  }

  /// Removes many transactions at once (undo of an import), reversing their balance effects.
  Future<void> removeTransactions(Iterable<String> ids) {
    final wanted = ids.toSet();
    final old = state.transactions.where((t) => wanted.contains(t.id)).toList();
    if (old.isEmpty) return Future.value();
    state = state.copyWith(
      transactions: state.transactions
          .where((t) => !wanted.contains(t.id))
          .toList(),
      accounts: _withDeltas(
        state.accounts,
        combineDeltas(old.map((t) => balanceDeltasMinor(t, reverse: true))),
      ),
    );
    return _persist(() => _repo.removeTransactions(old));
  }

  Future<void> updateTransaction(TransactionItem item) {
    final index = state.transactions.indexWhere((t) => t.id == item.id);
    if (index == -1) return Future.value();
    final previous = state.transactions[index];
    final nextTransactions = previous.date == item.date
        ? (List.of(state.transactions)..[index] = item)
        : _insertSorted(List.of(state.transactions)..removeAt(index), item);
    state = state.copyWith(
      transactions: nextTransactions,
      accounts: _withDeltas(
        state.accounts,
        combineDeltas([
          balanceDeltasMinor(previous, reverse: true),
          balanceDeltasMinor(item),
        ]),
      ),
    );
    return _persist(() => _repo.replaceTransaction(previous, item));
  }

  Future<void> deleteTransaction(String id) {
    final index = state.transactions.indexWhere((t) => t.id == id);
    if (index == -1) return Future.value();
    final old = state.transactions[index];
    state = state.copyWith(
      transactions: [...state.transactions]..removeAt(index),
      accounts: _withDeltas(
        state.accounts,
        balanceDeltasMinor(old, reverse: true),
      ),
    );
    return _persist(() => _repo.removeTransaction(old));
  }

  // --------------------------------------------------------------- ordering

  /// [items] with the element at [oldIndex] moved to [newIndex], or `null` if
  /// nothing changes. [newIndex] is the item's FINAL position, which is what
  /// `ReorderableListView.onReorderItem` passes (the older `onReorder` passed the
  /// position before the dragged item was removed and needed a -1 adjustment).
  static List<T>? _moved<T>(List<T> items, int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= items.length) return null;
    final target = newIndex.clamp(0, items.length - 1);
    if (target == oldIndex) return null;
    final list = [...items];
    list.insert(target, list.removeAt(oldIndex));
    return list;
  }

  // --------------------------------------------------------------- accounts

  /// Adds an account at the end, or at [index] (used by "Undo delete" to put it back where it was).
  Future<void> addAccount(Account account, {int? index}) {
    final a = account.id.isEmpty ? account.copyWith(id: _newId()) : account;
    final base = state.accounts.where((x) => x.id != a.id).toList();
    final list = base..insert((index ?? base.length).clamp(0, base.length), a);
    state = state.copyWith(accounts: list);
    final saved = _persist(() => _repo.upsertAccount(a));
    return index == null ? saved : _saveAccountOrder(list);
  }

  /// Moves an account to [newIndex], its FINAL position in the list.
  Future<void> reorderAccounts(int oldIndex, int newIndex) {
    final list = _moved(state.accounts, oldIndex, newIndex);
    if (list == null) return Future.value();
    state = state.copyWith(accounts: list);
    return _saveAccountOrder(list);
  }

  Future<void> _saveAccountOrder(List<Account> list) => _setting(
    SettingKeys.accountOrder,
    SavedOrder.encode(list.map((a) => a.id)),
  );

  Future<void> updateAccount(Account account) {
    final i = state.accounts.indexWhere((a) => a.id == account.id);
    if (i == -1) return Future.value();
    state = state.copyWith(accounts: [...state.accounts]..[i] = account);
    return _persist(() => _repo.upsertAccount(account));
  }

  /// Returns `null` on success or a message explaining why it was refused.
  Future<String?> deleteAccount(String id) async {
    final l10n = _l10n;
    if (state.accounts.length <= 1) return l10n.accountsMinOneRequired;
    final txCount = state.transactions
        .where((t) => t.accountId == id || t.toAccountId == id)
        .length;
    final subCount = state.subscriptions.where((s) => s.accountId == id).length;
    final tmplCount = state.templates.where((t) => t.accountId == id).length;
    if (txCount + subCount + tmplCount > 0) {
      final parts = [
        if (txCount > 0) l10n.countTransactions(txCount),
        if (subCount > 0) l10n.countSubscriptions(subCount),
        if (tmplCount > 0) l10n.countTemplates(tmplCount),
      ];
      return l10n.accountsStillInUse(parts.join(', '));
    }
    state = state.copyWith(
      accounts: state.accounts.where((a) => a.id != id).toList(),
    );
    await _persist(() => _repo.deleteAccount(id));
    return null;
  }

  // ------------------------------------------------------------ categories

  Future<void> addCategory(Category category) {
    final c = category.id.isEmpty ? category.copyWith(id: _newId()) : category;
    state = state.copyWith(
      categories: [...state.categories.where((x) => x.id != c.id), c],
    );
    return _persist(() => _repo.upsertCategory(c));
  }

  /// Moves a category within its own group (expense or income) to [newIndex], its
  /// FINAL position in that group. The other group's order is left as it is.
  Future<void> reorderCategories({
    required bool isIncome,
    required int oldIndex,
    required int newIndex,
  }) {
    final group = state.categories
        .where((c) => c.isIncome == isIncome)
        .toList();
    final movedGroup = _moved(group, oldIndex, newIndex);
    if (movedGroup == null) return Future.value();

    var next = 0;
    final list = [
      for (final c in state.categories)
        c.isIncome == isIncome ? movedGroup[next++] : c,
    ];
    state = state.copyWith(categories: list);
    return _setting(
      SettingKeys.categoryOrder,
      SavedOrder.encode(list.map((c) => c.id)),
    );
  }

  Future<void> updateCategory(Category category) {
    final i = state.categories.indexWhere((c) => c.id == category.id);
    if (i == -1) return Future.value();
    state = state.copyWith(categories: [...state.categories]..[i] = category);
    return _persist(() => _repo.upsertCategory(category));
  }

  /// Deletes a category, moving everything that used it to "Other" /
  /// "Other Income". Returns an error message if refused.
  Future<String?> deleteCategory(String id) async {
    final cat = state.categories.byId(id);
    if (cat == null) return null;
    if (id == SeedData.otherExpenseId || id == SeedData.otherIncomeId) {
      return _l10n.categoriesCannotDeleteDefault;
    }
    final fallbackId = cat.isIncome
        ? SeedData.otherIncomeId
        : SeedData.otherExpenseId;
    Category? created;
    final categories = [...state.categories];
    if (state.categories.byId(fallbackId) == null) {
      created = cat.isIncome ? SeedData.otherIncome() : SeedData.otherExpense();
      categories.add(created);
    }
    categories.removeWhere((c) => c.id == id);

    state = state.copyWith(
      categories: categories,
      transactions: [
        for (final t in state.transactions)
          t.categoryId == id ? t.copyWith(categoryId: fallbackId) : t,
      ],
      subscriptions: [
        for (final s in state.subscriptions)
          s.categoryId == id ? s.copyWith(categoryId: fallbackId) : s,
      ],
      templates: [
        for (final t in state.templates)
          t.categoryId == id ? t.copyWith(categoryId: fallbackId) : t,
      ],
      budgets: [
        for (final b in state.budgets)
          b.categoryIds.contains(id)
              ? b.copyWith(
                  categoryIds: b.categoryIds
                      .map((c) => c == id ? fallbackId : c)
                      .toSet()
                      .toList(),
                )
              : b,
      ],
    );
    await _persist(
      () => _repo.mergeCategory(
        fromId: id,
        intoId: fallbackId,
        ensureTarget: created,
      ),
    );
    return null;
  }

  // --------------------------------------------------------------- budgets

  /// Adds a budget at the end, or at [index] (used by "Undo delete" to put it back where it was).
  Future<void> addBudget(Budget budget, {int? index}) {
    final b = budget.id.isEmpty ? budget.copyWith(id: _newId()) : budget;
    final base = state.budgets.where((x) => x.id != b.id).toList();
    final list = base..insert((index ?? base.length).clamp(0, base.length), b);
    state = state.copyWith(budgets: list);
    final saved = _persist(() => _repo.upsertBudget(b));
    return index == null ? saved : _saveBudgetOrder(list);
  }

  /// Moves a budget to [newIndex], its FINAL position in the list.
  Future<void> reorderBudgets(int oldIndex, int newIndex) {
    final list = _moved(state.budgets, oldIndex, newIndex);
    if (list == null) return Future.value();
    state = state.copyWith(budgets: list);
    return _saveBudgetOrder(list);
  }

  Future<void> _saveBudgetOrder(List<Budget> list) => _setting(
    SettingKeys.budgetOrder,
    SavedOrder.encode(list.map((b) => b.id)),
  );

  Future<void> updateBudget(Budget budget) {
    final i = state.budgets.indexWhere((b) => b.id == budget.id);
    if (i == -1) return Future.value();
    state = state.copyWith(budgets: [...state.budgets]..[i] = budget);
    return _persist(() => _repo.upsertBudget(budget));
  }

  Future<void> deleteBudget(String id) {
    state = state.copyWith(
      budgets: state.budgets.where((b) => b.id != id).toList(),
    );
    return _persist(() => _repo.deleteBudget(id));
  }

  // ----------------------------------------------------------------- goals

  Future<void> addGoal(SavingsGoal goal, {int? index}) {
    final g = goal.id.isEmpty ? goal.copyWith(id: _newId()) : goal;
    final base = state.goals.where((x) => x.id != g.id).toList();
    final list = base..insert((index ?? base.length).clamp(0, base.length), g);
    state = state.copyWith(goals: list);
    final saved = _persist(
      () => _repo.upsertDoc(DocKind.goals, g.id, g.toJson()),
    );
    return index == null
        ? saved
        : _setting(
            SettingKeys.goalOrder,
            SavedOrder.encode(list.map((x) => x.id)),
          );
  }

  Future<void> deleteGoal(String id) {
    state = state.copyWith(
      goals: state.goals.where((g) => g.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.goals, id));
  }

  /// Moves a goal to [newIndex], its FINAL position in the list (top = highest priority).
  Future<void> reorderGoals(int oldIndex, int newIndex) {
    final list = _moved(state.goals, oldIndex, newIndex);
    if (list == null) return Future.value();
    state = state.copyWith(goals: list);
    return _setting(
      SettingKeys.goalOrder,
      SavedOrder.encode(list.map((g) => g.id)),
    );
  }

  Future<void> updateGoal(SavingsGoal goal) {
    final i = state.goals.indexWhere((g) => g.id == goal.id);
    if (i == -1) return Future.value();
    state = state.copyWith(goals: [...state.goals]..[i] = goal);
    return _persist(
      () => _repo.upsertDoc(DocKind.goals, goal.id, goal.toJson()),
    );
  }

  Future<void> addGoalContribution(String goalId, double amount, String note) {
    final i = state.goals.indexWhere((g) => g.id == goalId);
    if (i == -1 || amount <= 0) return Future.value();
    final goal = state.goals[i];
    final contribution = GoalContribution(
      id: _newId(),
      amount: Money.round2(amount),
      date: _now(),
      note: note,
    );
    final updated = goal.copyWith(
      currentAmount: Money.round2(goal.currentAmount + amount),
      contributions: [contribution, ...goal.contributions],
    );
    state = state.copyWith(goals: [...state.goals]..[i] = updated);
    return _persist(
      () => _repo.upsertDoc(DocKind.goals, updated.id, updated.toJson()),
    );
  }

  // --------------------------------------------------------- subscriptions

  Future<void> addSubscription(Subscription sub) {
    final s = sub.id.isEmpty ? sub.copyWith(id: _newId()) : sub;
    state = state.copyWith(
      subscriptions: [...state.subscriptions.where((x) => x.id != s.id), s],
    );
    return _persist(
      () => _repo.upsertDoc(DocKind.subscriptions, s.id, s.toJson()),
    );
  }

  Future<void> updateSubscription(Subscription sub) {
    final i = state.subscriptions.indexWhere((s) => s.id == sub.id);
    if (i == -1) return Future.value();
    state = state.copyWith(subscriptions: [...state.subscriptions]..[i] = sub);
    return _persist(
      () => _repo.upsertDoc(DocKind.subscriptions, sub.id, sub.toJson()),
    );
  }

  Future<void> toggleSubscription(String id) {
    final i = state.subscriptions.indexWhere((s) => s.id == id);
    if (i == -1) return Future.value();
    final updated = state.subscriptions[i].copyWith(
      isActive: !state.subscriptions[i].isActive,
    );
    state = state.copyWith(
      subscriptions: [...state.subscriptions]..[i] = updated,
    );
    return _persist(
      () => _repo.upsertDoc(DocKind.subscriptions, id, updated.toJson()),
    );
  }

  Future<void> deleteSubscription(String id) {
    state = state.copyWith(
      subscriptions: state.subscriptions.where((s) => s.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.subscriptions, id));
  }

  /// Records a subscription's charge as an expense (flagged recurring) and
  /// marks the current cycle paid. Returns a [SubscriptionLogResult] reporting
  /// validation errors or persistence failures honestly.
  Future<SubscriptionLogResult> logSubscriptionPayment(Subscription sub) async {
    final l10n = _l10n;
    final current =
        state.subscriptions.where((s) => s.id == sub.id).firstOrNull ?? sub;
    if (state.accounts.byId(current.accountId) == null) {
      return SubscriptionLogResult.failure(l10n.subsErrAccountMissing);
    }
    final cat = state.categories.byId(current.categoryId);
    if (cat == null || cat.isIncome) {
      return SubscriptionLogResult.failure(l10n.subsErrCategoryInvalid);
    }
    final tx = TransactionItem(
      id: _newId(),
      title: current.name,
      amount: current.amount,
      type: TransactionType.expense,
      accountId: current.accountId,
      categoryId: current.categoryId,
      date: _now(),
      isRecurring: true,
    );
    final insert = _insert([tx]);
    final saved = await insert.saved;
    if (!saved) {
      return SubscriptionLogResult.failure(l10n.subsErrSaveFailed);
    }
    final updated = current.copyWith(lastPaidDate: tx.date);
    await updateSubscription(updated);
    return SubscriptionLogResult.success(
      transaction: tx,
      previousSubscription: current,
    );
  }

  /// Reverts a logged subscription payment and restores the prior subscription
  /// state (including its previous `lastPaidDate`).
  Future<void> undoSubscriptionPayment(
    String txId,
    Subscription previousSubscription,
  ) async {
    await deleteTransaction(txId);
    await updateSubscription(previousSubscription);
  }

  // ----------------------------------------------------------------- loans

  Future<void> addLoan(LoanItem loan) {
    final l = loan.id.isEmpty ? loan.copyWith(id: _newId()) : loan;
    state = state.copyWith(
      loans: [...state.loans.where((x) => x.id != l.id), l],
    );
    return _persist(() => _repo.upsertDoc(DocKind.loans, l.id, l.toJson()));
  }

  Future<void> recordLoanPayment(
    String loanId,
    double paymentAmount,
    String note,
  ) {
    final i = state.loans.indexWhere((l) => l.id == loanId);
    if (i == -1) return Future.value();
    final loan = state.loans[i];
    final applied = paymentAmount > loan.remainingAmount
        ? loan.remainingAmount
        : paymentAmount;
    if (applied <= 0) return Future.value();
    final remaining = Money.round2(loan.remainingAmount - applied);
    final updated = loan.copyWith(
      remainingAmount: remaining,
      isSettled: remaining <= 0,
      payments: [
        LoanPayment(
          id: _newId(),
          amount: Money.round2(applied),
          date: _now(),
          notes: note,
        ),
        ...loan.payments,
      ],
    );
    state = state.copyWith(loans: [...state.loans]..[i] = updated);
    return _persist(
      () => _repo.upsertDoc(DocKind.loans, loanId, updated.toJson()),
    );
  }

  Future<void> deleteLoan(String id) {
    state = state.copyWith(
      loans: state.loans.where((l) => l.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.loans, id));
  }

  // ------------------------------------------------------------ bill splits

  Future<void> addBillSplit(BillSplit split) {
    final s = split.id.isEmpty ? split.copyWith(id: _newId()) : split;
    state = state.copyWith(
      billSplits: [s, ...state.billSplits.where((x) => x.id != s.id)],
    );
    return _persist(
      () => _repo.upsertDoc(DocKind.billSplits, s.id, s.toJson()),
    );
  }

  Future<void> toggleParticipantPaid(String splitId, String participantId) {
    final i = state.billSplits.indexWhere((s) => s.id == splitId);
    if (i == -1) return Future.value();
    final split = state.billSplits[i];
    final participants = split.participants
        .map((p) => p.id == participantId ? p.copyWith(hasPaid: !p.hasPaid) : p)
        .toList();
    final updated = split.copyWith(
      participants: participants,
      isSettled:
          participants.isNotEmpty && participants.every((p) => p.hasPaid),
    );
    state = state.copyWith(billSplits: [...state.billSplits]..[i] = updated);
    return _persist(
      () => _repo.upsertDoc(DocKind.billSplits, splitId, updated.toJson()),
    );
  }

  Future<void> deleteBillSplit(String id) {
    state = state.copyWith(
      billSplits: state.billSplits.where((s) => s.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.billSplits, id));
  }

  // ---------------------------------------------------------------- assets

  Future<void> addAsset(AssetItem asset) {
    final a = asset.id.isEmpty ? asset.copyWith(id: _newId()) : asset;
    state = state.copyWith(
      assets: [...state.assets.where((x) => x.id != a.id), a],
    );
    return _persist(() => _repo.upsertDoc(DocKind.assets, a.id, a.toJson()));
  }

  Future<void> updateAsset(AssetItem asset) {
    final i = state.assets.indexWhere((a) => a.id == asset.id);
    if (i == -1) return Future.value();
    final updated = asset.copyWith(updatedAt: _now());
    state = state.copyWith(assets: [...state.assets]..[i] = updated);
    return _persist(
      () => _repo.upsertDoc(DocKind.assets, updated.id, updated.toJson()),
    );
  }

  Future<void> deleteAsset(String id) {
    state = state.copyWith(
      assets: state.assets.where((a) => a.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.assets, id));
  }

  // ------------------------------------------------------------- templates

  /// Stores [ordered] with sortOrder = position, writing only rows that changed
  /// (plus [alsoPersist]).
  Future<void> _setTemplateOrder(
    List<TransactionTemplate> ordered, {
    Set<String> alsoPersist = const {},
  }) {
    final before = {for (final t in state.templates) t.id: t.sortOrder};
    final renumbered = [
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(sortOrder: i),
    ];
    state = state.copyWith(templates: renumbered);
    final toWrite = [
      for (final t in renumbered)
        if (before[t.id] != t.sortOrder || alsoPersist.contains(t.id)) t,
    ];
    return _persist(
      () => _repo.upsertDocs(DocKind.templates, {
        for (final t in toWrite) t.id: t.toJson(),
      }),
    );
  }

  /// Adds a template with no validation (used by "undo delete" and demo data).
  /// Prefer [saveTemplate] for anything the user typed.
  Future<void> addTemplate(TransactionTemplate t) {
    final next =
        state.templates.fold<int>(
          -1,
          (m, e) => e.sortOrder > m ? e.sortOrder : m,
        ) +
        1;
    final tmpl = t.id.isEmpty ? t.copyWith(id: _newId(), sortOrder: next) : t;
    state = state.copyWith(
      templates: sortTemplates([
        ...state.templates.where((x) => x.id != tmpl.id),
        tmpl,
      ]),
    );
    return _persist(
      () => _repo.upsertDoc(DocKind.templates, tmpl.id, tmpl.toJson()),
    );
  }

  /// Creates or updates a template after validating it. Returns `null` on
  /// success, otherwise the first problem as a user-facing message (nothing is
  /// changed). The editor shows the same rules per field via [validateTemplate].
  Future<String?> saveTemplate(TransactionTemplate input) async {
    final name = input.name.trim();
    final cleaned = input.copyWith(
      name: name,
      title: input.title.trim().isEmpty ? name : input.title.trim(),
      notes: input.notes.trim(),
      amount: Money.round2(input.amount),
    );
    final errors = validateTemplate(
      cleaned,
      existing: state.templates,
      accounts: state.accounts,
      categories: state.categories,
      l10n: _l10n,
    );
    if (errors.isNotEmpty) {
      final first =
          (errors.keys.toList()..sort((a, b) => a.index.compareTo(b.index)))
              .first;
      return errors[first];
    }

    final existingIndex = state.templates.indexWhere((x) => x.id == cleaned.id);
    if (existingIndex == -1) {
      final next =
          state.templates.fold<int>(
            -1,
            (m, e) => e.sortOrder > m ? e.sortOrder : m,
          ) +
          1;
      final created = cleaned.copyWith(
        id: cleaned.id.isEmpty ? _newId() : cleaned.id,
        sortOrder: next,
      );
      state = state.copyWith(
        templates: sortTemplates([...state.templates, created]),
      );
      await _persist(
        () => _repo.upsertDoc(DocKind.templates, created.id, created.toJson()),
      );
    } else {
      final updated = cleaned.copyWith(
        sortOrder: state.templates[existingIndex].sortOrder,
      );
      final list = [...state.templates]..[existingIndex] = updated;
      state = state.copyWith(templates: list);
      await _persist(
        () => _repo.upsertDoc(DocKind.templates, updated.id, updated.toJson()),
      );
    }
    return null;
  }

  /// Copies a template right below the original. Returns an error message or `null`.
  Future<String?> duplicateTemplate(String id) async {
    final index = state.templates.indexWhere((t) => t.id == id);
    if (index == -1) return _l10n.templatesErrNotFound;
    final original = state.templates[index];
    final copy = original.copyWith(
      id: _newId(),
      name: uniqueCopyName(original.name, state.templates, l10n: _l10n),
    );
    final ordered = [...state.templates]..insert(index + 1, copy);
    await _setTemplateOrder(ordered, alsoPersist: {copy.id});
    return null;
  }

  /// Moves a template to [newIndex], its FINAL position in the list.
  Future<void> reorderTemplates(int oldIndex, int newIndex) {
    final list = _moved(state.templates, oldIndex, newIndex);
    return list == null ? Future.value() : _setTemplateOrder(list);
  }

  Future<void> deleteTemplate(String id) {
    state = state.copyWith(
      templates: state.templates.where((t) => t.id != id).toList(),
    );
    return _persist(() => _repo.deleteDoc(DocKind.templates, id));
  }

  /// Logs a template as a real transaction dated now. The returned transaction
  /// carries its id, so callers can offer "Undo" with [deleteTransaction].
  Future<TemplateLogResult> logTemplate(String id) async {
    final l10n = _l10n;
    final index = state.templates.indexWhere((t) => t.id == id);
    if (index == -1) {
      return TemplateLogResult.failure(l10n.templatesErrNotFound);
    }
    final t = state.templates[index];
    final issues = templateIssues(
      t,
      accounts: state.accounts,
      categories: state.categories,
      l10n: l10n,
    );
    if (issues.isNotEmpty) {
      return TemplateLogResult.failure(
        l10n.templatesErrNeedsAttention(t.name, issues.values.first),
      );
    }
    final tx = TransactionItem(
      id: _newId(),
      title: t.title,
      amount: t.amount,
      type: t.type,
      accountId: t.accountId,
      categoryId: t.categoryId,
      date: _now(),
      notes: t.notes,
    );
    if (!await _insert([tx]).saved) {
      return TemplateLogResult.failure(l10n.templatesErrSaveFailed);
    }
    return TemplateLogResult.success(tx);
  }

  // ------------------------------------------------------ backup & restore

  BackupData _snapshot() => BackupData(
    accounts: state.accounts,
    categories: state.categories,
    transactions: state.transactions,
    budgets: state.budgets,
    goals: state.goals,
    subscriptions: state.subscriptions,
    loans: state.loans,
    billSplits: state.billSplits,
    assets: state.assets,
    templates: state.templates,
    currency: state.currency,
    currencySymbol: state.currencySymbol,
  );

  BackupData _withEffectiveCurrency(BackupData d) => BackupData(
    accounts: d.accounts,
    categories: d.categories,
    transactions: d.transactions,
    budgets: d.budgets,
    goals: d.goals,
    subscriptions: d.subscriptions,
    loans: d.loans,
    billSplits: d.billSplits,
    assets: d.assets,
    templates: d.templates,
    currency: d.currency ?? 'USD',
    currencySymbol: d.currencySymbol ?? '\$',
  );

  static Future<String> _encodeInIsolate(
    BackupData data,
    DateTime now, {
    bool compact = false,
  }) => Isolate.run(() => BackupCodec.encode(data, now: now, compact: compact));

  static Future<BackupParseResult> _decodeInIsolate(
    String jsonText, {
    bool trusted = false,
  }) => Isolate.run(() => BackupCodec.decode(jsonText, trusted: trusted));

  String exportBackup() => BackupCodec.encode(_snapshot(), now: _now());

  Future<String> exportBackupAsync() => _encodeInIsolate(_snapshot(), _now());

  /// Step 1 of a restore: read and fully validate [jsonText] without touching
  /// any data. Returns a preview to show the user, or an error message.
  Future<RestorePrep> prepareRestore(String jsonText) async {
    final BackupParseResult parsed;
    try {
      parsed = await _decodeInIsolate(jsonText);
    } on BackupFormatException catch (e) {
      return RestorePrep.error(localizedBackupError(e, _l10n));
    } on FormatException {
      return RestorePrep.error(_l10n.backupErrUnexpected);
    }
    return RestorePrep.ok(
      RestorePreview(result: parsed, current: _snapshot().counts),
    );
  }

  /// Step 2: replace everything with [preview]. Returns `null` on success,
  /// otherwise a user-facing message (and nothing was changed).
  ///
  /// The undo point is written in the SAME database transaction as the
  /// replacement, so a failed restore can never destroy an earlier undo point,
  /// and a successful one always has its undo point.
  Future<String?> applyRestore(
    RestorePreview preview, {
    List<BackupWarning>? warningsOut,
  }) {
    return _exclusive<String?>((markReplaced) async {
      try {
        final current = await _repo.loadData();
        // An older backup that predates a collection must not erase it.
        final data = preview.data.carryOver(
          current,
          preview.result.carriedOver,
        );
        final snapToSave = _withEffectiveCurrency(current);
        final encoded = await _encodeInIsolate(
          snapToSave,
          _now(),
          compact: true,
        );
        await _repo.replaceAll(data, undoSnapshot: encoded);
        markReplaced();
      } on StateError catch (e) {
        developer.log('Coinpath: restore inconsistent: $e', name: 'coinpath');
        return _l10n.restoreErrInconsistent;
      } catch (e) {
        developer.log('Coinpath: restore failed: $e', name: 'coinpath');
        return _l10n.restoreErrSaveFailed;
      }
      await _reload();
      warningsOut?.addAll(preview.warnings);
      return null;
    });
  }

  /// One-step convenience (prepare + apply). Returns `null` on success.
  @visibleForTesting
  Future<String?> restoreBackup(
    String jsonText, {
    List<BackupWarning>? warningsOut,
  }) async {
    final prep = await prepareRestore(jsonText);
    final preview = prep.preview;
    if (preview == null) return prep.error;
    return applyRestore(preview, warningsOut: warningsOut);
  }

  /// Puts back the data saved before the last restore or reset. The undo point
  /// is consumed (a second tap does nothing). Returns false if there is nothing
  /// to undo or the saved copy is unreadable.
  Future<bool> undoLastRestore() {
    return _exclusive<bool>((markReplaced) async {
      try {
        final snapshot = await _repo.getSetting(SettingKeys.preRestoreSnapshot);
        if (snapshot == null || snapshot.isEmpty) return false;
        final BackupParseResult restored;
        try {
          restored = await _decodeInIsolate(snapshot, trusted: true);
        } on FormatException catch (e) {
          developer.log(
            'Coinpath: undoLastRestore snapshot unreadable: $e',
            name: 'coinpath',
          );
          return false;
        }
        try {
          final current = await _repo.loadData();
          await _repo.replaceAll(
            restored.data.carryOver(current, restored.carriedOver),
            undoSnapshot: '',
          );
          markReplaced();
        } on StateError catch (e) {
          developer.log(
            'Coinpath: undoLastRestore snapshot inconsistent: $e',
            name: 'coinpath',
          );
          return false;
        }
        await _reload();
        return true;
      } catch (e) {
        developer.log('Coinpath: undoLastRestore failed: $e', name: 'coinpath');
        return false;
      }
    });
  }

  /// Clears financial data (preferences are kept). The undo copy is saved in the
  /// same transaction as the wipe. Returns `true` when the reset succeeded.
  Future<bool> resetAll() {
    return _exclusive<bool>((markReplaced) async {
      try {
        final snapToSave = _withEffectiveCurrency(await _repo.loadData());
        final encoded = await _encodeInIsolate(
          snapToSave,
          _now(),
          compact: true,
        );
        await _repo.clearData(undoSnapshot: encoded);
        markReplaced();
        await _reload(); // re-creates the essential account + categories
        return true;
      } catch (e) {
        developer.log('Coinpath: resetAll failed: $e', name: 'coinpath');
        if (ref.mounted) {
          ref.read(saveFailureProvider.notifier).report();
        }
        try {
          await _reload();
        } catch (_) {}
        return false;
      }
    });
  }
}

/// Outcome of [AppController.importTransactions].
class ImportOutcome {
  const ImportOutcome({required this.ids, required this.saved});

  /// Ids assigned to the imported transactions.
  final List<String> ids;

  /// False if saving to the database failed (the app shows the saved data again).
  final bool saved;
}

/// Outcome of [AppController.logTemplate].
class TemplateLogResult {
  const TemplateLogResult.success(TransactionItem this.transaction)
    : error = null;
  const TemplateLogResult.failure(String this.error) : transaction = null;

  final TransactionItem? transaction;
  final String? error;
  bool get ok => transaction != null;
}

/// Outcome of [AppController.logSubscriptionPayment].
class SubscriptionLogResult {
  const SubscriptionLogResult.success({
    required TransactionItem this.transaction,
    required Subscription this.previousSubscription,
  }) : error = null;
  const SubscriptionLogResult.failure(String this.error)
    : transaction = null,
      previousSubscription = null;

  final TransactionItem? transaction;
  final Subscription? previousSubscription;
  final String? error;
  bool get ok => transaction != null;
}
