import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_filter.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/app_localizations.dart';

/// Canonical unlocalized names of built-in seeded categories keyed by stable ID.
/// Translated display names are ONLY shown when a category still has
/// `isDefault == true` and its stored `name` matches its canonical key.
/// User-created and user-renamed categories always display verbatim.
const Map<String, String> kDefaultCategoryCanonicalNames = <String, String>{
  'cat_food': 'Food & Dining',
  'cat_groceries': 'Groceries',
  'cat_transport': 'Transport & Fuel',
  'cat_shopping': 'Shopping',
  'cat_entertainment': 'Entertainment',
  'cat_utilities': 'Bills & Utilities',
  'cat_health': 'Health & Medical',
  'cat_other': 'Other',
  'cat_salary': 'Salary',
  'cat_freelance': 'Freelance & Side Hustle',
  'cat_investment': 'Dividends & Interest',
  'cat_other_income': 'Other Income',
};

/// Returns the display name for [category] without ever mutating stored data.
String localizedCategoryName(Category category, AppLocalizations l10n) {
  if (!category.isDefault) return category.name;
  final canonical = kDefaultCategoryCanonicalNames[category.id];
  if (canonical == null || category.name != canonical) return category.name;
  return switch (category.id) {
    'cat_food' => l10n.catFood,
    'cat_groceries' => l10n.catGroceries,
    'cat_transport' => l10n.catTransport,
    'cat_shopping' => l10n.catShopping,
    'cat_entertainment' => l10n.catEntertainment,
    'cat_utilities' => l10n.catUtilities,
    'cat_health' => l10n.catHealth,
    'cat_other' => l10n.catOther,
    'cat_salary' => l10n.catSalary,
    'cat_freelance' => l10n.catFreelance,
    'cat_investment' => l10n.catInvestment,
    'cat_other_income' => l10n.catOtherIncome,
    _ => category.name,
  };
}

/// Returns the display name for [account] without mutating stored data.
/// Only the unrenamed default starter Cash account is localized.
String localizedAccountName(Account account, AppLocalizations l10n) {
  if (account.id == 'acc_cash' && account.name == 'Cash') {
    return l10n.accountDefaultCash;
  }
  return account.name;
}

/// Returns the display title for [tx], falling back to the localized label for
/// untitled imported rows without mutating stored data.
String localizedTransactionTitle(TransactionItem tx, AppLocalizations l10n) =>
    tx.title.trim().isEmpty ? l10n.csvImportedItem : tx.title;

/// Localized currency display name for known ISO currency codes.
String localizedCurrencyName(String code, AppLocalizations l10n) {
  return switch (code) {
    'USD' => l10n.currencyUsd,
    'EUR' => l10n.currencyEur,
    'GBP' => l10n.currencyGbp,
    'INR' => l10n.currencyInr,
    'JPY' => l10n.currencyJpy,
    'CAD' => l10n.currencyCad,
    'AUD' => l10n.currencyAud,
    'SGD' => l10n.currencySgd,
    'MYR' => l10n.currencyMyr,
    'IDR' => l10n.currencyIdr,
    'BRL' => l10n.currencyBrl,
    _ => code,
  };
}

/// Localized collection name for backup/restore previews.
String localizedCollectionLabel(String key, int count, AppLocalizations l10n) {
  return switch (key) {
    'accounts' => l10n.countAccounts(count),
    'categories' => l10n.countCategories(count),
    'transactions' => l10n.countTransactions(count),
    'budgets' => l10n.countBudgets(count),
    'goals' => l10n.countGoals(count),
    'subscriptions' => l10n.countSubscriptions(count),
    'loans' => l10n.countLoans(count),
    'billSplits' => l10n.countBillSplits(count),
    'assets' => l10n.countAssets(count),
    'templates' => l10n.countTemplates(count),
    _ => '$count $key',
  };
}

