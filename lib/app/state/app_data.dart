import 'dart:collection';

import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

/// Theme choice, independent of Flutter's `ThemeMode` so state stays pure Dart.
/// Convert with `AppThemeModeX.material` / `ThemeModeX.app` (app/state/theme_mode_x.dart).
enum AppThemeMode { system, light, dark }

/// Immutable snapshot of everything the UI shows. Riverpod re-notifies
/// listeners whenever the controller assigns a new [AppData]; each collection
/// is replaced (never mutated), so `select((d) => d.accounts)` only rebuilds
/// widgets when accounts really changed.
class AppData {
  /// Public constructor: wraps the given lists as read-only views.
  AppData({
    List<Account> accounts = const [],
    List<Category> categories = const [],
    List<TransactionItem> transactions = const [],
    List<Budget> budgets = const [],
    List<SavingsGoal> goals = const [],
    List<Subscription> subscriptions = const [],
    List<LoanItem> loans = const [],
    List<BillSplit> billSplits = const [],
    List<AssetItem> assets = const [],
    List<TransactionTemplate> templates = const [],
    String currency = 'USD',
    String currencySymbol = '\$',
    bool isPrivacyMode = false,
    AppThemeMode themeMode = AppThemeMode.system,
    bool hasUndoSnapshot = false,
    List<LoadWarning> startupWarnings = const [],
  }) : this._(
         accounts: UnmodifiableListView(accounts),
         categories: UnmodifiableListView(categories),
         transactions: UnmodifiableListView(transactions),
         budgets: UnmodifiableListView(budgets),
         goals: UnmodifiableListView(goals),
         subscriptions: UnmodifiableListView(subscriptions),
         loans: UnmodifiableListView(loans),
         billSplits: UnmodifiableListView(billSplits),
         assets: UnmodifiableListView(assets),
         templates: UnmodifiableListView(templates),
         currency: currency,
         currencySymbol: currencySymbol,
         isPrivacyMode: isPrivacyMode,
         themeMode: themeMode,
         hasUndoSnapshot: hasUndoSnapshot,
         startupWarnings: startupWarnings,
       );

  /// Takes already-wrapped lists. Used by [copyWith] so that collections that
  /// did not change keep their *identity*; otherwise every update would hand
  /// Riverpod's `select` a brand-new object and rebuild every listener.
  const AppData._({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.budgets,
    required this.goals,
    required this.subscriptions,
    required this.loans,
    required this.billSplits,
    required this.assets,
    required this.templates,
    required this.currency,
    required this.currencySymbol,
    required this.isPrivacyMode,
    required this.themeMode,
    required this.hasUndoSnapshot,
    required this.startupWarnings,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<TransactionItem> transactions;
  final List<Budget> budgets;
  final List<SavingsGoal> goals;
  final List<Subscription> subscriptions;
  final List<LoanItem> loans;
  final List<BillSplit> billSplits;
  final List<AssetItem> assets;
  final List<TransactionTemplate> templates;

  final String currency;
  final String currencySymbol;
  final bool isPrivacyMode;
  final AppThemeMode themeMode;
  final bool hasUndoSnapshot;

  /// Problems detected while loading saved data; shown once by the UI.
  final List<LoadWarning> startupWarnings;

  AppData copyWith({
    List<Account>? accounts,
    List<Category>? categories,
    List<TransactionItem>? transactions,
    List<Budget>? budgets,
    List<SavingsGoal>? goals,
    List<Subscription>? subscriptions,
    List<LoanItem>? loans,
    List<BillSplit>? billSplits,
    List<AssetItem>? assets,
    List<TransactionTemplate>? templates,
    String? currency,
    String? currencySymbol,
    bool? isPrivacyMode,
    AppThemeMode? themeMode,
    bool? hasUndoSnapshot,
    List<LoadWarning>? startupWarnings,
  }) {
    List<T> wrap<T>(List<T>? incoming, List<T> current) =>
        incoming == null ? current : UnmodifiableListView<T>(incoming);

    return AppData._(
      accounts: wrap(accounts, this.accounts),
      categories: wrap(categories, this.categories),
      transactions: wrap(transactions, this.transactions),
      budgets: wrap(budgets, this.budgets),
      goals: wrap(goals, this.goals),
      subscriptions: wrap(subscriptions, this.subscriptions),
      loans: wrap(loans, this.loans),
      billSplits: wrap(billSplits, this.billSplits),
      assets: wrap(assets, this.assets),
      templates: wrap(templates, this.templates),
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      isPrivacyMode: isPrivacyMode ?? this.isPrivacyMode,
      themeMode: themeMode ?? this.themeMode,
      hasUndoSnapshot: hasUndoSnapshot ?? this.hasUndoSnapshot,
      startupWarnings: startupWarnings ?? this.startupWarnings,
    );
  }
}
