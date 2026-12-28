import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/budgets/domain/budget_calculator.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/transactions/domain/account_month_summary.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/locale_controller.dart';

/// The persistence implementation. Overridden in `main()` (Drift) and in tests
/// (in-memory), so nothing in the app constructs a database by itself.
final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => throw UnimplementedError(
    'Override ledgerRepositoryProvider in ProviderScope',
  ),
);

/// Data loaded before `runApp`, so the first frame is never a loading screen.
final initialAppDataProvider = Provider<AppData>(
  (ref) => throw UnimplementedError(
    'Override initialAppDataProvider in ProviderScope',
  ),
);

/// Id source. Tests override it with a counter for deterministic ids.
final idGeneratorProvider = Provider<String Function()>((ref) {
  const uuid = Uuid();
  return uuid.v4;
});

/// The single source of truth. State is an immutable [AppData].
///
/// Widgets READ through the slice providers below (each rebuilds only when its
/// own slice changes) and WRITE through `ref.commands`.
final appControllerProvider = NotifierProvider<AppController, AppData>(
  AppController.new,
);

/// Counts failed saves; the app shell listens and tells the user.
class SaveFailures extends Notifier<int> {
  @override
  int build() => 0;

  void report() => state++;
}

final saveFailureProvider = NotifierProvider<SaveFailures, int>(
  SaveFailures.new,
);

// ------------------------------------------------------------------ slices

Provider<T> _slice<T>(T Function(AppData data) pick) =>
    Provider((ref) => ref.watch(appControllerProvider.select(pick)));

final accountsProvider = _slice((d) => d.accounts);
final categoriesProvider = _slice((d) => d.categories);
final transactionsProvider = _slice((d) => d.transactions);
final budgetsProvider = _slice((d) => d.budgets);
final goalsProvider = _slice((d) => d.goals);
final subscriptionsProvider = _slice((d) => d.subscriptions);
final loansProvider = _slice((d) => d.loans);
final billSplitsProvider = _slice((d) => d.billSplits);
final assetsProvider = _slice((d) => d.assets);
final templatesProvider = _slice((d) => d.templates);
final themeModeProvider = _slice((d) => d.themeMode);
final canUndoRestoreProvider = _slice((d) => d.hasUndoSnapshot);

final moneyProvider = Provider((ref) {
  final (code, symbol, hidden) = ref.watch(
    appControllerProvider.select(
      (d) => (d.currency, d.currencySymbol, d.isPrivacyMode),
    ),
  );
  final locale = ref.watch(resolvedLocaleProvider);
  return MoneyFormat(
    code: code,
    symbol: symbol,
    hidden: hidden,
    locale: locale.toLanguageTag(),
  );
});

// ----------------------------------------------------------------- derived

final totalBalanceProvider = Provider(
  (ref) => ref.watch(accountsProvider).totalBalance,
);

final netWorthProvider = Provider((ref) {
  final loans = ref.watch(loansProvider);
  return Money.round2(
    ref.watch(totalBalanceProvider) +
        ref.watch(assetsProvider).totalValue +
        loans.outstanding(LoanType.lent) -
        loans.outstanding(LoanType.borrowed),
  );
});

final labelStatsProvider = Provider(
  (ref) => LabelStats.of(ref.watch(transactionsProvider)),
);

final frequentPayeesProvider = Provider(
  (ref) => ref.watch(transactionsProvider).frequentPayees,
);

final accountsByIdProvider = Provider(
  (ref) => {for (final a in ref.watch(accountsProvider)) a.id: a},
);

final categoriesByIdProvider = Provider(
  (ref) => {for (final c in ref.watch(categoriesProvider)) c.id: c},
);

final monthlyTotalsProvider = Provider(
  (ref) => ref
      .watch(transactionsProvider)
      .monthlyTotals(now: ref.watch(todayProvider)),
);

final currentMonthTotalsProvider = Provider((ref) {
  final tx = ref.watch(transactionsProvider);
  final today = ref.watch(todayProvider);
  return (
    income: tx.monthTotal(TransactionType.income, today),
    expense: tx.monthTotal(TransactionType.expense, today),
  );
});

final budgetStatusesProvider = Provider<Map<String, BudgetStatus>>((ref) {
  final budgets = ref.watch(budgetsProvider);
  final transactions = ref.watch(transactionsProvider);
  final today = ref.watch(todayProvider);
  return {
    for (final b in budgets)
      b.id: BudgetCalculator.status(b, transactions, now: today),
  };
});

final accountMonthSummariesProvider =
    Provider<Map<String, AccountMonthSummary>>((ref) {
      final accounts = ref.watch(accountsProvider);
      final transactions = ref.watch(transactionsProvider);
      final today = ref.watch(todayProvider);
      return {
        for (final a in accounts)
          a.id: summarizeAccountMonth(a.id, transactions, today),
      };
    });

// ---------------------------------------------------------------- commands

extension AppCommandsRef on WidgetRef {
  /// The write side. Keep the returned object (not `ref`) in callbacks that can
  /// run after the widget is gone, such as an Undo action.
  AppController get commands => read(appControllerProvider.notifier);
}