String localizedCollectionPluralName(String key, AppLocalizations l10n) {
  return switch (key) {
    'accounts' => l10n.collectionAccounts,
    'categories' => l10n.collectionCategories,
    'transactions' => l10n.collectionTransactions,
    'budgets' => l10n.collectionBudgets,
    'goals' => l10n.collectionGoals,
    'subscriptions' => l10n.collectionSubscriptions,
    'loans' => l10n.collectionLoans,
    'billSplits' => l10n.collectionBillSplits,
    'assets' => l10n.collectionAssets,
    'templates' => l10n.collectionTemplates,
    _ => key,
  };
}

extension AccountTypeL10n on AccountType {
  String localized(AppLocalizations l10n) => switch (this) {
    AccountType.bank => l10n.accountTypeBank,
    AccountType.cash => l10n.accountTypeCash,
    AccountType.creditCard => l10n.accountTypeCreditCard,
    AccountType.wallet => l10n.accountTypeWallet,
    AccountType.savings => l10n.accountTypeSavings,
    AccountType.investment => l10n.accountTypeInvestment,
  };
}

extension TransactionTypeL10n on TransactionType {
  String localized(AppLocalizations l10n) => switch (this) {
    TransactionType.expense => l10n.txTypeExpense,
    TransactionType.income => l10n.txTypeIncome,
    TransactionType.transfer => l10n.txTypeTransfer,
  };
}

extension BudgetPeriodL10n on BudgetPeriod {
  String localized(AppLocalizations l10n) => switch (this) {
    BudgetPeriod.daily => l10n.budgetPeriodDaily,
    BudgetPeriod.weekly => l10n.budgetPeriodWeekly,
    BudgetPeriod.monthly => l10n.budgetPeriodMonthly,
    BudgetPeriod.yearly => l10n.budgetPeriodYearly,
  };
}

extension BillingCycleL10n on BillingCycle {
  String localized(AppLocalizations l10n) => switch (this) {
    BillingCycle.monthly => l10n.billingCycleMonthly,
    BillingCycle.yearly => l10n.billingCycleYearly,
  };
}

extension LoanTypeL10n on LoanType {
  String localized(AppLocalizations l10n) => switch (this) {
    LoanType.lent => l10n.loanTypeLent,
    LoanType.borrowed => l10n.loanTypeBorrowed,
  };
}

extension AssetTypeL10n on AssetType {
  String localized(AppLocalizations l10n) => switch (this) {
    AssetType.stocks => l10n.assetTypeStocks,
    AssetType.crypto => l10n.assetTypeCrypto,
    AssetType.realEstate => l10n.assetTypeRealEstate,
    AssetType.cashEquivalent => l10n.assetTypeCashEquivalent,
    AssetType.vehicle => l10n.assetTypeVehicle,
    AssetType.gold => l10n.assetTypeGold,
    AssetType.other => l10n.assetTypeOther,
  };
}

extension TransactionSortL10n on TransactionSort {
  String localized(AppLocalizations l10n) => switch (this) {
    TransactionSort.newest => l10n.sortNewest,
    TransactionSort.oldest => l10n.sortOldest,
    TransactionSort.highest => l10n.sortHighest,
    TransactionSort.lowest => l10n.sortLowest,
  };
}

extension DatePresetL10n on DatePreset {
  String localized(AppLocalizations l10n) => switch (this) {
    DatePreset.allTime => l10n.datePresetAllTime,
    DatePreset.today => l10n.datePresetToday,
    DatePreset.thisWeek => l10n.datePresetThisWeek,
    DatePreset.thisMonth => l10n.datePresetThisMonth,
    DatePreset.lastMonth => l10n.datePresetLastMonth,
    DatePreset.last3Months => l10n.datePresetLast3Months,
    DatePreset.thisYear => l10n.datePresetThisYear,
    DatePreset.custom => l10n.datePresetCustom,
  };
}

extension CoinpathWidgetL10n on CoinpathWidget {
  String localizedTitle(AppLocalizations l10n) => switch (this) {
    CoinpathWidget.quickAdd => l10n.widgetQuickAdd,
    CoinpathWidget.overview => l10n.widgetOverview,
    CoinpathWidget.budgets => l10n.widgetBudgets,
  };
}
