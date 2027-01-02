// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Coinpath';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSaveChanges => 'Save changes';

  @override
  String get actionOk => 'OK';

  @override
  String get actionClose => 'Close';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionFix => 'Fix';

  @override
  String get actionManage => 'Manage';

  @override
  String get actionExport => 'Export';

  @override
  String get actionWorking => 'Working…';

  @override
  String get actionSaving => 'Saving';

  @override
  String get actionReset => 'Reset';

  @override
  String get actionClearAll => 'Clear all';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get amountHidden => 'Amount hidden';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get makePositive => 'Make positive';

  @override
  String get makeNegative => 'Make negative';

  @override
  String clearField(String label) {
    return 'Clear $label';
  }

  @override
  String colorSwatchLabel(int index, int total) {
    return 'Color $index of $total';
  }

  @override
  String iconOptionLabel(int index, int total) {
    return 'Icon $index of $total';
  }

  @override
  String get bootstrapErrorTitle => 'Could not open your local database';

  @override
  String get bootstrapErrorBody =>
      'Coinpath could not load your data from this device. Check available storage space and try again.';

  @override
  String get bootstrapErrorBodyRetry =>
      'Still unable to open local storage. Check available storage space and try again.';

  @override
  String get bootstrapRetry => 'Retry';

  @override
  String get bootstrapRetrying => 'Retrying…';

  @override
  String get navHome => 'Home';

  @override
  String get navActivity => 'Activity';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navMore => 'More';

  @override
  String get newTransactionTooltip => 'New transaction';

  @override
  String get widgetActionFailed => 'Could not complete that widget action.';

  @override
  String get saveFailedNotice =>
      'Could not save your last change. Showing what is stored on this device.';

  @override
  String get languageSettingsTitle => 'Language';

  @override
  String settingsLanguageRowSubtitleSystem(String language) {
    return 'System default ($language)';
  }

  @override
  String get languageSectionAutomatic => 'Automatic';

  @override
  String get languageSectionLanguages => 'Languages';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String languageSystemDefaultSubtitle(String language) {
    return 'Currently follows device: $language';
  }

  @override
  String get languagePreviewTitle => 'Live preview';

  @override
  String get languagePreviewDateLabel => 'Sample date';

  @override
  String get languagePreviewAmountLabel => 'Sample amount';

  @override
  String languageCurrencyIndependenceNote(String code, String symbol) {
    return 'Display language does not alter your chosen currency ($code · $symbol).';
  }

  @override
  String languageSelectedA11y(String language) {
    return '$language, selected';
  }

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameMs => 'Malay';

  @override
  String get languageNameTa => 'Tamil';

  @override
  String get languageNameZhHans => 'Chinese (Simplified)';

  @override
  String get languageNameZhHant => 'Chinese (Traditional)';

  @override
  String get txTypeExpense => 'Expense';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get txTypeTransfer => 'Transfer';

  @override
  String get accountTypeBank => 'Bank Account';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCreditCard => 'Credit Card';

  @override
  String get accountTypeWallet => 'Digital Wallet';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get accountTypeInvestment => 'Investment';

  @override
  String get accountDefaultCash => 'Cash';

  @override
  String get budgetPeriodDaily => 'Daily';

  @override
  String get budgetPeriodWeekly => 'Weekly';

  @override
  String get budgetPeriodMonthly => 'Monthly';

  @override
  String get budgetPeriodYearly => 'Yearly';

  @override
  String get billingCycleMonthly => 'Monthly';

  @override
  String get billingCycleYearly => 'Yearly';

  @override
  String get loanTypeLent => 'Lent (They owe me)';

  @override
  String get loanTypeBorrowed => 'Borrowed (I owe them)';

  @override
  String get assetTypeStocks => 'Stocks & ETFs';

  @override
  String get assetTypeCrypto => 'Cryptocurrency';

  @override
  String get assetTypeRealEstate => 'Real Estate';

  @override
  String get assetTypeCashEquivalent => 'Fixed Deposit / Bonds';

  @override
  String get assetTypeVehicle => 'Vehicles';

  @override
  String get assetTypeGold => 'Gold & Commodities';

  @override
  String get assetTypeOther => 'Other Asset';

  @override
  String get catFood => 'Food & Dining';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catTransport => 'Transport & Fuel';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catUtilities => 'Bills & Utilities';

  @override
  String get catHealth => 'Health & Medical';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance & Side Hustle';

  @override
  String get catInvestment => 'Dividends & Interest';

  @override
  String get catOtherIncome => 'Other Income';

  @override
  String get currencyUsd => 'US Dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get currencyGbp => 'British Pound';

  @override
  String get currencyInr => 'Indian Rupee';

  @override
  String get currencyJpy => 'Japanese Yen';

  @override
  String get currencyCad => 'Canadian Dollar';

  @override
  String get currencyAud => 'Australian Dollar';

  @override
  String get currencySgd => 'Singapore Dollar';

  @override
  String get currencyMyr => 'Malaysian Ringgit';

  @override
  String get currencyIdr => 'Indonesian Rupiah';

  @override
  String get currencyBrl => 'Brazilian Real';

  @override
  String get collectionAccounts => 'accounts';

  @override
  String get collectionCategories => 'categories';

  @override
  String get collectionTransactions => 'transactions';

  @override
  String get collectionBudgets => 'budgets';

  @override
  String get collectionGoals => 'goals';

  @override
  String get collectionSubscriptions => 'subscriptions';

  @override
  String get collectionLoans => 'loans';

  @override
  String get collectionBillSplits => 'bill splits';

  @override
  String get collectionAssets => 'assets';

  @override
  String get collectionTemplates => 'templates';

  @override
  String countAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String countCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String countTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: '0 transactions',
    );
    return '$_temp0';
  }

  @override
  String countBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String countGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals',
      one: '1 goal',
    );
    return '$_temp0';
  }

  @override
  String countSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String countLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loans',
      one: '1 loan',
    );
    return '$_temp0';
  }

  @override
  String countBillSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bill splits',
      one: '1 bill split',
    );
    return '$_temp0';
  }

  @override
  String countAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String countTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates',
      one: '1 template',
    );
    return '$_temp0';
  }

  @override
  String get homeDisablePrivacy => 'Disable privacy mode';

  @override
  String get homeEnablePrivacy => 'Enable privacy mode';

  @override
  String get homeBudgetHealth => 'Budget health';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeRecentTransactions => 'Recent transactions';

  @override
  String get homeSeeAll => 'View all';

  @override
  String get homeNoTransactions =>
      'No transactions yet. Record your first expense or income to get started.';

  @override
  String get homeQuickTemplate => 'Template';

  @override
  String homeLoggedTemplate(String name) {
    return 'Logged \"$name\"';
  }

  @override
  String get homeTemplateLogError => 'Could not log this template.';

  @override
  String homeRolloverLabel(String amount) {
    return 'Rollover: $amount';
  }

  @override
  String get homeRolloverHiddenA11y => 'Rollover: amount hidden';

  @override
  String homeBudgetUsedA11y(String name) {
    return '$name budget used';
  }

  @override
  String homeSpentLabel(String amount) {
    return 'Spent: $amount';
  }

  @override
  String get homeSpentHiddenA11y => 'Spent: amount hidden';

  @override
  String homeLimitLabel(String amount) {
    return 'Limit: $amount';
  }

  @override
  String get homeLimitHiddenA11y => 'Limit: amount hidden';

  @override
  String get homeEstimatedNetWorth => 'Estimated net worth';

  @override
  String get homeNetWorthFormula => 'Assets + balance - debts';

  @override
  String get carouselTotalBalance => 'Total balance';

  @override
  String get carouselAllAccounts => 'All accounts';

  @override
  String carouselCardOf(String title, int index, int count) {
    return '$title, card $index of $count';
  }

  @override
  String get carouselNextCard => 'Next card';

  @override
  String get carouselPrevCard => 'Previous card';

  @override
  String carouselShowTitle(String title) {
    return 'Show $title';
  }

  @override
  String carouselExcludedSuffix(int count) {
    return ' ($count excluded)';
  }

  @override
  String get carouselMoneyIn => 'Money in';

  @override
  String get carouselMoneyOut => 'Money out';

  @override
  String get carouselNotInTotal => 'Not in total';

  @override
  String get carouselNotInTotalTooltip =>
      'This account is not counted in your total balance';

  @override
  String carouselOpenAccountHint(String name) {
    return 'Opens the activity for $name';
  }

  @override
  String get txTitle => 'Activity';

  @override
  String get txAddTooltip => 'Add transaction';

  @override
  String get txExportTooltip => 'Export filtered transactions to a spreadsheet';

  @override
  String get txExportEmpty => 'No transactions to export';

  @override
  String get txExportTitle => 'Export transactions';

  @override
  String get txSearchLabel => 'Search transactions';

  @override
  String get txSearchHint => 'Search title, tag, person, place, category...';

  @override
  String get txClearSearch => 'Clear search';

  @override
  String txRemoveFilterTooltip(String label) {
    return 'Remove filter: $label';
  }

  @override
  String txResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get txInPrefix => 'In: ';

  @override
  String get txOutPrefix => 'Out: ';

  @override
  String get txNoMatchingTitle => 'No matching transactions';

  @override
  String get txNoMatchingSubtitle =>
      'Nothing fits the current search and filters.';

  @override
  String get txClearSearchAndFilters => 'Clear search and filters';

  @override
  String get txEmptyTitle => 'No transactions yet';

  @override
  String get txEmptySubtitle =>
      'Your income, expenses, and transfers will appear here.';

  @override
  String get txOpenFilters => 'Open filters';

  @override
  String txOpenFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters, $count applied. Open filters',
      one: 'Filters, 1 applied. Open filters',
    );
    return '$_temp0';
  }

  @override
  String get txTileAccountFallback => 'Account';

  @override
  String get txTileCategoryFallback => 'Category';

  @override
  String get txTileTo => 'to';

  @override
  String get txTileRecurring => 'recurring';

  @override
  String get txTileOpenHint => 'Opens the transaction for editing';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortHighest => 'Highest amount';

  @override
  String get sortLowest => 'Lowest amount';

  @override
  String get datePresetAllTime => 'All time';

  @override
  String get datePresetToday => 'Today';

  @override
  String get datePresetThisWeek => 'This week';

  @override
  String get datePresetThisMonth => 'This month';

  @override
  String get datePresetLastMonth => 'Last month';

  @override
  String get datePresetLast3Months => 'Last 3 months';

  @override
  String get datePresetThisYear => 'This year';

  @override
  String get datePresetCustom => 'Custom range';

  @override
  String get filterRecurringChip => 'Recurring';

  @override
  String get filterAttachmentChip => 'With attachment';

  @override
  String get filterTitle => 'Filters';

  @override
  String get filterCloseTooltip => 'Close without applying';

  @override
  String get filterSortBy => 'Sort by';

  @override
  String get filterType => 'Type';

  @override
  String get filterTypeHint => 'Pick none to see every type.';

  @override
  String get filterDate => 'Date';

  @override
  String get filterSelectDates => 'Select dates';

  @override
  String get filterChangeDates => 'Change dates';

  @override
  String get filterAmount => 'Amount';

  @override
  String get filterAmountHint => 'Leave a box empty for no limit.';

  @override
  String get filterMinimum => 'Minimum';

  @override
  String get filterMaximum => 'Maximum';

  @override
  String get filterMinGtMaxError => 'Minimum is higher than maximum';

  @override
  String get filterAccounts => 'Accounts';

  @override
  String get filterCategories => 'Categories';

  @override
  String get filterLabels => 'Labels';

  @override
  String get filterPeople => 'People';

  @override
  String get filterPlaces => 'Places';

  @override
  String get filterMore => 'More';

  @override
  String get filterRecurringOnly => 'Recurring only';

  @override
  String get filterRecurringOnlySubtitle => 'Transactions marked as repeating';

  @override
  String get filterAttachmentOnly => 'With attachment only';

  @override
  String get filterNoMatches => 'Nothing matches these filters yet.';

  @override
  String filterShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
    );
    return '$_temp0';
  }

  @override
  String get txFormNewTitle => 'New transaction';

  @override
  String get txFormEditTitle => 'Edit transaction';

  @override
  String get txFormDeleteTooltip => 'Delete transaction';

  @override
  String get txFormDeleteTitle => 'Delete transaction?';

  @override
  String get txFormDeleteMessage =>
      'This will remove the transaction and update your account balances. You can undo briefly from the notice below.';

  @override
  String get txFormDeleted => 'Transaction deleted';

  @override
  String get txFormDiscardTitle => 'Discard changes?';

  @override
  String get txFormDiscardMessage =>
      'Your unsaved transaction details will be lost.';

  @override
  String get txFormTitlePayee => 'Title / payee';

  @override
  String get txFormTitlePayeeA11y => 'Title or payee';

  @override
  String get txFormTitleHint => 'e.g. Starbucks, Salary, Supermarket';

  @override
  String get txFormCategory => 'Category';

  @override
  String get txFormAccount => 'Account';

  @override
  String get txFormSourceAccount => 'Source account';

  @override
  String get txFormDestAccount => 'Destination account';

  @override
  String txFormDateA11y(String date) {
    return 'Transaction date, $date';
  }

  @override
  String txFormTimeA11y(String time) {
    return 'Transaction time, $time';
  }

  @override
  String get txFormAdditionalDetails =>
      'Additional details (person, place, tags, notes)';

  @override
  String get txFormNotes => 'Notes';

  @override
  String get txFormNotesHint => 'Add description or notes...';

  @override
  String get txFormPerson => 'Person';

  @override
  String get txFormPersonHint => 'Person (e.g. Alex)';

  @override
  String get txFormPlace => 'Place';

  @override
  String get txFormPlaceHint => 'Place (e.g. Airport)';

  @override
  String get txFormNewTag => 'New tag';

  @override
  String get txFormAddTagHint => 'Add tag (e.g. work, vacation)';

  @override
  String get txFormAddTagTooltip => 'Add tag';

  @override
  String get txFormHasAttachment => 'I kept the receipt';

  @override
  String get txFormRapidTitle => 'Rapid multi-entry mode';

  @override
  String get txFormRapidSubtitle =>
      'Keep date, account and category for fast batch logging';

  @override
  String get txFormSaveAsTemplate => 'Save as template';

  @override
  String get txFormTemplateSaved => 'Template saved';

  @override
  String get txFormSaveAndAdd => 'Log & add another';

  @override
  String get txFormSaveTransaction => 'Save transaction';

  @override
  String get txFormSavedNext => 'Transaction saved. Ready for next.';

  @override
  String txFormTypeA11y(String type) {
    return '$type transaction type';
  }

  @override
  String get txErrEnterTitle => 'Please enter a title / payee';

  @override
  String get txErrInvalidCalc =>
      'The calculation is not valid (check for a division by zero)';

  @override
  String get txErrEnterAmount => 'Please enter an amount greater than 0';

  @override
  String get txErrSelectAccount => 'Please select an account';

  @override
  String get txErrSelectDestAccount => 'Please select a destination account';

  @override
  String get txErrSameAccount =>
      'Transfer origin and destination must be different';

  @override
  String get calcNextNumber => 'Next number';

  @override
  String get calcRemoveLast => 'Remove the last step';

  @override
  String get calcClearAmount => 'Clear amount';

  @override
  String get calcResultPrefix => 'Result: ';

  @override
  String get calcInvalid => 'Invalid calculation';

  @override
  String calcCalculationA11y(String expr) {
    return 'Calculation: $expr';
  }

  @override
  String calcThenOp(String op) {
    return 'Then $op';
  }

  @override
  String get calcEqualsA11y => 'Calculate the result';

  @override
  String calcAddAmountA11y(int value) {
    return 'Add $value';
  }

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsAddTooltip => 'Add budget';

  @override
  String get budgetsNewTooltip => 'New budget';

  @override
  String get budgetsEmptyTitle => 'No budgets configured';

  @override
  String get budgetsEmptySubtitle =>
      'Create a budget to stay disciplined and track spending with rollover.';

  @override
  String get budgetsCreate => 'Create budget';

  @override
  String get budgetsEditTitle => 'Edit budget';

  @override
  String get budgetsDeleteTooltip => 'Delete budget';

  @override
  String get budgetsDeleteTitle => 'Delete budget?';

  @override
  String budgetsDeleteMessage(String name) {
    return '\"$name\" will be removed. Your transactions are not affected.';
  }

  @override
  String get budgetsDeleted => 'Budget deleted';

  @override
  String get budgetsOverBudget => 'Over budget';

  @override
  String get budgetsSpent => 'Spent';

  @override
  String get budgetsRemaining => 'Remaining';

  @override
  String get budgetsEffectiveLimit => 'Effective limit';

  @override
  String budgetsCarriedOver(String amount) {
    return 'Carried over: $amount';
  }

  @override
  String get budgetsCarriedOverHiddenA11y => 'Carried over: amount hidden';

  @override
  String budgetsOverspentLast(String amount) {
    return 'Overspent last period: $amount';
  }

  @override
  String get budgetsOverspentLastHiddenA11y =>
      'Overspent last period: amount hidden';

  @override
  String get budgetsNameLabel => 'Budget name';

  @override
  String get budgetsNameHint => 'e.g. Dining out, entertainment, groceries';

  @override
  String get budgetsLimitLabel => 'Spending limit';

  @override
  String get budgetsPeriodLabel => 'Budget cycle period';

  @override
  String get budgetsRolloverTitle => 'Enable rollover';

  @override
  String get budgetsRolloverSubtitle =>
      'Carries unused money forward or deducts overspent amounts';

  @override
  String get budgetsInitialRollover => 'Initial rollover balance (+ or -)';

  @override
  String get budgetsIncludedCategories => 'Included categories';

  @override
  String get budgetsAllCategoriesHint =>
      'Leave unselected to include all expense categories';

  @override
  String budgetsOrphanCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count missing or invalid category filters were cleared and will be updated when you save.',
      one: '1 missing or invalid category filter was cleared and will be updated when you save.',
    );
    return '$_temp0';
  }

  @override
  String get budgetsErrName => 'Please enter a budget name';

  @override
  String get budgetsErrLimit => 'Please enter a budget limit greater than 0';

  @override
  String get analyticsTitle => 'Analytics & reports';

  @override
  String get analyticsExportPdfTooltip => 'Export PDF statement';

  @override
  String get analyticsCreatingPdf => 'Creating PDF';

  @override
  String get analyticsPdfFailed =>
      'Could not create the PDF. Please try again.';

  @override
  String get analyticsExportPdfTitle => 'Export PDF statement';

  @override
  String get analyticsPeriodThisMonth => 'This month';

  @override
  String get analyticsPeriodLast3Months => 'Last 3 months';

  @override
  String get analyticsPeriodThisYear => 'This year';

  @override
  String get analyticsPeriodAllTime => 'All time';

  @override
  String get analyticsTotalIncome => 'Total income';

  @override
  String get analyticsTotalExpense => 'Total expense';

  @override
  String get analyticsNetCashFlow => 'Net cash flow';

  @override
  String get analyticsTrendTitle => 'Income vs expense';

  @override
  String get analyticsLegendIn => 'In';

  @override
  String get analyticsLegendOut => 'Out';

  @override
  String analyticsTrendA11y(String summary) {
    return 'Income versus expense, last 6 months. $summary';
  }

  @override
  String analyticsTrendMonthHidden(String month) {
    return '$month: income hidden, expense hidden';
  }

  @override
  String analyticsTrendMonth(String month, String income, String expense) {
    return '$month: income $income, expense $expense';
  }

  @override
  String get analyticsSpendingByCategory => 'Spending by category';

  @override
  String get analyticsNoExpenses => 'No expenses recorded for this period.';

  @override
  String get analyticsPdfBannerTitle => 'Export financial statement';

  @override
  String get analyticsPdfBannerSubtitle =>
      'Generate printable PDF with account balances & transactions ledger.';

  @override
  String get moreTitle => 'More features';

  @override
  String get moreAccounts => 'Accounts';

  @override
  String moreAccountsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bank, cash & cards',
      one: '1 bank, cash & card',
    );
    return '$_temp0';
  }

  @override
  String get moreCategories => 'Categories';

  @override
  String moreCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count custom categories',
      one: '1 custom category',
    );
    return '$_temp0';
  }

  @override
  String get moreGoals => 'Savings goals';

  @override
  String moreGoalsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count target milestones',
      one: '1 target milestone',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptions => 'Subscriptions & bills';

  @override
  String moreSubscriptionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recurring services',
      one: '1 recurring service',
    );
    return '$_temp0';
  }

  @override
  String get moreTemplates => 'Templates';

  @override
  String get moreTemplatesEmptySub => 'Log repeat items in one tap';

  @override
  String moreTemplatesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quick-add shortcuts',
      one: '1 quick-add shortcut',
    );
    return '$_temp0';
  }

  @override
  String moreTemplatesAttentionSub(int total, int broken) {
    return '$total shortcuts • $broken need attention';
  }

  @override
  String get moreLoans => 'Loans & debts';

  @override
  String moreLoansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active balances',
      one: '1 active balance',
    );
    return '$_temp0';
  }

  @override
  String get moreBillSplitter => 'Bill splitter';

  @override
  String moreBillSplitterSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count group expenses',
      one: '1 group expense',
    );
    return '$_temp0';
  }

  @override
  String get moreAssets => 'Assets & net worth';

  @override
  String moreAssetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portfolio assets',
      one: '1 portfolio asset',
    );
    return '$_temp0';
  }

  @override
  String get moreTags => 'Labels, people & places';

  @override
  String moreTagsSub(int tags, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      tags,
      locale: localeName,
      other: '$tags tags',
      one: '1 tag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get moreWidgets => 'Home screen widgets';

  @override
  String get moreSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsPrimaryCurrency => 'Primary currency';

  @override
  String get settingsPrivacyMode => 'Privacy mode';

  @override
  String get settingsExpenseCapture => 'Expense capture';

  @override
  String get settingsExpenseCaptureSub =>
      'Suggest expenses from payment notifications';

  @override
  String get settingsSectionBackup => 'Backup & restore';

  @override
  String get settingsBackupData => 'Back up my data';

  @override
  String get settingsBackupDataSub =>
      'Full backup (JSON). Use this to restore your data.';

  @override
  String get settingsRestoreData => 'Restore from backup';

  @override
  String get settingsRestoreDataSub =>
      'A JSON backup replaces your data. A CSV file adds transactions.';

  @override
  String get settingsExportCsv => 'Export to spreadsheet';

  @override
  String get settingsExportCsvSub =>
      'Transactions only (CSV). Not a full backup.';

  @override
  String get settingsUndoRestore => 'Undo last restore / reset';

  @override
  String get settingsUndoRestoreTitle => 'Undo last restore / reset?';

  @override
  String get settingsUndoRestoreMessage =>
      'This replaces your current data with what you had before it.';

  @override
  String get settingsRestoringPrev => 'Restoring previous data…';

  @override
  String get settingsPrevRestored => 'Previous data restored.';

  @override
  String get settingsNothingToUndo => 'Nothing to undo.';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsAboutLegal => 'About & legal';

  @override
  String get settingsSectionDanger => 'Danger zone';

  @override
  String get settingsResetAll => 'Reset all data';

  @override
  String get settingsResetTitle => 'Reset everything?';

  @override
  String get settingsResetMessage =>
      'All accounts, transactions, budgets, goals and other ledger records will be cleared. You can undo ledger records right after, but captured notification queue and approved apps are cleared immediately.';

  @override
  String get settingsResetConfirm => 'Reset all';

  @override
  String get settingsResetting => 'Resetting data…';

  @override
  String get settingsResetFailed =>
      'Could not reset your data. Nothing was cleared.';

  @override
  String get settingsResetDone => 'All data has been reset.';

  @override
  String get settingsPreparingBackup => 'Preparing backup…';

  @override
  String get settingsBackupFailed =>
      'Could not prepare the backup file. Please try again.';

  @override
  String get settingsBackupShareTitle => 'Back up your data';

  @override
  String get settingsPreparingCsv => 'Preparing spreadsheet…';

  @override
  String get settingsCsvFailed =>
      'Could not prepare the spreadsheet. Please try again.';

  @override
  String get settingsCsvShareTitle => 'Export to spreadsheet';

  @override
  String settingsAndMore(int count) {
    return '…and $count more';
  }

  @override
  String get settingsFileTooLarge =>
      'That file is too large to import (over 30 MB).';

  @override
  String get settingsInvalidFileExt =>
      'Choose a .json backup or a .csv spreadsheet file.';

  @override
  String get settingsReadingFile => 'Reading file…';

  @override
  String get settingsCorruptUtf8 =>
      'This backup file is corrupted or not valid UTF-8 text.';

  @override
  String get settingsImportFailed =>
      'Could not import this file. Please try again.';

  @override
  String get settingsCheckingBackup => 'Checking backup…';

  @override
  String settingsRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get settingsReplaceAllTitle => 'Replace all data?';

  @override
  String get settingsRestoreConfirm => 'Restore';

  @override
  String get settingsRestoring => 'Restoring your data…';

  @override
  String get settingsRestoreSuccess => 'Backup restored successfully.';

  @override
  String get settingsRestoredWithNotes => 'Restored with notes';

  @override
  String get settingsReadingCsv => 'Reading CSV…';

  @override
  String settingsCsvDupes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows are already in the app and were left out.',
      one: '1 row is already in the app and was left out.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows used the first account (name not recognised).',
      one: '1 row used the first account (name not recognised).',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows used a default category (name not recognised).',
      one: '1 row used a default category (name not recognised).',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows had no date and will be dated today.',
      one: '1 row had no date and will be dated today.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvSignInferred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rows had no Type; income/expense was taken from the +/- sign.',
      one: '1 row had no Type; income/expense was taken from the +/- sign.',
    );
    return '$_temp0';
  }

  @override
  String get settingsCsvSignUnavailable =>
      'Some rows have no Type and all amounts have the same sign, so they were added as expenses.';

  @override
  String get settingsCsvNothingNew =>
      'Nothing new to import: those rows are already in the app.';

  @override
  String get settingsCsvEmpty => 'No transactions to import.';

  @override
  String get settingsImportNotes => 'Import notes';

  @override
  String get settingsImporting => 'Importing…';

  @override
  String get settingsImportSaveFailed =>
      'Could not save the imported transactions, so nothing was added. Please try again.';

  @override
  String settingsImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count transactions.',
      one: 'Imported 1 transaction.',
    );
    return '$_temp0';
  }

  @override
  String get restoreSummaryContains => 'This backup contains:';

  @override
  String restoreSummaryContainsDate(String date) {
    return 'This backup, made $date, contains:';
  }

  @override
  String get restoreSummaryReplace => 'It will REPLACE your current data:';

  @override
  String restoreSummaryCarriedOver(String items) {
    return 'This older backup has no $items, so yours are kept.';
  }

  @override
  String get restoreSummaryUndoNote =>
      'Your current data is saved first, so you can undo this from Settings.';

  @override
  String get restoreSummaryNothing => 'nothing';

  @override
  String csvPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions?',
      one: 'Import 1 transaction?',
    );
    return '$_temp0';
  }

  @override
  String get csvTotalExpenses => 'Total expenses';

  @override
  String get csvTotalIncome => 'Total income';

  @override
  String get csvTotalTransfers => 'Total transfers';

  @override
  String get csvHideAmounts => 'Hide amounts';

  @override
  String get csvShowAmounts => 'Show amounts';

  @override
  String csvPreviewHiddenA11y(String title) {
    return '$title, amount hidden';
  }

  @override
  String csvSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows will be skipped.',
      one: '1 row will be skipped.',
    );
    return '$_temp0';
  }

  @override
  String csvDupesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duplicates were left out.',
      one: '1 duplicate was left out.',
    );
    return '$_temp0';
  }

  @override
  String csvNoDateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows have no date and will be dated today.',
      one: '1 row has no date and will be dated today.',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultAccNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows use your first account (name not recognised).',
      one: '1 row uses your first account (name not recognised).',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultCatNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows use a default category.',
      one: '1 row uses a default category.',
    );
    return '$_temp0';
  }

  @override
  String get csvNoTypeExpense => 'Rows with no Type are added as expenses.';

  @override
  String get csvUndoRightAfter => 'You can undo right after.';

  @override
  String csvImportButton(int count) {
    return 'Import $count';
  }

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsAddTooltip => 'Add account';

  @override
  String get accountsExcludedBadge => 'Excluded';

  @override
  String get accountsDeleteTitle => 'Delete account?';

  @override
  String accountsDeleteMessage(String name) {
    return '\"$name\" will be removed. Accounts that still have transactions cannot be deleted.';
  }

  @override
  String get accountsDeleted => 'Account deleted';

  @override
  String get accountsEditTitle => 'Edit account';

  @override
  String get accountsNewTitle => 'New account';

  @override
  String get accountsNameLabel => 'Account name';

  @override
  String get accountsNameHint => 'e.g. Chase Checking, Cash Wallet';

  @override
  String get accountsErrName => 'Please enter an account name';

  @override
  String get accountsCurrentBalance => 'Current balance';

  @override
  String get accountsInitialBalance => 'Initial balance';

  @override
  String get accountsTypeLabel => 'Account type';

  @override
  String get accountsColorAccent => 'Color accent';

  @override
  String get accountsExcludeSwitch => 'Exclude from total balance';

  @override
  String get accountsUpdateButton => 'Update account';

  @override
  String get accountsMinOneRequired => 'At least one account is required.';

  @override
  String accountsStillInUse(String usage) {
    return 'This account is still used by $usage. Move or delete those first.';
  }

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesAddTooltip => 'Add category';

  @override
  String get categoriesEditTitle => 'Edit category';

  @override
  String get categoriesNewTitle => 'New category';

  @override
  String get categoriesNameLabel => 'Category name';

  @override
  String get categoriesNameHint => 'e.g. Groceries, Gym, Salary';

  @override
  String get categoriesErrName => 'Please enter a category name';

  @override
  String get categoriesErrDuplicate =>
      'A category with this name already exists';

  @override
  String get categoriesSelectIcon => 'Select icon';

  @override
  String get categoriesColorPalette => 'Color palette';

  @override
  String get categoriesUpdateButton => 'Update category';

  @override
  String get categoriesDeleteAction => 'Delete category';

  @override
  String get categoriesDeleteTitle => 'Delete category?';

  @override
  String categoriesDeleteMessage(String name, String fallback) {
    return 'Transactions, budgets, subscriptions and templates using \"$name\" will be moved to \"$fallback\".';
  }

  @override
  String get categoriesCannotDeleteDefault =>
      'This is the catch-all category and cannot be deleted.';

  @override
  String get goalsTitle => 'Savings goals';

  @override
  String get goalsNewTooltip => 'New goal';

  @override
  String get goalsEmptyTitle => 'No savings goals';

  @override
  String get goalsEmptySubtitle =>
      'Set a target for an emergency fund, travel, or big purchase!';

  @override
  String get goalsCreate => 'Create goal';

  @override
  String get goalsEditTitle => 'Edit goal';

  @override
  String get goalsNewTitle => 'New savings goal';

  @override
  String get goalsDeleteTooltip => 'Delete goal';

  @override
  String get goalsDeleteTitle => 'Delete goal?';

  @override
  String goalsDeleteMessage(String name) {
    return 'Delete \"$name\"? You can undo right after.';
  }

  @override
  String goalsDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String goalsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get goalsPastDue => 'Due date passed';

  @override
  String get goalsEditTooltip => 'Edit goal';

  @override
  String goalsSavedA11y(String name) {
    return '$name saved';
  }

  @override
  String get goalsSavedLabel => 'Saved';

  @override
  String get goalsTargetLabel => 'Target';

  @override
  String get goalsAddFunds => 'Add funds';

  @override
  String goalsContributeTitle(String name) {
    return 'Contribute to $name';
  }

  @override
  String get goalsAmountToAdd => 'Amount to add';

  @override
  String get goalsNoteOptional => 'Note (optional)';

  @override
  String goalsAddedFunds(String amount, String name) {
    return 'Added $amount to $name.';
  }

  @override
  String get goalsNameLabel => 'Goal name';

  @override
  String get goalsNameHint => 'e.g. Emergency Fund, New Laptop, Vacation';

  @override
  String get goalsTargetAmount => 'Target amount';

  @override
  String get goalsCurrentSaved => 'Current saved';

  @override
  String get goalsStartingAmount => 'Starting amount';

  @override
  String get goalsTargetDate => 'Target date';

  @override
  String goalsTargetDateA11y(String date) {
    return 'Target date, $date';
  }

  @override
  String get goalsNotesHint => 'Notes or motivations...';

  @override
  String get goalsErrName => 'Please enter goal name';

  @override
  String get goalsErrTarget => 'Target amount must be greater than 0';

  @override
  String get errAmountGtZero => 'Enter an amount greater than 0';

  @override
  String get subsTitle => 'Subscriptions & bills';

  @override
  String get subsAddTooltip => 'Add subscription';

  @override
  String get subsMonthlyBurnRate => 'Monthly burn rate';

  @override
  String subsActiveCount(int count) {
    return '$count active';
  }

  @override
  String get subsPausedBadge => 'Paused';

  @override
  String get subsEmptyTitle => 'No subscriptions';

  @override
  String get subsEmptySubtitle =>
      'Track Netflix, Spotify, gym memberships, and renewal alerts in one place.';

  @override
  String subsDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Due in $count days',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get subsPaidCycle => 'Paid for this cycle';

  @override
  String get subsNeedsAttention =>
      'Needs attention: missing account or expense category. Tap to fix.';

  @override
  String subsActiveA11y(String name) {
    return '$name active';
  }

  @override
  String get subsPausedTooltip => 'Paused subscription cannot be logged';

  @override
  String get subsFixFirstTooltip => 'Fix missing account or category first';

  @override
  String get subsLogExpenseTooltip => 'Log this payment as an expense';

  @override
  String get subsLogAgainTitle => 'Log again?';

  @override
  String subsLogAgainMessage(String name) {
    return '\"$name\" was already logged for this billing cycle. Log another payment?';
  }

  @override
  String get subsLogAnyway => 'Log anyway';

  @override
  String get subsLogFailed => 'Could not log this subscription payment.';

  @override
  String subsLoggedNotice(String name) {
    return 'Logged $name as an expense';
  }

  @override
  String get subsDeleteTitle => 'Delete subscription?';

  @override
  String subsDeleteMessage(String name) {
    return '\"$name\" will stop being tracked.';
  }

  @override
  String get subsDeleted => 'Subscription deleted';

  @override
  String get subsEditTitle => 'Edit subscription';

  @override
  String get subsNewTitle => 'New subscription';

  @override
  String get subsServiceName => 'Service name';

  @override
  String get subsServiceHint => 'e.g. Netflix, Spotify, Gym, iCloud';

  @override
  String get subsErrName => 'Please enter a service name';

  @override
  String get subsBillingCycle => 'Billing cycle';

  @override
  String subsBillingDay(int day) {
    return 'Billing day of month: $day';
  }

  @override
  String subsBillingDayA11y(int day) {
    return 'Billing day $day of the month';
  }

  @override
  String get subsBillingMonth => 'Billing month';

  @override
  String get subsUpdateButton => 'Update subscription';

  @override
  String get loansTitle => 'Loans & shared money';

  @override
  String loansTabLent(int count) {
    return 'Lent ($count)';
  }

  @override
  String loansTabBorrowed(int count) {
    return 'Borrowed ($count)';
  }

  @override
  String get loansAddTooltip => 'Add loan';

  @override
  String get loansTheyOweMe => 'They owe me';

  @override
  String get loansIOweThem => 'I owe them';

  @override
  String get loansEmptyLentTitle => 'No lent money';

  @override
  String get loansEmptyBorrowedTitle => 'No borrowed money';

  @override
  String get loansEmptyLentSub =>
      'Keep track of money lent to friends or coworkers.';

  @override
  String get loansEmptyBorrowedSub => 'Keep track of money you borrowed.';

  @override
  String get loansLogLent => 'Log lent money';

  @override
  String get loansLogBorrowed => 'Log borrowed money';

  @override
  String loansDueDatePrefix(String date) {
    return 'Due $date';
  }

  @override
  String get loansSettled => 'Settled';

  @override
  String loansRemainingOf(String amount) {
    return 'Remaining of $amount';
  }

  @override
  String get loansRemainingHiddenA11y => 'Remaining amount hidden';

  @override
  String loansRepaymentA11y(String name) {
    return 'Repayment progress with $name';
  }

  @override
  String get loansDeleteTitle => 'Delete this loan?';

  @override
  String loansDeleteMessage(String name) {
    return 'The loan with $name and its payment history will be removed.';
  }

  @override
  String get loansDeleted => 'Loan deleted';

  @override
  String get loansRecordPayment => 'Record payment';

  @override
  String get loansNewTitle => 'New loan / debt';

  @override
  String get loansSegLent => 'I lent (they owe me)';

  @override
  String get loansSegBorrowed => 'I borrowed (I owe)';

  @override
  String get loansContactName => 'Contact name';

  @override
  String get loansContactHint => 'e.g. Alex, Priya, Mom';

  @override
  String get loansErrContact => 'Please enter a contact name';

  @override
  String get loansNotesReason => 'Notes / reason (optional)';

  @override
  String loansDueDateA11y(String date) {
    return 'Due date, $date';
  }

  @override
  String get loansSelectDueDate => 'Select due date';

  @override
  String loansDueLabel(String date) {
    return 'Due: $date';
  }

  @override
  String loansRecordTitle(String name) {
    return 'Record payment ($name)';
  }

  @override
  String get loansPaymentAmount => 'Payment amount';

  @override
  String get loansPaymentNoteHint => 'Note (e.g. Venmo, Cash)';

  @override
  String get loansConfirmPayment => 'Confirm payment';

  @override
  String loansCappedNotice(String amount) {
    return 'Recorded $amount, the amount still owed.';
  }

  @override
  String get billsTitle => 'Bill splitter';

  @override
  String get billsNewTooltip => 'New bill split';

  @override
  String get billsEmptyTitle => 'No shared bills';

  @override
  String get billsEmptySubtitle =>
      'Split restaurant checks, group trips, and groceries with friends.';

  @override
  String get billsSplitAction => 'Split a bill';

  @override
  String billsSummary(String total, String collected) {
    return 'Total $total, collected $collected';
  }

  @override
  String get billsSummaryHiddenA11y =>
      'Total: amount hidden, Collected: amount hidden';

  @override
  String get billsDeleteTitle => 'Delete this bill?';

  @override
  String billsDeleteMessage(String title) {
    return '\"$title\" and its payment status will be removed.';
  }

  @override
  String get billsDeleted => 'Bill deleted';

  @override
  String billsCollectedA11y(String title) {
    return '$title collected';
  }

  @override
  String get billsParticipantsLabel => 'Participants:';

  @override
  String billsMarkUnpaid(String name) {
    return 'Mark $name as unpaid';
  }

  @override
  String billsMarkPaid(String name) {
    return 'Mark $name as paid';
  }

  @override
  String get billsNewSheetTitle => 'Split a new bill';

  @override
  String get billsTitleLabel => 'Bill title';

  @override
  String get billsTitleHint => 'e.g. Dinner with Friends, Airbnb, Road Trip';

  @override
  String get billsTotalLabel => 'Total bill';

  @override
  String get billsNamesLabel => 'Participants (comma-separated)';

  @override
  String get billsNamesHint => 'e.g. Alex, Maria, David, Me';

  @override
  String get billsErrTitle => 'Please enter a bill title';

  @override
  String get billsErrNames => 'Enter at least one participant';

  @override
  String get billsCreateButton => 'Split evenly & create';

  @override
  String get assetsTitle => 'Assets & net worth';

  @override
  String get assetsAddTooltip => 'Add asset';

  @override
  String get assetsTotalNetWorth => 'Total net worth';

  @override
  String get assetsBankAndCash => 'Bank & cash';

  @override
  String get assetsTrackedAssets => 'Tracked assets';

  @override
  String get assetsMoneyLent => 'Money lent';

  @override
  String get assetsDebtsOwed => 'Debts owed';

  @override
  String get assetsEmptyTitle => 'No assets logged';

  @override
  String get assetsEmptySubtitle =>
      'Track your investments, real estate, gold, and crypto portfolios alongside daily spending.';

  @override
  String get assetsAddFirst => 'Add first asset';

  @override
  String assetsUpdatedMeta(String type, String date) {
    return '$type, updated $date';
  }

  @override
  String get assetsEditTooltip => 'Edit asset';

  @override
  String get assetsDeleteTooltip => 'Delete asset';

  @override
  String get assetsDeleteTitle => 'Delete asset?';

  @override
  String assetsDeleteMessage(String name) {
    return '\"$name\" will be removed from your net worth.';
  }

  @override
  String get assetsDeleted => 'Asset deleted';

  @override
  String get assetsEditTitle => 'Edit asset';

  @override
  String get assetsNewTitle => 'New asset';

  @override
  String get assetsNameLabel => 'Asset name';

  @override
  String get assetsNameHint => 'e.g. S&P 500 Index, Bitcoin, Apartment 4B';

  @override
  String get assetsErrName => 'Please enter an asset name';

  @override
  String get assetsErrValue => 'Enter a value greater than 0';

  @override
  String get assetsCurrentValue => 'Current value';

  @override
  String get assetsCategoryLabel => 'Asset category';

  @override
  String get assetsUpdateButton => 'Update asset';

  @override
  String get tagsTitle => 'Labels, people & places';

  @override
  String tagsTabLabels(int count) {
    return 'Labels ($count)';
  }

  @override
  String tagsTabPeople(int count) {
    return 'People ($count)';
  }

  @override
  String tagsTabPlaces(int count) {
    return 'Places ($count)';
  }

  @override
  String get tagsEmpty =>
      'No entries yet. Add labels, people, or places to transactions to see them here.';

  @override
  String tagsTxBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tx',
      one: '1 tx',
    );
    return '$_temp0';
  }

  @override
  String get templatesTitle => 'Templates';

  @override
  String get templatesAddTooltip => 'Create a new template';

  @override
  String get templatesEmptyTitle => 'No templates yet';

  @override
  String get templatesEmptySubtitle =>
      'Save the things you log again and again, like coffee or lunch, and add them in one tap.';

  @override
  String get templatesCreate => 'Create a template';

  @override
  String templatesAttentionBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count templates need attention. Their account or category was deleted.',
      one: '1 template needs attention. Its account or category was deleted.',
    );
    return '$_temp0';
  }

  @override
  String get templatesNoAccount => 'No account';

  @override
  String get templatesNoCategory => 'No category';

  @override
  String templatesNeedsAttentionPrefix(String issue) {
    return 'Needs attention: $issue';
  }

  @override
  String templatesMoreActions(String name) {
    return 'More actions for $name';
  }

  @override
  String get templatesFixButton => 'Fix this template';

  @override
  String templatesLogNow(String name) {
    return 'Log \"$name\" now';
  }

  @override
  String templatesDuplicated(String name) {
    return 'Duplicated \"$name\"';
  }

  @override
  String get templatesDeleteTitle => 'Delete template?';

  @override
  String templatesDeleteMessage(String name) {
    return '\"$name\" will be removed. Transactions you already logged with it are not affected.';
  }

  @override
  String get templatesDeleted => 'Template deleted';

  @override
  String get templatesEditTitle => 'Edit template';

  @override
  String get templatesNewTitle => 'New template';

  @override
  String get templatesEditorHint =>
      'A template fills in a transaction for you so you can log it in one tap.';

  @override
  String templatesIssueBanner(String issues) {
    return 'This template needs attention before it can be used: $issues';
  }

  @override
  String get templatesNameLabel => 'Template name';

  @override
  String get templatesNameHint => 'e.g. Morning coffee';

  @override
  String get templatesTypeA11y => 'Transaction type';

  @override
  String get templatesPayeeLabel => 'Payee or description (optional)';

  @override
  String get templatesPayeeHelper =>
      'Shown on the transaction. Defaults to the template name.';

  @override
  String get templatesNotesLabel => 'Notes (optional)';

  @override
  String get templatesSaveChanges => 'Save changes';

  @override
  String get templatesSaveButton => 'Save template';

  @override
  String get templatesSelectorEmpty => 'No templates saved yet.';

  @override
  String get templatesSelectorBroken =>
      'Needs attention. Open Manage to fix it.';

  @override
  String templatesSelectorHiddenA11y(String title) {
    return '$title, amount hidden';
  }

  @override
  String get captureTitle => 'Expense capture';

  @override
  String get captureDisclosureTitle => 'Read payment notifications?';

  @override
  String get captureDisclosureBody =>
      'To suggest expenses, Coinpath reads new notifications on this phone, including while the app is closed, and looks for payments.\n\n• From apps you switch on, it saves the amount, merchant, app name and time for you to review.\n• From a new payment app, it holds only the first payment so you can review it and choose whether to switch that app on.\n• Messaging, SMS and email apps are ignored.\n• Everything stays on this phone. Notification text is never saved or sent anywhere.\n\nYou can turn this off at any time.';

  @override
  String get captureNotNow => 'Not now';

  @override
  String get captureAgree => 'Agree';

  @override
  String get captureNoAccessSettings =>
      'This phone does not offer notification access.';

  @override
  String get captureNoAppInfo => 'Could not open app info settings.';

  @override
  String get captureReconnected => 'Listener reconnected.';

  @override
  String get captureStillPaused =>
      'Still paused. Turn notification access off and on again.';

  @override
  String get captureToggleTitle => 'Read payment notifications';

  @override
  String get captureToggleSubtitle =>
      'Suggests expenses for you to review. Nothing is added by itself.';

  @override
  String get captureNeedAccessMsg =>
      'Allow notification access to finish. If the switch is greyed out, open App info, tap ⋮, then “Allow restricted settings”.';

  @override
  String get captureOpenSettings => 'Open settings';

  @override
  String get captureAppInfo => 'App info';

  @override
  String get capturePausedMsg =>
      'Listener is paused by Android. Tap Reconnect, or set Battery to Unrestricted in App info if this keeps happening.';

  @override
  String get captureReconnect => 'Reconnect';

  @override
  String captureToReviewHeader(int count) {
    return 'To review ($count)';
  }

  @override
  String get captureAppsHeader => 'Apps to capture from';

  @override
  String get captureNoAppsTitle => 'No apps yet';

  @override
  String get captureNoAppsSubtitle =>
      'After a bank or e-wallet sends a payment notification, its first payment appears in “To review” and the app is listed here.';

  @override
  String get captureMissingTitle => 'Missing payments?';

  @override
  String get captureMissingSubtitle =>
      'Some phones stop apps in the background. In App info, set Battery to Unrestricted. Force stop also pauses capture until you open Coinpath again.';

  @override
  String captureSavedEnabled(String app) {
    return 'Saved and enabled $app.';
  }

  @override
  String captureSavedStillOff(String app) {
    return 'Saved. $app is still off. Turn it on in Capture settings.';
  }

  @override
  String get captureNewApp => 'New app';

  @override
  String get captureMaybeRecorded => 'May already be recorded';

  @override
  String get captureOtherCurrency =>
      'Other currency: enter the amount yourself';

  @override
  String captureDismissTooltip(String title) {
    return 'Dismiss $title';
  }

  @override
  String captureReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments to review',
      one: '1 payment to review',
    );
    return '$_temp0';
  }

  @override
  String get widgetQuickAdd => 'Quick add';

  @override
  String get widgetOverview => 'Overview';

  @override
  String get widgetBudgets => 'Budgets';

  @override
  String get widgetsTitle => 'Home screen widgets';

  @override
  String get widgetsPinFallback =>
      'Press and hold your home screen, then choose Widgets.';

  @override
  String get widgetsIosHint =>
      'Press and hold your home screen, tap +, then search Coinpath.';

  @override
  String get widgetsAdded => 'Added';

  @override
  String widgetsAddedA11y(String title) {
    return '$title widget is on your home screen';
  }

  @override
  String widgetsConfirmingA11y(String title) {
    return 'Confirming $title widget';
  }

  @override
  String widgetsAddA11y(String title) {
    return 'Add $title widget to home screen';
  }

  @override
  String get exportTitleDefault => 'Export file';

  @override
  String get exportSaveDevice => 'Save to this device';

  @override
  String get exportShare => 'Share';

  @override
  String exportSavedNotice(String fileName) {
    return 'Saved $fileName';
  }

  @override
  String get exportFailedNotice =>
      'Could not export the file. Please try again.';

  @override
  String get aboutLegalTitle => 'About & legal';

  @override
  String get aboutPrivacyPolicy => 'Privacy Policy';

  @override
  String get aboutTermsOfService => 'Terms of Service';

  @override
  String get aboutReplayIntro => 'Replay intro';

  @override
  String legalMeta(String date, int version) {
    return 'Last updated $date  ·  Version $version';
  }

  @override
  String get legalContactTitle =>
      'Questions, privacy requests or data deletion';

  @override
  String get legalSendEmail => 'Send email';

  @override
  String get legalCopyEmail => 'Copy email address';

  @override
  String legalNoEmailApp(String email) {
    return 'No email app found. You can write to $email.';
  }

  @override
  String get legalEmailCopied => 'Email address copied';

  @override
  String get reconsentTitle => 'We’ve updated our terms';

  @override
  String get reconsentBody =>
      'Please review the updated Terms of Service and Privacy Policy to keep using Coinpath. The records on your device are not affected.';

  @override
  String get reconsentReadTerms => 'Read Terms of Service';

  @override
  String get reconsentReadPrivacy => 'Read Privacy Policy';

  @override
  String get reconsentAccept => 'Accept and continue';

  @override
  String get reconsentSaveFailed =>
      'Could not save your choice. Please try again.';

  @override
  String get onboardingSlide1Title => 'Your money, at a glance';

  @override
  String get onboardingSlide1Body =>
      'Track accounts, spending, budgets, and savings goals in one private ledger on your phone.';

  @override
  String get onboardingSlide1PreviewLabel =>
      'Sample of the home screen: a balance card with income and expenses, and recent transactions';

  @override
  String get onboardingSlide2Title => 'Log it in seconds';

  @override
  String get onboardingSlide2Body =>
      'Add up items with the built-in calculator buttons, like 12.50 + 3.20. Save frequent purchases as templates for one-tap logging.';

  @override
  String get onboardingSlide2PreviewLabel =>
      'Sample of the amount field adding two typed amounts, and template shortcuts';

  @override
  String get onboardingSlide3Title => 'Private by design';

  @override
  String get onboardingSlide3Body =>
      'Stored on this device. Your phone\'s backup may keep a copy.';

  @override
  String get onboardingSlide3Point1 => 'No account, ads or tracking.';

  @override
  String get onboardingSlide3Point2 =>
      'No special permissions needed to track manually. Optional notification access is only used if you enable expense capture; Coinpath never asks for your camera, contacts, or location.';

  @override
  String get onboardingSlide3Point3 =>
      'Files are saved or shared only when you choose to back up or export, using your phone’s own file picker.';

  @override
  String get onboardingSlide3Point4 =>
      'You can export or reset your data any time in Settings.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingDone => 'Done';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingTickToContinue =>
      'Confirm the terms and age requirement to continue.';

  @override
  String onboardingPageOf(int index, int count) {
    return 'Page $index of $count';
  }

  @override
  String get onboardingReplayAgreed => 'You agreed to the current terms.';

  @override
  String onboardingReplayAgreedOn(String date) {
    return 'You agreed to the current terms on $date.';
  }

  @override
  String get onboardingSampleBadge => 'SAMPLE';

  @override
  String get onboardingSampleBreakfast => 'Breakfast';

  @override
  String get onboardingSampleTrain => 'Train';

  @override
  String get onboardingSampleCoffee => 'Coffee';

  @override
  String get onboardingSampleScreen => 'Sample screen';

  @override
  String get reorderMoveEarlier => 'Move earlier';

  @override
  String get reorderMoveLater => 'Move later';

  @override
  String get calcOpPlus => 'plus';

  @override
  String get calcOpMinus => 'minus';

  @override
  String get calcOpTimes => 'times';

  @override
  String get calcOpDividedBy => 'divided by';

  @override
  String get templateErrNameEmpty => 'Give the template a name';

  @override
  String templateErrNameTooLong(int max) {
    return 'Keep the name under $max characters';
  }

  @override
  String templateErrNameDuplicate(String name) {
    return 'You already have a template called \"$name\"';
  }

  @override
  String get templateErrAmountTooLarge => 'That amount is too large';

  @override
  String get templateErrNoTransfer => 'Transfers can\'t be saved as templates';

  @override
  String get templateIssuePickAccount => 'Pick an account';

  @override
  String get templateIssueAccountDeleted =>
      'The account for this template was deleted. Pick another.';

  @override
  String get templateIssuePickCategory => 'Pick a category';

  @override
  String get templateIssueCategoryDeleted =>
      'The category for this template was deleted. Pick another.';

  @override
  String get templateIssuePickIncomeCategory => 'Pick an income category';

  @override
  String get templateIssuePickExpenseCategory => 'Pick an expense category';

  @override
  String get subsErrAccountMissing =>
      'The account for this subscription no longer exists. Edit it to pick another account.';

  @override
  String get subsErrCategoryInvalid =>
      'The category for this subscription is missing or not an expense category. Edit it to pick one.';

  @override
  String get subsErrSaveFailed =>
      'Could not save the subscription payment. Please try again.';

  @override
  String get templatesErrNotFound => 'That template no longer exists.';

  @override
  String templatesErrNeedsAttention(String name, String issue) {
    return '\"$name\" needs attention: $issue';
  }

  @override
  String get templatesErrSaveFailed =>
      'Could not save this transaction, so nothing was logged.';

  @override
  String get restoreErrInconsistent =>
      'This backup is inconsistent and cannot be restored. Nothing was changed.';

  @override
  String get restoreErrSaveFailed =>
      'The backup could not be saved to this device, so nothing was changed.';

  @override
  String get csvWarnInvoiceList =>
      'This looks like an invoice or order list, not your transactions. Check the rows below before importing.';

  @override
  String get csvWarnMissingColumns =>
      'This file has no Type, Account or Category column. Check that these are your transactions.';

  @override
  String get pdfReportTitle => 'Coinpath financial report';

  @override
  String get pdfAllTimeStatement => 'All-time financial statement';

  @override
  String pdfGeneratedOn(String date) {
    return 'Generated: $date';
  }

  @override
  String get pdfNetSavings => 'Net savings';

  @override
  String get pdfAccountBalances => 'Account balances';

  @override
  String get pdfColAccountName => 'Account name';

  @override
  String get pdfColCurrentBalance => 'Current balance';

  @override
  String pdfTransactionLedger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transaction Ledger ($count entries)',
      one: 'Transaction Ledger (1 entry)',
    );
    return '$_temp0';
  }

  @override
  String get pdfColDescription => 'Description';

  @override
  String consentAgreementText(String terms, String privacy) {
    return 'I have read and agree to the $terms and $privacy.';
  }

  @override
  String get captureSettingsTitle => 'Capture settings';

  @override
  String get captureDismiss => 'Dismiss';

  @override
  String captureSaveA11y(String title) {
    return 'Save $title';
  }

  @override
  String captureEditA11y(String title) {
    return 'Edit $title';
  }

  @override
  String get captureReviewAction => 'Review';

  @override
  String captureReviewA11y(String title) {
    return 'Review $title';
  }

  @override
  String get captureEnterAmount => 'Enter amount';

  @override
  String get captureChooseCategory => 'Choose category';

  @override
  String get captureChooseAccount => 'Choose account';

  @override
  String captureSaveReady(int count) {
    return 'Save $count ready';
  }

  @override
  String captureSavedOne(String title) {
    return 'Saved $title';
  }

  @override
  String captureSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments saved',
      one: '1 payment saved',
    );
    return '$_temp0';
  }

  @override
  String captureDismissed(String title) {
    return 'Dismissed $title';
  }

  @override
  String captureDismissedNewApp(String app) {
    return 'Dismissed. $app stays off; turn it on in Capture settings.';
  }

  @override
  String get captureAllCaughtUp => 'All caught up';

  @override
  String get captureAllCaughtUpBody =>
      'New payment notifications will appear here.';

  @override
  String get captureLoadFailed => 'Couldn’t load captured payments.';

  @override
  String get captureRetry => 'Try again';

  @override
  String get captureTurnOn => 'Turn on';

  @override
  String get captureTurnOff => 'Turn off';

  @override
  String get captureTurnOffTitle => 'Turn off expense capture?';

  @override
  String get captureTurnOffBody =>
      'Payments waiting for review and your app choices will be deleted.';

  @override
  String get captureExpiresSoon => 'Removed soon if not reviewed';

  @override
  String get captureQueueFull =>
      'The review list is full. New payments will replace the oldest.';

  @override
  String captureAllowFuture(String app) {
    return 'Capture future payments from $app';
  }

  @override
  String get csvImportedItem => 'Imported item';

  @override
  String get csvErrNotTextCsv =>
      'This is not a text CSV file. Export it as CSV (UTF-8) and try again.';

  @override
  String get csvErrUnclosedQuote =>
      'A quoted value is never closed, so the file is damaged. Nothing was imported.';

  @override
  String csvErrTooManyRows(int rowCount, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'This file has $rowCount rows; the limit is $limit rows per import. Split it and import the parts.',
      one:
          'This file has $rowCount rows; the limit is 1 row per import. Split it and import the parts.',
    );
    return '$_temp0';
  }

  @override
  String csvErrTooManyRowsOverLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'This file has more than $limit rows; the limit is $limit rows per import. Split it and import the parts.',
      one: 'This file has more than 1 row; the limit is 1 row per import. Split it and import the parts.',
    );
    return '$_temp0';
  }

  @override
  String csvErrMissingRequiredColumn(String column) {
    return 'No $column column found. The first row must contain column names such as Date, Title, Amount.';
  }

  @override
  String get csvErrNoAccounts =>
      'There are no accounts to import into. Create an account first.';

  @override
  String csvErrRowExtraValues(int row) {
    return 'Row $row: has more values than there are columns';
  }

  @override
  String csvErrRowTextTooLongOrTags(int row) {
    return 'Row $row: text is too long or there are too many tags';
  }

  @override
  String csvErrRowInvalidAmount(int row) {
    return 'Row $row: amount is missing or not a number';
  }

  @override
  String csvErrRowAmountTooLarge(int row) {
    return 'Row $row: amount is unrealistically large';
  }

  @override
  String csvErrRowInvalidDate(int row, String value) {
    return 'Row $row: unrecognised or impossible date \"$value\"';
  }

  @override
  String csvErrRowInvalidTransfer(int row) {
    return 'Row $row: transfer needs a different, existing destination account';
  }

  @override
  String get backupErrUnexpected =>
      'This file contains unexpected or damaged values, so nothing was imported.';

  @override
  String get backupErrInvalidJson => 'The file is not valid JSON.';

  @override
  String get backupErrNotJsonObject =>
      'Unexpected file structure (expected a JSON object).';

  @override
  String get backupErrDifferentApp =>
      'This backup was made by a different app.';

  @override
  String get backupErrInvalidVersion =>
      'This file has an invalid version number.';

  @override
  String backupErrNewerSchema(int version) {
    return 'This backup comes from a newer app version (schema $version). Update the app and try again.';
  }

  @override
  String get backupErrNoData => 'No Coinpath data found in this file.';

  @override
  String backupErrIncomplete(String collections) {
    return 'This backup is incomplete (missing $collections). It may have been cut off or edited, so nothing was imported.';
  }

  @override
  String backupErrCollectionNotList(String collection) {
    return '\"$collection\" must be a list.';
  }

  @override
  String backupErrTooManyRecords(int limit) {
    return 'This backup contains too many records (over $limit); nothing was imported.';
  }

  @override
  String backupErrDuplicateId(String collection, String id) {
    return 'Two $collection share the same id (\"$id\"); nothing was imported.';
  }

  @override
  String backupErrInvalidRecord(int record, String collection, String reason) {
    return 'Record #$record in \"$collection\" is not valid ($reason); nothing was imported.';
  }

  @override
  String backupErrDamagedRecord(int record, String collection) {
    return 'Record #$record in \"$collection\" is damaged; nothing was imported.';
  }

  @override
  String backupErrInvalidHeaderField(String field) {
    return 'The $field in this backup is not valid.';
  }

  @override
  String get backupErrNoAccounts =>
      'This backup contains no accounts, so restoring it would erase your data and leave nothing. Nothing was imported.';

  @override
  String get backupErrInvalidCounts =>
      'The record counts in this file are not valid.';

  @override
  String backupErrCountMismatch(int expected, String collection, int actual) {
    return 'This file lists $expected $collection but contains $actual. It may have been cut off or edited, so nothing was imported.';
  }

  @override
  String backupErrOrphanAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transactions refer to an account that is not in this backup, so it cannot be restored safely.',
      one: '1 transaction refers to an account that is not in this backup, so it cannot be restored safely.',
    );
    return '$_temp0';
  }

  @override
  String get backupReasonMissingId => 'missing id';

  @override
  String get backupReasonNestedTooDeeply => 'record is nested too deeply';

  @override
  String backupReasonOutOfRange(String field) {
    return '$field is out of range';
  }

  @override
  String backupReasonTooLong(String field) {
    return '$field is too long';
  }

  @override
  String backupReasonInvalidDate(String field) {
    return '$field is not a real date';
  }

  @override
  String backupReasonMustBeStringList(String field) {
    return '$field must be a list of strings';
  }

  @override
  String backupReasonMissingOrOutOfRange(String field) {
    return '$field is missing or out of range';
  }

  @override
  String backupReasonMustBeGreaterThanZero(String field) {
    return '$field must be greater than zero';
  }

  @override
  String backupReasonUnknownType(String field, String value) {
    return 'unknown $field type \"$value\"';
  }

  @override
  String backupReasonMustBeText(String field) {
    return '$field must be text';
  }

  @override
  String get backupReasonCategoryNameMissing => 'category name is missing';

  @override
  String get backupReasonTransferDestination =>
      'transfer needs a different destination account';

  @override
  String backupReasonUnknownBudgetPeriod(String value) {
    return 'unknown budget period \"$value\"';
  }

  @override
  String backupReasonMustBeList(String field) {
    return '$field must be a list';
  }

  @override
  String backupReasonMustBeObject(String field) {
    return '$field must be an object';
  }

  @override
  String get backupReasonContributionMissingId => 'contribution is missing id';

  @override
  String backupReasonUnknownBillingCycle(String value) {
    return 'unknown billing cycle \"$value\"';
  }

  @override
  String get backupReasonBillingDayRange =>
      'billingDay must be between 1 and 31';

  @override
  String get backupReasonBillingMonthRange =>
      'billingMonth must be between 1 and 12';

  @override
  String backupReasonUnknownLoanType(String value) {
    return 'unknown loan type \"$value\"';
  }

  @override
  String get backupReasonParticipantMissingId => 'participant is missing id';

  @override
  String get backupReasonParticipantNameText => 'participant name must be text';

  @override
  String backupReasonUnknownAssetType(String value) {
    return 'unknown asset type \"$value\"';
  }

  @override
  String backupReasonInvalidTemplateType(String value) {
    return 'invalid template type \"$value\"';
  }

  @override
  String backupWarnOrphanCategoryTx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transactions reference a category that is not in the backup.',
      one: '1 transaction references a category that is not in the backup.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOrphanCategoryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets include a category that is not in the backup.',
      one: '1 budget includes a category that is not in the backup.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnInvalidSubRef(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count subscriptions refer to an account or category that is not in the backup.',
      one: '1 subscription refers to an account or category that is not in the backup.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnNegativeTxAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions have a negative amount.',
      one: '1 transaction has a negative amount.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOddTxDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions have a date before 1990 or after 2100.',
      one: '1 transaction has a date before 1990 or after 2100.',
    );
    return '$_temp0';
  }

  @override
  String startupUnreadableRecordsSkipped(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unreadable records ($collection) were skipped.',
      one: '1 unreadable record ($collection) was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get legalEmailBodyPrompt => 'Describe your question or request here:';

  @override
  String widgetBudgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String widgetBudgetOver(String amount) {
    return '$amount over';
  }

  @override
  String get widgetExpense => 'Expense';

  @override
  String get widgetIncome => 'Income';

  @override
  String get widgetTransfer => 'Transfer';

  @override
  String get widgetTemplates => 'Templates';

  @override
  String get widgetTotalBalance => 'Total balance';

  @override
  String get widgetBudgetsTitle => 'Budgets';

  @override
  String get widgetBudgetNear => 'Near limit';

  @override
  String get widgetBudgetOverChip => 'Over';

  @override
  String get widgetNoBudgets => 'No budgets yet. Tap to create one.';

  @override
  String get widgetOpenToLoad => 'Open Coinpath to load your data';

  @override
  String get widgetNewMonth => 'New month · open Coinpath to refresh';

  @override
  String get widgetNewPeriod => 'New period · tap to refresh';

  @override
  String widgetBudgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String widgetMoreBudgets(int count) {
    return '+$count more';
  }

  @override
  String widgetIncomeMonth(String month) {
    return 'Income · $month';
  }

  @override
  String widgetSpentMonth(String month) {
    return 'Spent · $month';
  }

  @override
  String widgetNetMonth(String month) {
    return 'Net · $month';
  }

  @override
  String widgetNextBillLine(String name, String when, String amount) {
    return 'Next bill · $name · $when · $amount';
  }

  @override
  String get widgetRelativeToday => 'today';

  @override
  String get widgetRelativeTomorrow => 'tomorrow';

  @override
  String widgetRelativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String templateCopySuffix(String name) {
    return '$name copy';
  }

  @override
  String templateCopySuffixNumbered(String name, int number) {
    return '$name copy $number';
  }

  @override
  String get billsSelfWord => 'me';

  @override
  String get aboutOpenSourceLicenses => 'Open-source licences';

  @override
  String get commonLoading => 'Loading';

  @override
  String get licensesTitle => 'Open-source licences';

  @override
  String get licensesLoadError => 'Could not load open-source licences.';

  @override
  String get licensesOtherGroup => 'Other';

  @override
  String get consentAgeConfirm =>
      'I confirm that I am at least 13 years old (or the minimum age required in my country).';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get privacySummary =>
      'Coinpath is a personal finance tracker that works entirely on your device. It is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). We do not run servers for it, we do not collect your data, and there are no accounts, ads or analytics.';

  @override
  String get privacyS1Heading => 'Who we are';

  @override
  String privacyS1P1(String email) {
    return 'Coinpath is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). You can reach us at $email.';
  }

  @override
  String get privacyS2Heading => 'What Coinpath stores';

  @override
  String get privacyS2P1 =>
      'Everything you enter stays in a database inside the app’s private storage on your device. This includes:';

  @override
  String get privacyS2B1 =>
      'Accounts, balances, transactions, categories, tags, people and places you attach to transactions, and notes.';

  @override
  String get privacyS2B2 =>
      'Budgets, savings goals, subscriptions and bills, loans and debts, bill splits, assets and quick-add templates.';

  @override
  String get privacyS2B3 =>
      'Your preferences: currency, theme and Privacy Mode.';

  @override
  String get privacyS2B4 =>
      'Payments captured from notifications, if you turn that on: amount, currency, merchant, app name and time, plus the names of apps that send payment notifications.';

  @override
  String get privacyS2B5 =>
      'A record that you accepted these documents: the version, the date and time, that you confirmed you meet the minimum age requirement (only that yes, never your age or birthdate), and that onboarding was completed.';

  @override
  String get privacyS3Heading => 'Reading notifications (optional, Android)';

  @override
  String get privacyS3P1 =>
      'Expense capture is off until you turn it on, agree to the on-screen explanation and allow notification access in your phone’s settings. Coinpath then reads new notifications on your device, including while the app is closed, to find payments. It ignores messaging, SMS and email apps.';

  @override
  String get privacyS3P2 =>
      'For apps you switch on, it keeps the fields listed above so you can review them; for a newly detected payment app, it holds only the first payment for you to review and decide whether to switch that app on. Notification text is never saved, and nothing is sent off your device. Captured items are left out of device backups, are removed after you review them or after 30 days, and are all deleted when you turn the feature off (a coded duplicate check without readable details can remain for about a day while it is on). You can also remove access in your phone’s settings.';

  @override
  String get privacyS4Heading => 'What we do not collect';

  @override
  String get privacyS4P1 =>
      'We do not receive any of the information above. Coinpath has no account system, no servers, no advertising, no analytics and no crash reporting. As of version 1.0.0 the app does not request internet access at all, so it cannot send your data anywhere on its own.';

  @override
  String get privacyS4P2 =>
      'Coinpath does not access your location, contacts, camera, microphone, photos or advertising identifier.';

  @override
  String get privacyS5Heading => 'Permissions';

  @override
  String get privacyS5P1 =>
      'The only special access Coinpath can ask for is notification access, for the optional expense capture described above. When you choose to back up, restore, export or share a report, your phone’s own file picker, save screen, share sheet or print dialog opens. Coinpath only reads the file you pick or writes to the place you choose, and only when you ask it to.';

  @override
  String get privacyS6Heading => 'Backups, exports and sharing';

  @override
  String get privacyS6P1 =>
      'Backup (JSON), spreadsheet (CSV) and PDF report files contain your financial information in readable form and are not encrypted by Coinpath. When you save one or share it with another app or service, it leaves Coinpath’s control and that app’s or service’s own privacy policy applies. Please keep these files somewhere safe.';

  @override
  String get privacyS6P2 =>
      'Your phone’s operating system may also back up app data (for example through Google or Apple device backup) depending on your device settings. That is managed by you and your device provider, not by us.';

  @override
  String get privacyS7Heading => 'Keeping and deleting your data';

  @override
  String get privacyS7P1 =>
      'Your data stays on your device until you remove it. Because we never receive it, we have no copy to access, return or delete on our side.';

  @override
  String get privacyS7B1 =>
      'Settings > Reset All Data clears your records. For safety it keeps one copy on your device so you can undo the reset.';

  @override
  String get privacyS7B2 =>
      'To remove everything, including that copy, uninstall Coinpath or clear its storage in your device settings.';

  @override
  String get privacyS7B3 =>
      'Individual records can be edited or deleted inside the app at any time.';

  @override
  String get privacyS8Heading => 'Your choices';

  @override
  String privacyS8P1(String email) {
    return 'You can view and correct your records in the app, export them (Back Up My Data, Export to Spreadsheet, financial report), and delete them as described above. If you have a question or a request about your data, email $email.';
  }

  @override
  String get privacyS9Heading => 'Security';

  @override
  String get privacyS9P1 =>
      'Your data is kept in the app’s private storage, protected by your device’s operating system. Coinpath does not add its own encryption or lock, so please use a screen lock on your device and protect any backup files you create.';

  @override
  String get privacyS10Heading => 'Children';

  @override
  String get privacyS10P1 =>
      'Coinpath is intended for users who are at least 13 years old (or the minimum age required in your country), and we do not knowingly collect information from anyone. The app asks you to confirm this during setup. That confirmation is self-declared and not verified, and the app keeps only that yes, never your age or birthdate.';

  @override
  String get privacyS11Heading => 'Changes to this policy';

  @override
  String get privacyS11P1 =>
      'If Coinpath changes in a way that affects your privacy (for example, adding cloud sync or analytics), we will update this policy first and ask for your agreement again when you next open the app. The version number and “Last updated” date above show which text applies.';

  @override
  String get privacyS12Heading => 'Contact';

  @override
  String privacyS12P1(String email) {
    return 'Questions, privacy requests or concerns: $email.';
  }

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get termsSummary =>
      'These terms are the agreement between you and the developer of Coinpath (“we”, “us”, “our”) for using the app. In short: Coinpath is a record-keeping tool, your data is yours and stays on your device, and you are responsible for backing it up.';

  @override
  String get termsS1Heading => 'Agreement';

  @override
  String get termsS1P1 =>
      'By ticking the agreement box in the app and using Coinpath, you agree to these Terms of Service and to the Privacy Policy. If you do not agree, please do not use the app.';

  @override
  String get termsS2Heading => 'What Coinpath is';

  @override
  String get termsS2P1 =>
      'Coinpath is a personal finance tracker for recording accounts, income, expenses, budgets, goals, subscriptions, loans, assets and shared bills. It is not a bank, it does not connect to your bank, and it does not move or hold money.';

  @override
  String get termsS3Heading => 'Not financial advice';

  @override
  String get termsS3P1 =>
      'Totals, balances, budgets, analytics, net worth and reports are calculated from what you enter and are provided for information only. They are not financial, tax, investment or legal advice. Please check important figures against your official statements before relying on them.';

  @override
  String get termsS4Heading => 'Your data';

  @override
  String get termsS4P1 =>
      'You own the information you enter. We do not receive it, access it or claim any rights over it. You are responsible for the accuracy of what you record.';

  @override
  String get termsS5Heading => 'Backups and data loss';

  @override
  String get termsS5P1 =>
      'Your data lives only on your device. It can be lost if you uninstall the app, reset the data, lose or replace your device, or if the device storage fails. Use Back Up My Data regularly and keep the file somewhere safe.';

  @override
  String get termsS5P2 =>
      'Restoring a backup replaces the data currently in the app. Coinpath keeps one on-device copy so a recent restore or reset can be undone, but that is a convenience, not a guaranteed backup.';

  @override
  String get termsS6Heading => 'Acceptable use';

  @override
  String get termsS6P1 =>
      'Use Coinpath lawfully and for its intended purpose. Do not try to tamper with the app, disrupt it, or copy, modify or reverse engineer it except where the law allows you to despite this restriction. Do not misrepresent exported reports as official financial statements.';

  @override
  String get termsS7Heading => 'Licence and ownership';

  @override
  String get termsS7P1 =>
      'We give you a personal, non-exclusive, non-transferable, revocable licence to install and use Coinpath on your own devices. The app, its name and its icon belong to us. Open-source components used in the app remain under their own licences, listed in the app under Settings > About & Legal > Open-source licences.';

  @override
  String get termsS8Heading => 'Free app';

  @override
  String get termsS8P1 =>
      'Coinpath is currently free, with no purchases, subscriptions or ads. If that changes, we will update these terms first.';

  @override
  String get termsS9Heading => 'Availability and changes';

  @override
  String get termsS9P1 =>
      'We may update, change or stop providing the app. We will try to avoid changes that put your stored data at risk, but you should keep your own backups.';

  @override
  String get termsS10Heading => 'No warranty';

  @override
  String get termsS10P1 =>
      'Coinpath is provided “as is” and “as available”, without warranties of any kind, to the fullest extent the law allows. We do not promise that it will be error-free, uninterrupted or that calculations will be accurate for every situation.';

  @override
  String get termsS11Heading => 'Limit of liability';

  @override
  String get termsS11P1 =>
      'To the fullest extent the law allows, we are not liable for any indirect or consequential loss, lost data, lost profits, or decisions you make based on the app. Nothing in these terms limits any right or liability that cannot be limited by law, including consumer rights that apply where you live.';

  @override
  String get termsS12Heading => 'Age';

  @override
  String get termsS12P1 =>
      'You must be at least 13 years old (or the minimum age required in your country) to use Coinpath. The app asks you to confirm this when you first accept these terms. That confirmation is self-declared and is not verified, and the app keeps only your yes, not your age or birthdate. If you are under the age of majority where you live, please use it with a parent or guardian’s permission.';

  @override
  String get termsS13Heading => 'Ending these terms';

  @override
  String get termsS13P1 =>
      'You can stop at any time by uninstalling the app. We may end your licence if you seriously breach these terms. Sections that by their nature should continue (such as the disclaimers and limit of liability) continue afterwards.';

  @override
  String get termsS14Heading => 'Governing law';

  @override
  String get termsS14P2 =>
      'Translations of these terms and of the Privacy Policy are provided for convenience. If a translation differs from the English version, the English version applies, unless the law where you live says otherwise.';

  @override
  String get termsS14P1 =>
      'These terms are governed by the laws of Malaysia, except where the mandatory consumer protection laws of your own country override this and give you additional rights.';

  @override
  String get termsS15Heading => 'Changes to these terms';

  @override
  String get termsS15P1 =>
      'If we change these terms in a meaningful way, we will update the version number and “Last updated” date and ask you to agree again when you next open the app.';

  @override
  String get termsS16Heading => 'Contact';

  @override
  String termsS16P1(String email) {
    return 'Questions about these terms: $email.';
  }

  @override
  String get budgetStatusOverLimit => 'Over limit';

  @override
  String get budgetStatusNearLimit => 'Near limit';

  @override
  String get txFormHasAttachmentSubtitle =>
      'Reminder mark only. No file is attached.';

  @override
  String txFormTitleOptionalHint(String fallback) {
    return 'Optional (defaults to $fallback)';
  }

  @override
  String txDefaultTransferTo(String account) {
    return 'Transfer to $account';
  }

  @override
  String get txFormTransferNeedTwoAccounts =>
      'Add a second account to record transfers between accounts.';

  @override
  String get txTileHasReceipt => 'receipt kept';

  @override
  String txTilePersonA11y(String person) {
    return 'with $person';
  }

  @override
  String txTilePlaceA11y(String place) {
    return 'at $place';
  }

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String txFormAllCategories(int count) {
    return 'All categories ($count)';
  }
}
