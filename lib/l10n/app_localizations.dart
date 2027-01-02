// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms'),
    Locale('ta'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Coinpath'**
  String get appTitle;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Edit button label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Duplicate button label
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get actionDuplicate;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Save changes button label
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get actionSaveChanges;

  /// OK confirmation button label
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// Close button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Undo snackbar action label
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// Fix error action label
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get actionFix;

  /// Manage button label
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get actionManage;

  /// Export button label
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get actionExport;

  /// Busy action label
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get actionWorking;

  /// Saving progress accessibility label
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get actionSaving;

  /// Reset button label
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// Clear all filters button label
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get actionClearAll;

  /// Copy button label
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// Add button label
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// Discard unsaved changes button label
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// Accessibility label when privacy mode masks an amount
  ///
  /// In en, this message translates to:
  /// **'Amount hidden'**
  String get amountHidden;

  /// Generic amount field label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// Tooltip to toggle negative amount to positive
  ///
  /// In en, this message translates to:
  /// **'Make positive'**
  String get makePositive;

  /// Tooltip to toggle positive amount to negative
  ///
  /// In en, this message translates to:
  /// **'Make negative'**
  String get makeNegative;

  /// Tooltip to clear an optional field
  ///
  /// In en, this message translates to:
  /// **'Clear {label}'**
  String clearField(String label);

  /// Accessibility label for color swatch button
  ///
  /// In en, this message translates to:
  /// **'Color {index} of {total}'**
  String colorSwatchLabel(int index, int total);

  /// Accessibility label for icon option button
  ///
  /// In en, this message translates to:
  /// **'Icon {index} of {total}'**
  String iconOptionLabel(int index, int total);

  /// Startup error heading
  ///
  /// In en, this message translates to:
  /// **'Could not open your local database'**
  String get bootstrapErrorTitle;

  /// Startup error body
  ///
  /// In en, this message translates to:
  /// **'Coinpath could not load your data from this device. Check available storage space and try again.'**
  String get bootstrapErrorBody;

  /// Startup retry error body
  ///
  /// In en, this message translates to:
  /// **'Still unable to open local storage. Check available storage space and try again.'**
  String get bootstrapErrorBodyRetry;

  /// Retry button on startup error screen
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get bootstrapRetry;

  /// Retrying state label
  ///
  /// In en, this message translates to:
  /// **'Retrying…'**
  String get bootstrapRetrying;

  /// Home tab label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Activity/transactions tab label
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// Budgets tab label
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// Analytics tab label
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// More features tab label
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// New transaction FAB tooltip
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get newTransactionTooltip;

  /// Notice when home widget action fails
  ///
  /// In en, this message translates to:
  /// **'Could not complete that widget action.'**
  String get widgetActionFailed;

  /// Notice when saving a ledger change fails
  ///
  /// In en, this message translates to:
  /// **'Could not save your last change. Showing what is stored on this device.'**
  String get saveFailedNotice;

  /// Language settings page title
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSettingsTitle;

  /// Subtitle on settings language row when System Default is active
  ///
  /// In en, this message translates to:
  /// **'System default ({language})'**
  String settingsLanguageRowSubtitleSystem(String language);

  /// Section header for automatic system default language
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get languageSectionAutomatic;

  /// Section header for manual language list
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languageSectionLanguages;

  /// Label for System Default language option
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// Subtitle explaining which language System Default resolves to
  ///
  /// In en, this message translates to:
  /// **'Currently follows device: {language}'**
  String languageSystemDefaultSubtitle(String language);

  /// Heading of the live preview card on LanguageSettingsPage
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get languagePreviewTitle;

  /// Label for sample localized date in language preview card
  ///
  /// In en, this message translates to:
  /// **'Sample date'**
  String get languagePreviewDateLabel;

  /// Label for sample formatted amount in language preview card
  ///
  /// In en, this message translates to:
  /// **'Sample amount'**
  String get languagePreviewAmountLabel;

  /// Reassures users that changing display language never changes their selected currency
  ///
  /// In en, this message translates to:
  /// **'Display language does not alter your chosen currency ({code} · {symbol}).'**
  String languageCurrencyIndependenceNote(String code, String symbol);

  /// Accessibility suffix for selected language option
  ///
  /// In en, this message translates to:
  /// **'{language}, selected'**
  String languageSelectedA11y(String language);

  /// Localized name of English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// Localized name of Malay
  ///
  /// In en, this message translates to:
  /// **'Malay'**
  String get languageNameMs;

  /// Localized name of Tamil
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get languageNameTa;

  /// Localized name of Simplified Chinese
  ///
  /// In en, this message translates to:
  /// **'Chinese (Simplified)'**
  String get languageNameZhHans;

  /// Localized name of Traditional Chinese
  ///
  /// In en, this message translates to:
  /// **'Chinese (Traditional)'**
  String get languageNameZhHant;

  /// Expense transaction type
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txTypeExpense;

  /// Income transaction type
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txTypeIncome;

  /// Transfer transaction type
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txTypeTransfer;

  /// Bank account type
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get accountTypeBank;

  /// Cash account type
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// Credit card account type
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get accountTypeCreditCard;

  /// Digital wallet account type
  ///
  /// In en, this message translates to:
  /// **'Digital Wallet'**
  String get accountTypeWallet;

  /// Savings account type
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountTypeSavings;

  /// Investment account type
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get accountTypeInvestment;

  /// Default starter Cash account name
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountDefaultCash;

  /// Daily budget period
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get budgetPeriodDaily;

  /// Weekly budget period
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budgetPeriodWeekly;

  /// Monthly budget period
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budgetPeriodMonthly;

  /// Yearly budget period
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get budgetPeriodYearly;

  /// Monthly billing cycle
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billingCycleMonthly;

  /// Yearly billing cycle
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get billingCycleYearly;

  /// Lent loan type display name
  ///
  /// In en, this message translates to:
  /// **'Lent (They owe me)'**
  String get loanTypeLent;

  /// Borrowed loan type display name
  ///
  /// In en, this message translates to:
  /// **'Borrowed (I owe them)'**
  String get loanTypeBorrowed;

  /// Stocks asset type
  ///
  /// In en, this message translates to:
  /// **'Stocks & ETFs'**
  String get assetTypeStocks;

  /// Cryptocurrency asset type
  ///
  /// In en, this message translates to:
  /// **'Cryptocurrency'**
  String get assetTypeCrypto;

  /// Real estate asset type
  ///
  /// In en, this message translates to:
  /// **'Real Estate'**
  String get assetTypeRealEstate;

  /// Fixed deposit / bonds asset type
  ///
  /// In en, this message translates to:
  /// **'Fixed Deposit / Bonds'**
  String get assetTypeCashEquivalent;

  /// Vehicles asset type
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get assetTypeVehicle;

  /// Gold and commodities asset type
  ///
  /// In en, this message translates to:
  /// **'Gold & Commodities'**
  String get assetTypeGold;

  /// Other asset type
  ///
  /// In en, this message translates to:
  /// **'Other Asset'**
  String get assetTypeOther;

  /// Default category Food & Dining
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get catFood;

  /// Default category Groceries
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// Default category Transport & Fuel
  ///
  /// In en, this message translates to:
  /// **'Transport & Fuel'**
  String get catTransport;

  /// Default category Shopping
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// Default category Entertainment
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catEntertainment;

  /// Default category Bills & Utilities
  ///
  /// In en, this message translates to:
  /// **'Bills & Utilities'**
  String get catUtilities;

  /// Default category Health & Medical
  ///
  /// In en, this message translates to:
  /// **'Health & Medical'**
  String get catHealth;

  /// Default catch-all expense category
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// Default income category Salary
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// Default income category Freelance
  ///
  /// In en, this message translates to:
  /// **'Freelance & Side Hustle'**
  String get catFreelance;

  /// Default income category Dividends & Interest
  ///
  /// In en, this message translates to:
  /// **'Dividends & Interest'**
  String get catInvestment;

  /// Default catch-all income category
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get catOtherIncome;

  /// USD currency name
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUsd;

  /// EUR currency name
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// GBP currency name
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currencyGbp;

  /// INR currency name
  ///
  /// In en, this message translates to:
  /// **'Indian Rupee'**
  String get currencyInr;

  /// JPY currency name
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currencyJpy;

  /// CAD currency name
  ///
  /// In en, this message translates to:
  /// **'Canadian Dollar'**
  String get currencyCad;

  /// AUD currency name
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currencyAud;

  /// SGD currency name
  ///
  /// In en, this message translates to:
  /// **'Singapore Dollar'**
  String get currencySgd;

  /// MYR currency name
  ///
  /// In en, this message translates to:
  /// **'Malaysian Ringgit'**
  String get currencyMyr;

  /// IDR currency name
  ///
  /// In en, this message translates to:
  /// **'Indonesian Rupiah'**
  String get currencyIdr;

  /// BRL currency name
  ///
  /// In en, this message translates to:
  /// **'Brazilian Real'**
  String get currencyBrl;

  /// Plural name for accounts collection
  ///
  /// In en, this message translates to:
  /// **'accounts'**
  String get collectionAccounts;

  /// Plural name for categories collection
  ///
  /// In en, this message translates to:
  /// **'categories'**
  String get collectionCategories;

  /// Plural name for transactions collection
  ///
  /// In en, this message translates to:
  /// **'transactions'**
  String get collectionTransactions;

  /// Plural name for budgets collection
  ///
  /// In en, this message translates to:
  /// **'budgets'**
  String get collectionBudgets;

  /// Plural name for goals collection
  ///
  /// In en, this message translates to:
  /// **'goals'**
  String get collectionGoals;

  /// Plural name for subscriptions collection
  ///
  /// In en, this message translates to:
  /// **'subscriptions'**
  String get collectionSubscriptions;

  /// Plural name for loans collection
  ///
  /// In en, this message translates to:
  /// **'loans'**
  String get collectionLoans;

  /// Plural name for bill splits collection
  ///
  /// In en, this message translates to:
  /// **'bill splits'**
  String get collectionBillSplits;

  /// Plural name for assets collection
  ///
  /// In en, this message translates to:
  /// **'assets'**
  String get collectionAssets;

  /// Plural name for templates collection
  ///
  /// In en, this message translates to:
  /// **'templates'**
  String get collectionTemplates;

  /// Account count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String countAccounts(int count);

  /// Category count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String countCategories(int count);

  /// Transaction count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 transactions} =1{1 transaction} other{{count} transactions}}'**
  String countTransactions(int count);

  /// Budget count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{count} budgets}}'**
  String countBudgets(int count);

  /// Goal count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{count} goals}}'**
  String countGoals(int count);

  /// Subscription count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String countSubscriptions(int count);

  /// Loan count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan} other{{count} loans}}'**
  String countLoans(int count);

  /// Bill split count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill split} other{{count} bill splits}}'**
  String countBillSplits(int count);

  /// Asset count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 asset} other{{count} assets}}'**
  String countAssets(int count);

  /// Template count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 template} other{{count} templates}}'**
  String countTemplates(int count);

  /// Tooltip to disable privacy mode
  ///
  /// In en, this message translates to:
  /// **'Disable privacy mode'**
  String get homeDisablePrivacy;

  /// Tooltip to enable privacy mode
  ///
  /// In en, this message translates to:
  /// **'Enable privacy mode'**
  String get homeEnablePrivacy;

  /// Section title for budgets on home screen
  ///
  /// In en, this message translates to:
  /// **'Budget health'**
  String get homeBudgetHealth;

  /// View all button
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// Recent transactions heading on home screen
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get homeRecentTransactions;

  /// See all button
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeSeeAll;

  /// Empty state for recent transactions on home
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Record your first expense or income to get started.'**
  String get homeNoTransactions;

  /// Quick action label for template
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get homeQuickTemplate;

  /// Snackbar after logging template
  ///
  /// In en, this message translates to:
  /// **'Logged \"{name}\"'**
  String homeLoggedTemplate(String name);

  /// Error when template fails to log
  ///
  /// In en, this message translates to:
  /// **'Could not log this template.'**
  String get homeTemplateLogError;

  /// Rollover chip text
  ///
  /// In en, this message translates to:
  /// **'Rollover: {amount}'**
  String homeRolloverLabel(String amount);

  /// Accessibility label when rollover is masked
  ///
  /// In en, this message translates to:
  /// **'Rollover: amount hidden'**
  String get homeRolloverHiddenA11y;

  /// Progress bar semantics label
  ///
  /// In en, this message translates to:
  /// **'{name} budget used'**
  String homeBudgetUsedA11y(String name);

  /// Spent amount label
  ///
  /// In en, this message translates to:
  /// **'Spent: {amount}'**
  String homeSpentLabel(String amount);

  /// Spent hidden accessibility label
  ///
  /// In en, this message translates to:
  /// **'Spent: amount hidden'**
  String get homeSpentHiddenA11y;

  /// Limit amount label
  ///
  /// In en, this message translates to:
  /// **'Limit: {amount}'**
  String homeLimitLabel(String amount);

  /// Limit hidden accessibility label
  ///
  /// In en, this message translates to:
  /// **'Limit: amount hidden'**
  String get homeLimitHiddenA11y;

  /// Net worth strip title
  ///
  /// In en, this message translates to:
  /// **'Estimated net worth'**
  String get homeEstimatedNetWorth;

  /// Net worth strip subtitle
  ///
  /// In en, this message translates to:
  /// **'Assets + balance - debts'**
  String get homeNetWorthFormula;

  /// Hero balance card title
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get carouselTotalBalance;

  /// Accessibility name of total balance card
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get carouselAllAccounts;

  /// Screen reader label for carousel indicator
  ///
  /// In en, this message translates to:
  /// **'{title}, card {index} of {count}'**
  String carouselCardOf(String title, int index, int count);

  /// Tooltip and semantics action for next balance card
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get carouselNextCard;

  /// Tooltip and semantics action for previous balance card
  ///
  /// In en, this message translates to:
  /// **'Previous card'**
  String get carouselPrevCard;

  /// Accessibility label for carousel dot
  ///
  /// In en, this message translates to:
  /// **'Show {title}'**
  String carouselShowTitle(String title);

  /// Suffix showing excluded account count
  ///
  /// In en, this message translates to:
  /// **' ({count} excluded)'**
  String carouselExcludedSuffix(int count);

  /// Account card inflow label
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get carouselMoneyIn;

  /// Account card outflow label
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get carouselMoneyOut;

  /// Badge for excluded account
  ///
  /// In en, this message translates to:
  /// **'Not in total'**
  String get carouselNotInTotal;

  /// Tooltip for excluded account badge
  ///
  /// In en, this message translates to:
  /// **'This account is not counted in your total balance'**
  String get carouselNotInTotalTooltip;

  /// Semantics hint for account card
  ///
  /// In en, this message translates to:
  /// **'Opens the activity for {name}'**
  String carouselOpenAccountHint(String name);

  /// Activity screen title
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get txTitle;

  /// Add transaction button tooltip
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get txAddTooltip;

  /// Export filtered CSV tooltip
  ///
  /// In en, this message translates to:
  /// **'Export filtered transactions to a spreadsheet'**
  String get txExportTooltip;

  /// Notice when exporting empty transaction list
  ///
  /// In en, this message translates to:
  /// **'No transactions to export'**
  String get txExportEmpty;

  /// Export sheet title for filtered transactions
  ///
  /// In en, this message translates to:
  /// **'Export transactions'**
  String get txExportTitle;

  /// Accessibility label for transaction search field
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get txSearchLabel;

  /// Placeholder for transaction search field
  ///
  /// In en, this message translates to:
  /// **'Search title, tag, person, place, category...'**
  String get txSearchHint;

  /// Tooltip to clear search text
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get txClearSearch;

  /// Tooltip to remove an active filter chip
  ///
  /// In en, this message translates to:
  /// **'Remove filter: {label}'**
  String txRemoveFilterTooltip(String label);

  /// Filtered transaction result count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String txResultCount(int count);

  /// Summary bar income prefix
  ///
  /// In en, this message translates to:
  /// **'In: '**
  String get txInPrefix;

  /// Summary bar expense prefix
  ///
  /// In en, this message translates to:
  /// **'Out: '**
  String get txOutPrefix;

  /// Empty filter results title
  ///
  /// In en, this message translates to:
  /// **'No matching transactions'**
  String get txNoMatchingTitle;

  /// Empty filter results subtitle
  ///
  /// In en, this message translates to:
  /// **'Nothing fits the current search and filters.'**
  String get txNoMatchingSubtitle;

  /// Button to clear search and filters
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get txClearSearchAndFilters;

  /// Empty transactions list title
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get txEmptyTitle;

  /// Empty transactions list subtitle
  ///
  /// In en, this message translates to:
  /// **'Your income, expenses, and transfers will appear here.'**
  String get txEmptySubtitle;

  /// Filters FAB tooltip
  ///
  /// In en, this message translates to:
  /// **'Open filters'**
  String get txOpenFilters;

  /// Filters FAB tooltip with badge count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filters, 1 applied. Open filters} other{Filters, {count} applied. Open filters}}'**
  String txOpenFiltersApplied(int count);

  /// Fallback account label
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txTileAccountFallback;

  /// Fallback category label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txTileCategoryFallback;

  /// Spoken word replacing transfer arrow
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get txTileTo;

  /// Spoken label for recurring transaction
  ///
  /// In en, this message translates to:
  /// **'recurring'**
  String get txTileRecurring;

  /// Semantics hint for transaction row
  ///
  /// In en, this message translates to:
  /// **'Opens the transaction for editing'**
  String get txTileOpenHint;

  /// Sort option newest first
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// Sort option oldest first
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// Sort option highest amount
  ///
  /// In en, this message translates to:
  /// **'Highest amount'**
  String get sortHighest;

  /// Sort option lowest amount
  ///
  /// In en, this message translates to:
  /// **'Lowest amount'**
  String get sortLowest;

  /// Date filter preset all time
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get datePresetAllTime;

  /// Date filter preset today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get datePresetToday;

  /// Date filter preset this week
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get datePresetThisWeek;

  /// Date filter preset this month
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get datePresetThisMonth;

  /// Date filter preset last month
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get datePresetLastMonth;

  /// Date filter preset last 3 months
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get datePresetLast3Months;

  /// Date filter preset this year
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get datePresetThisYear;

  /// Date filter preset custom range
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get datePresetCustom;

  /// Active filter chip for recurring transactions
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get filterRecurringChip;

  /// Active filter chip for transactions with attachment
  ///
  /// In en, this message translates to:
  /// **'With attachment'**
  String get filterAttachmentChip;

  /// Filter sheet title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterTitle;

  /// Close filter sheet tooltip
  ///
  /// In en, this message translates to:
  /// **'Close without applying'**
  String get filterCloseTooltip;

  /// Sort by section title
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get filterSortBy;

  /// Type section title
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// Type filter hint
  ///
  /// In en, this message translates to:
  /// **'Pick none to see every type.'**
  String get filterTypeHint;

  /// Date section title
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDate;

  /// Date range picker help text
  ///
  /// In en, this message translates to:
  /// **'Select dates'**
  String get filterSelectDates;

  /// Button to change custom date range
  ///
  /// In en, this message translates to:
  /// **'Change dates'**
  String get filterChangeDates;

  /// Amount section title
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get filterAmount;

  /// Amount filter hint
  ///
  /// In en, this message translates to:
  /// **'Leave a box empty for no limit.'**
  String get filterAmountHint;

  /// Minimum amount label
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get filterMinimum;

  /// Maximum amount label
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get filterMaximum;

  /// Validation error when min > max
  ///
  /// In en, this message translates to:
  /// **'Minimum is higher than maximum'**
  String get filterMinGtMaxError;

  /// Accounts filter section title
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get filterAccounts;

  /// Categories filter section title
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get filterCategories;

  /// Labels/tags filter section title
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get filterLabels;

  /// People filter section title
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get filterPeople;

  /// Places filter section title
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get filterPlaces;

  /// More filters section title
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get filterMore;

  /// Recurring filter switch title
  ///
  /// In en, this message translates to:
  /// **'Recurring only'**
  String get filterRecurringOnly;

  /// Recurring filter switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Transactions marked as repeating'**
  String get filterRecurringOnlySubtitle;

  /// Attachment filter switch title
  ///
  /// In en, this message translates to:
  /// **'With attachment only'**
  String get filterAttachmentOnly;

  /// Live zero results message in filter sheet
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters yet.'**
  String get filterNoMatches;

  /// Apply filters button with live count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 result} other{Show {count} results}}'**
  String filterShowResults(int count);

  /// New transaction screen title
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get txFormNewTitle;

  /// Edit transaction screen title
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txFormEditTitle;

  /// Delete transaction tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get txFormDeleteTooltip;

  /// Delete transaction confirmation title
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get txFormDeleteTitle;

  /// Delete transaction confirmation message
  ///
  /// In en, this message translates to:
  /// **'This will remove the transaction and update your account balances. You can undo briefly from the notice below.'**
  String get txFormDeleteMessage;

  /// Notice after deleting a transaction
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get txFormDeleted;

  /// Discard unsaved transaction dialog title
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get txFormDiscardTitle;

  /// Discard unsaved transaction dialog message
  ///
  /// In en, this message translates to:
  /// **'Your unsaved transaction details will be lost.'**
  String get txFormDiscardMessage;

  /// Transaction title/payee label
  ///
  /// In en, this message translates to:
  /// **'Title / payee'**
  String get txFormTitlePayee;

  /// Transaction title accessibility label
  ///
  /// In en, this message translates to:
  /// **'Title or payee'**
  String get txFormTitlePayeeA11y;

  /// Transaction title hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Starbucks, Salary, Supermarket'**
  String get txFormTitleHint;

  /// Category field label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txFormCategory;

  /// Account field label
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txFormAccount;

  /// Transfer source account label
  ///
  /// In en, this message translates to:
  /// **'Source account'**
  String get txFormSourceAccount;

  /// Transfer destination account label
  ///
  /// In en, this message translates to:
  /// **'Destination account'**
  String get txFormDestAccount;

  /// Transaction date accessibility label
  ///
  /// In en, this message translates to:
  /// **'Transaction date, {date}'**
  String txFormDateA11y(String date);

  /// Transaction time accessibility label
  ///
  /// In en, this message translates to:
  /// **'Transaction time, {time}'**
  String txFormTimeA11y(String time);

  /// Optional metadata accordion title
  ///
  /// In en, this message translates to:
  /// **'Additional details (person, place, tags, notes)'**
  String get txFormAdditionalDetails;

  /// Notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get txFormNotes;

  /// Notes field hint
  ///
  /// In en, this message translates to:
  /// **'Add description or notes...'**
  String get txFormNotesHint;

  /// Person field label
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get txFormPerson;

  /// Person field hint
  ///
  /// In en, this message translates to:
  /// **'Person (e.g. Alex)'**
  String get txFormPersonHint;

  /// Place field label
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get txFormPlace;

  /// Place field hint
  ///
  /// In en, this message translates to:
  /// **'Place (e.g. Airport)'**
  String get txFormPlaceHint;

  /// New tag accessibility label
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get txFormNewTag;

  /// Add tag hint
  ///
  /// In en, this message translates to:
  /// **'Add tag (e.g. work, vacation)'**
  String get txFormAddTagHint;

  /// Add tag tooltip
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get txFormAddTagTooltip;

  /// Attachment switch label
  ///
  /// In en, this message translates to:
  /// **'I kept the receipt'**
  String get txFormHasAttachment;

  /// Rapid multi-entry checkbox title
  ///
  /// In en, this message translates to:
  /// **'Rapid multi-entry mode'**
  String get txFormRapidTitle;

  /// Rapid multi-entry checkbox subtitle
  ///
  /// In en, this message translates to:
  /// **'Keep date, account and category for fast batch logging'**
  String get txFormRapidSubtitle;

  /// Save as template button
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get txFormSaveAsTemplate;

  /// Notice when template saved from tx form
  ///
  /// In en, this message translates to:
  /// **'Template saved'**
  String get txFormTemplateSaved;

  /// Save button in rapid multi-entry mode
  ///
  /// In en, this message translates to:
  /// **'Log & add another'**
  String get txFormSaveAndAdd;

  /// Save new transaction button
  ///
  /// In en, this message translates to:
  /// **'Save transaction'**
  String get txFormSaveTransaction;

  /// Notice after rapid multi-entry save
  ///
  /// In en, this message translates to:
  /// **'Transaction saved. Ready for next.'**
  String get txFormSavedNext;

  /// Accessibility label for transaction type tab
  ///
  /// In en, this message translates to:
  /// **'{type} transaction type'**
  String txFormTypeA11y(String type);

  /// Validation error for empty title
  ///
  /// In en, this message translates to:
  /// **'Please enter a title / payee'**
  String get txErrEnterTitle;

  /// Validation error for invalid expression
  ///
  /// In en, this message translates to:
  /// **'The calculation is not valid (check for a division by zero)'**
  String get txErrInvalidCalc;

  /// Validation error for zero amount
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount greater than 0'**
  String get txErrEnterAmount;

  /// Validation error for missing account
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get txErrSelectAccount;

  /// Validation error for missing transfer destination
  ///
  /// In en, this message translates to:
  /// **'Please select a destination account'**
  String get txErrSelectDestAccount;

  /// Validation error when source and dest accounts match
  ///
  /// In en, this message translates to:
  /// **'Transfer origin and destination must be different'**
  String get txErrSameAccount;

  /// Amount field label during calculation
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get calcNextNumber;

  /// Undo calculation step tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove the last step'**
  String get calcRemoveLast;

  /// Clear amount tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear amount'**
  String get calcClearAmount;

  /// Calculation result prefix
  ///
  /// In en, this message translates to:
  /// **'Result: '**
  String get calcResultPrefix;

  /// Invalid calculation text
  ///
  /// In en, this message translates to:
  /// **'Invalid calculation'**
  String get calcInvalid;

  /// Calculation live region label
  ///
  /// In en, this message translates to:
  /// **'Calculation: {expr}'**
  String calcCalculationA11y(String expr);

  /// Operator chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Then {op}'**
  String calcThenOp(String op);

  /// Equals chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Calculate the result'**
  String get calcEqualsA11y;

  /// Quick add chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Add {value}'**
  String calcAddAmountA11y(int value);

  /// Budgets screen title
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// Add budget app bar tooltip
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get budgetsAddTooltip;

  /// New budget FAB tooltip
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get budgetsNewTooltip;

  /// Empty budgets title
  ///
  /// In en, this message translates to:
  /// **'No budgets configured'**
  String get budgetsEmptyTitle;

  /// Empty budgets subtitle
  ///
  /// In en, this message translates to:
  /// **'Create a budget to stay disciplined and track spending with rollover.'**
  String get budgetsEmptySubtitle;

  /// Create budget button
  ///
  /// In en, this message translates to:
  /// **'Create budget'**
  String get budgetsCreate;

  /// Edit budget screen title
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetsEditTitle;

  /// Delete budget tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get budgetsDeleteTooltip;

  /// Delete budget dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete budget?'**
  String get budgetsDeleteTitle;

  /// Delete budget dialog message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed. Your transactions are not affected.'**
  String budgetsDeleteMessage(String name);

  /// Notice after deleting budget
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetsDeleted;

  /// Over budget status label
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budgetsOverBudget;

  /// Spent column label
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetsSpent;

  /// Remaining column label
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get budgetsRemaining;

  /// Effective limit column label
  ///
  /// In en, this message translates to:
  /// **'Effective limit'**
  String get budgetsEffectiveLimit;

  /// Positive rollover text
  ///
  /// In en, this message translates to:
  /// **'Carried over: {amount}'**
  String budgetsCarriedOver(String amount);

  /// Hidden rollover accessibility label
  ///
  /// In en, this message translates to:
  /// **'Carried over: amount hidden'**
  String get budgetsCarriedOverHiddenA11y;

  /// Negative rollover text
  ///
  /// In en, this message translates to:
  /// **'Overspent last period: {amount}'**
  String budgetsOverspentLast(String amount);

  /// Hidden negative rollover accessibility label
  ///
  /// In en, this message translates to:
  /// **'Overspent last period: amount hidden'**
  String get budgetsOverspentLastHiddenA11y;

  /// Budget name field label
  ///
  /// In en, this message translates to:
  /// **'Budget name'**
  String get budgetsNameLabel;

  /// Budget name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Dining out, entertainment, groceries'**
  String get budgetsNameHint;

  /// Budget spending limit label
  ///
  /// In en, this message translates to:
  /// **'Spending limit'**
  String get budgetsLimitLabel;

  /// Budget period label
  ///
  /// In en, this message translates to:
  /// **'Budget cycle period'**
  String get budgetsPeriodLabel;

  /// Enable rollover switch title
  ///
  /// In en, this message translates to:
  /// **'Enable rollover'**
  String get budgetsRolloverTitle;

  /// Enable rollover switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Carries unused money forward or deducts overspent amounts'**
  String get budgetsRolloverSubtitle;

  /// Initial rollover input label
  ///
  /// In en, this message translates to:
  /// **'Initial rollover balance (+ or -)'**
  String get budgetsInitialRollover;

  /// Included categories heading
  ///
  /// In en, this message translates to:
  /// **'Included categories'**
  String get budgetsIncludedCategories;

  /// All categories hint
  ///
  /// In en, this message translates to:
  /// **'Leave unselected to include all expense categories'**
  String get budgetsAllCategoriesHint;

  /// Warning when deleted category IDs are cleared from budget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missing or invalid category filter was cleared and will be updated when you save.} other{{count} missing or invalid category filters were cleared and will be updated when you save.}}'**
  String budgetsOrphanCleared(int count);

  /// Validation error for empty budget name
  ///
  /// In en, this message translates to:
  /// **'Please enter a budget name'**
  String get budgetsErrName;

  /// Validation error for zero budget limit
  ///
  /// In en, this message translates to:
  /// **'Please enter a budget limit greater than 0'**
  String get budgetsErrLimit;

  /// Analytics screen title
  ///
  /// In en, this message translates to:
  /// **'Analytics & reports'**
  String get analyticsTitle;

  /// Export PDF icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Export PDF statement'**
  String get analyticsExportPdfTooltip;

  /// PDF spinner accessibility label
  ///
  /// In en, this message translates to:
  /// **'Creating PDF'**
  String get analyticsCreatingPdf;

  /// PDF export error notice
  ///
  /// In en, this message translates to:
  /// **'Could not create the PDF. Please try again.'**
  String get analyticsPdfFailed;

  /// Export PDF share sheet title
  ///
  /// In en, this message translates to:
  /// **'Export PDF statement'**
  String get analyticsExportPdfTitle;

  /// Analytics period chip
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get analyticsPeriodThisMonth;

  /// Analytics period chip
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get analyticsPeriodLast3Months;

  /// Analytics period chip
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get analyticsPeriodThisYear;

  /// Analytics period chip
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get analyticsPeriodAllTime;

  /// Cashflow KPI income label
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get analyticsTotalIncome;

  /// Cashflow KPI expense label
  ///
  /// In en, this message translates to:
  /// **'Total expense'**
  String get analyticsTotalExpense;

  /// Cashflow KPI net label
  ///
  /// In en, this message translates to:
  /// **'Net cash flow'**
  String get analyticsNetCashFlow;

  /// 6-month bar chart title
  ///
  /// In en, this message translates to:
  /// **'Income vs expense'**
  String get analyticsTrendTitle;

  /// Short legend label for income
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get analyticsLegendIn;

  /// Short legend label for expense
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get analyticsLegendOut;

  /// Bar chart accessibility description
  ///
  /// In en, this message translates to:
  /// **'Income versus expense, last 6 months. {summary}'**
  String analyticsTrendA11y(String summary);

  /// Privacy mode bar chart summary item
  ///
  /// In en, this message translates to:
  /// **'{month}: income hidden, expense hidden'**
  String analyticsTrendMonthHidden(String month);

  /// Bar chart summary item
  ///
  /// In en, this message translates to:
  /// **'{month}: income {income}, expense {expense}'**
  String analyticsTrendMonth(String month, String income, String expense);

  /// Category donut chart title
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get analyticsSpendingByCategory;

  /// Empty state for spending chart
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded for this period.'**
  String get analyticsNoExpenses;

  /// PDF banner title
  ///
  /// In en, this message translates to:
  /// **'Export financial statement'**
  String get analyticsPdfBannerTitle;

  /// PDF banner subtitle
  ///
  /// In en, this message translates to:
  /// **'Generate printable PDF with account balances & transactions ledger.'**
  String get analyticsPdfBannerSubtitle;

  /// More screen title
  ///
  /// In en, this message translates to:
  /// **'More features'**
  String get moreTitle;

  /// More hub item accounts
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get moreAccounts;

  /// More hub accounts subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bank, cash & card} other{{count} bank, cash & cards}}'**
  String moreAccountsSub(int count);

  /// More hub item categories
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// More hub categories subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 custom category} other{{count} custom categories}}'**
  String moreCategoriesSub(int count);

  /// More hub item savings goals
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get moreGoals;

  /// More hub goals subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 target milestone} other{{count} target milestones}}'**
  String moreGoalsSub(int count);

  /// More hub item subscriptions
  ///
  /// In en, this message translates to:
  /// **'Subscriptions & bills'**
  String get moreSubscriptions;

  /// More hub subscriptions subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recurring service} other{{count} recurring services}}'**
  String moreSubscriptionsSub(int count);

  /// More hub item templates
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get moreTemplates;

  /// More hub templates empty subtitle
  ///
  /// In en, this message translates to:
  /// **'Log repeat items in one tap'**
  String get moreTemplatesEmptySub;

  /// More hub templates subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quick-add shortcut} other{{count} quick-add shortcuts}}'**
  String moreTemplatesSub(int count);

  /// More hub templates subtitle when some need fixing
  ///
  /// In en, this message translates to:
  /// **'{total} shortcuts • {broken} need attention'**
  String moreTemplatesAttentionSub(int total, int broken);

  /// More hub item loans
  ///
  /// In en, this message translates to:
  /// **'Loans & debts'**
  String get moreLoans;

  /// More hub loans subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active balance} other{{count} active balances}}'**
  String moreLoansSub(int count);

  /// More hub item bill splitter
  ///
  /// In en, this message translates to:
  /// **'Bill splitter'**
  String get moreBillSplitter;

  /// More hub bill splitter subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group expense} other{{count} group expenses}}'**
  String moreBillSplitterSub(int count);

  /// More hub item assets
  ///
  /// In en, this message translates to:
  /// **'Assets & net worth'**
  String get moreAssets;

  /// More hub assets subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portfolio asset} other{{count} portfolio assets}}'**
  String moreAssetsSub(int count);

  /// More hub item tags
  ///
  /// In en, this message translates to:
  /// **'Labels, people & places'**
  String get moreTags;

  /// More hub tags subtitle
  ///
  /// In en, this message translates to:
  /// **'{tags, plural, =1{1 tag} other{{tags} tags}}, {people, plural, =1{1 person} other{{people} people}}'**
  String moreTagsSub(int tags, int people);

  /// More hub item widgets
  ///
  /// In en, this message translates to:
  /// **'Home screen widgets'**
  String get moreWidgets;

  /// More hub item settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Appearance section title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// System theme segment
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// Light theme segment
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Dark theme segment
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Preferences section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// Primary currency row title
  ///
  /// In en, this message translates to:
  /// **'Primary currency'**
  String get settingsPrimaryCurrency;

  /// Privacy mode switch title
  ///
  /// In en, this message translates to:
  /// **'Privacy mode'**
  String get settingsPrivacyMode;

  /// Expense capture row title
  ///
  /// In en, this message translates to:
  /// **'Expense capture'**
  String get settingsExpenseCapture;

  /// Expense capture row subtitle
  ///
  /// In en, this message translates to:
  /// **'Suggest expenses from payment notifications'**
  String get settingsExpenseCaptureSub;

  /// Backup section title
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get settingsSectionBackup;

  /// Backup action title
  ///
  /// In en, this message translates to:
  /// **'Back up my data'**
  String get settingsBackupData;

  /// Backup action subtitle
  ///
  /// In en, this message translates to:
  /// **'Full backup (JSON). Use this to restore your data.'**
  String get settingsBackupDataSub;

  /// Restore action title
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get settingsRestoreData;

  /// Restore action subtitle
  ///
  /// In en, this message translates to:
  /// **'A JSON backup replaces your data. A CSV file adds transactions.'**
  String get settingsRestoreDataSub;

  /// CSV export title
  ///
  /// In en, this message translates to:
  /// **'Export to spreadsheet'**
  String get settingsExportCsv;

  /// CSV export subtitle
  ///
  /// In en, this message translates to:
  /// **'Transactions only (CSV). Not a full backup.'**
  String get settingsExportCsvSub;

  /// Undo last restore/reset title
  ///
  /// In en, this message translates to:
  /// **'Undo last restore / reset'**
  String get settingsUndoRestore;

  /// Undo restore confirmation title
  ///
  /// In en, this message translates to:
  /// **'Undo last restore / reset?'**
  String get settingsUndoRestoreTitle;

  /// Undo restore confirmation message
  ///
  /// In en, this message translates to:
  /// **'This replaces your current data with what you had before it.'**
  String get settingsUndoRestoreMessage;

  /// Progress label for undo restore
  ///
  /// In en, this message translates to:
  /// **'Restoring previous data…'**
  String get settingsRestoringPrev;

  /// Notice when undo restore succeeds
  ///
  /// In en, this message translates to:
  /// **'Previous data restored.'**
  String get settingsPrevRestored;

  /// Notice when nothing to undo
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo.'**
  String get settingsNothingToUndo;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// About & Legal row title
  ///
  /// In en, this message translates to:
  /// **'About & legal'**
  String get settingsAboutLegal;

  /// Danger zone section title
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get settingsSectionDanger;

  /// Reset all data row title
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get settingsResetAll;

  /// Reset confirmation title
  ///
  /// In en, this message translates to:
  /// **'Reset everything?'**
  String get settingsResetTitle;

  /// Reset confirmation message
  ///
  /// In en, this message translates to:
  /// **'All accounts, transactions, budgets, goals and other ledger records will be cleared. You can undo ledger records right after, but captured notification queue and approved apps are cleared immediately.'**
  String get settingsResetMessage;

  /// Reset confirmation button
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get settingsResetConfirm;

  /// Progress label while resetting
  ///
  /// In en, this message translates to:
  /// **'Resetting data…'**
  String get settingsResetting;

  /// Notice when reset fails
  ///
  /// In en, this message translates to:
  /// **'Could not reset your data. Nothing was cleared.'**
  String get settingsResetFailed;

  /// Notice when reset succeeds
  ///
  /// In en, this message translates to:
  /// **'All data has been reset.'**
  String get settingsResetDone;

  /// Backup export progress
  ///
  /// In en, this message translates to:
  /// **'Preparing backup…'**
  String get settingsPreparingBackup;

  /// Backup export failure notice
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the backup file. Please try again.'**
  String get settingsBackupFailed;

  /// Backup share sheet title
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get settingsBackupShareTitle;

  /// CSV export progress
  ///
  /// In en, this message translates to:
  /// **'Preparing spreadsheet…'**
  String get settingsPreparingCsv;

  /// CSV export failure notice
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the spreadsheet. Please try again.'**
  String get settingsCsvFailed;

  /// CSV export share sheet title
  ///
  /// In en, this message translates to:
  /// **'Export to spreadsheet'**
  String get settingsCsvShareTitle;

  /// Suffix for truncated details list
  ///
  /// In en, this message translates to:
  /// **'…and {count} more'**
  String settingsAndMore(int count);

  /// Import file too large error
  ///
  /// In en, this message translates to:
  /// **'That file is too large to import (over 30 MB).'**
  String get settingsFileTooLarge;

  /// Invalid import extension error
  ///
  /// In en, this message translates to:
  /// **'Choose a .json backup or a .csv spreadsheet file.'**
  String get settingsInvalidFileExt;

  /// Progress while reading import file
  ///
  /// In en, this message translates to:
  /// **'Reading file…'**
  String get settingsReadingFile;

  /// Invalid UTF-8 error
  ///
  /// In en, this message translates to:
  /// **'This backup file is corrupted or not valid UTF-8 text.'**
  String get settingsCorruptUtf8;

  /// Generic import failure notice
  ///
  /// In en, this message translates to:
  /// **'Could not import this file. Please try again.'**
  String get settingsImportFailed;

  /// Progress while checking backup
  ///
  /// In en, this message translates to:
  /// **'Checking backup…'**
  String get settingsCheckingBackup;

  /// Restore error message
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String settingsRestoreFailed(String error);

  /// Restore confirmation title
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get settingsReplaceAllTitle;

  /// Restore confirmation button
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsRestoreConfirm;

  /// Progress while restoring backup
  ///
  /// In en, this message translates to:
  /// **'Restoring your data…'**
  String get settingsRestoring;

  /// Restore success notice
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get settingsRestoreSuccess;

  /// Restore warnings dialog title
  ///
  /// In en, this message translates to:
  /// **'Restored with notes'**
  String get settingsRestoredWithNotes;

  /// Progress while reading CSV
  ///
  /// In en, this message translates to:
  /// **'Reading CSV…'**
  String get settingsReadingCsv;

  /// CSV duplicate note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row is already in the app and was left out.} other{{count} rows are already in the app and were left out.}}'**
  String settingsCsvDupes(int count);

  /// CSV default account note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row used the first account (name not recognised).} other{{count} rows used the first account (name not recognised).}}'**
  String settingsCsvDefaultAccount(int count);

  /// CSV default category note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row used a default category (name not recognised).} other{{count} rows used a default category (name not recognised).}}'**
  String settingsCsvDefaultCategory(int count);

  /// CSV default date note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row had no date and will be dated today.} other{{count} rows had no date and will be dated today.}}'**
  String settingsCsvDefaultDate(int count);

  /// CSV sign inference note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row had no Type; income/expense was taken from the +/- sign.} other{{count} rows had no Type; income/expense was taken from the +/- sign.}}'**
  String settingsCsvSignInferred(int count);

  /// CSV sign inference unavailable note
  ///
  /// In en, this message translates to:
  /// **'Some rows have no Type and all amounts have the same sign, so they were added as expenses.'**
  String get settingsCsvSignUnavailable;

  /// CSV all duplicates notice
  ///
  /// In en, this message translates to:
  /// **'Nothing new to import: those rows are already in the app.'**
  String get settingsCsvNothingNew;

  /// CSV no valid rows notice
  ///
  /// In en, this message translates to:
  /// **'No transactions to import.'**
  String get settingsCsvEmpty;

  /// Import notes dialog title
  ///
  /// In en, this message translates to:
  /// **'Import notes'**
  String get settingsImportNotes;

  /// Progress while importing CSV
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get settingsImporting;

  /// CSV save failed notice
  ///
  /// In en, this message translates to:
  /// **'Could not save the imported transactions, so nothing was added. Please try again.'**
  String get settingsImportSaveFailed;

  /// Notice after CSV import succeeds
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 transaction.} other{Imported {count} transactions.}}'**
  String settingsImportedCount(int count);

  /// Restore preview intro without timestamp
  ///
  /// In en, this message translates to:
  /// **'This backup contains:'**
  String get restoreSummaryContains;

  /// Restore preview intro with timestamp
  ///
  /// In en, this message translates to:
  /// **'This backup, made {date}, contains:'**
  String restoreSummaryContainsDate(String date);

  /// Restore preview replacement heading
  ///
  /// In en, this message translates to:
  /// **'It will REPLACE your current data:'**
  String get restoreSummaryReplace;

  /// Restore preview carried over note
  ///
  /// In en, this message translates to:
  /// **'This older backup has no {items}, so yours are kept.'**
  String restoreSummaryCarriedOver(String items);

  /// Restore preview undo note
  ///
  /// In en, this message translates to:
  /// **'Your current data is saved first, so you can undo this from Settings.'**
  String get restoreSummaryUndoNote;

  /// Restore preview empty collection text
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get restoreSummaryNothing;

  /// CSV preview sheet title
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 transaction?} other{Import {count} transactions?}}'**
  String csvPreviewTitle(int count);

  /// CSV preview total expenses
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get csvTotalExpenses;

  /// CSV preview total income
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get csvTotalIncome;

  /// CSV preview total transfers
  ///
  /// In en, this message translates to:
  /// **'Total transfers'**
  String get csvTotalTransfers;

  /// Button to hide amounts in CSV preview
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get csvHideAmounts;

  /// Button to reveal amounts in CSV preview
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get csvShowAmounts;

  /// Hidden CSV row accessibility label
  ///
  /// In en, this message translates to:
  /// **'{title}, amount hidden'**
  String csvPreviewHiddenA11y(String title);

  /// CSV preview skipped rows note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row will be skipped.} other{{count} rows will be skipped.}}'**
  String csvSkippedNote(int count);

  /// CSV preview duplicates note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 duplicate was left out.} other{{count} duplicates were left out.}}'**
  String csvDupesLeftOut(int count);

  /// CSV preview defaulted date note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row has no date and will be dated today.} other{{count} rows have no date and will be dated today.}}'**
  String csvNoDateNote(int count);

  /// CSV preview defaulted account note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row uses your first account (name not recognised).} other{{count} rows use your first account (name not recognised).}}'**
  String csvDefaultAccNote(int count);

  /// CSV preview defaulted category note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row uses a default category.} other{{count} rows use a default category.}}'**
  String csvDefaultCatNote(int count);

  /// CSV preview no type note
  ///
  /// In en, this message translates to:
  /// **'Rows with no Type are added as expenses.'**
  String get csvNoTypeExpense;

  /// CSV preview undo note
  ///
  /// In en, this message translates to:
  /// **'You can undo right after.'**
  String get csvUndoRightAfter;

  /// CSV preview confirm button
  ///
  /// In en, this message translates to:
  /// **'Import {count}'**
  String csvImportButton(int count);

  /// Accounts screen title
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// Add account tooltip
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get accountsAddTooltip;

  /// Excluded account label
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get accountsExcludedBadge;

  /// Delete account dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountsDeleteTitle;

  /// Delete account dialog message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed. Accounts that still have transactions cannot be deleted.'**
  String accountsDeleteMessage(String name);

  /// Notice after account deleted
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountsDeleted;

  /// Edit account sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountsEditTitle;

  /// New account sheet title
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountsNewTitle;

  /// Account name field label
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountsNameLabel;

  /// Account name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Chase Checking, Cash Wallet'**
  String get accountsNameHint;

  /// Validation error for empty account name
  ///
  /// In en, this message translates to:
  /// **'Please enter an account name'**
  String get accountsErrName;

  /// Balance field when editing account
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get accountsCurrentBalance;

  /// Balance field when adding account
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get accountsInitialBalance;

  /// Account type label
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountsTypeLabel;

  /// Color accent label
  ///
  /// In en, this message translates to:
  /// **'Color accent'**
  String get accountsColorAccent;

  /// Exclude from total switch
  ///
  /// In en, this message translates to:
  /// **'Exclude from total balance'**
  String get accountsExcludeSwitch;

  /// Update account button
  ///
  /// In en, this message translates to:
  /// **'Update account'**
  String get accountsUpdateButton;

  /// Error when deleting last account
  ///
  /// In en, this message translates to:
  /// **'At least one account is required.'**
  String get accountsMinOneRequired;

  /// Error when deleting account in use
  ///
  /// In en, this message translates to:
  /// **'This account is still used by {usage}. Move or delete those first.'**
  String accountsStillInUse(String usage);

  /// Categories screen title
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Add category tooltip
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoriesAddTooltip;

  /// Edit category sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoriesEditTitle;

  /// New category sheet title
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNewTitle;

  /// Category name field label
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoriesNameLabel;

  /// Category name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries, Gym, Salary'**
  String get categoriesNameHint;

  /// Empty category name error
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name'**
  String get categoriesErrName;

  /// Duplicate category name error
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists'**
  String get categoriesErrDuplicate;

  /// Select icon label
  ///
  /// In en, this message translates to:
  /// **'Select icon'**
  String get categoriesSelectIcon;

  /// Color palette label
  ///
  /// In en, this message translates to:
  /// **'Color palette'**
  String get categoriesColorPalette;

  /// Update category button
  ///
  /// In en, this message translates to:
  /// **'Update category'**
  String get categoriesUpdateButton;

  /// Delete category button
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoriesDeleteAction;

  /// Delete category dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoriesDeleteTitle;

  /// Delete category dialog message
  ///
  /// In en, this message translates to:
  /// **'Transactions, budgets, subscriptions and templates using \"{name}\" will be moved to \"{fallback}\".'**
  String categoriesDeleteMessage(String name, String fallback);

  /// Error when deleting catch-all category
  ///
  /// In en, this message translates to:
  /// **'This is the catch-all category and cannot be deleted.'**
  String get categoriesCannotDeleteDefault;

  /// Goals screen title
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get goalsTitle;

  /// New goal tooltip
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsNewTooltip;

  /// Empty goals title
  ///
  /// In en, this message translates to:
  /// **'No savings goals'**
  String get goalsEmptyTitle;

  /// Empty goals subtitle
  ///
  /// In en, this message translates to:
  /// **'Set a target for an emergency fund, travel, or big purchase!'**
  String get goalsEmptySubtitle;

  /// Create goal button
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalsCreate;

  /// Edit goal screen title
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalsEditTitle;

  /// New goal screen title
  ///
  /// In en, this message translates to:
  /// **'New savings goal'**
  String get goalsNewTitle;

  /// Delete goal tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get goalsDeleteTooltip;

  /// Delete goal dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete goal?'**
  String get goalsDeleteTitle;

  /// Delete goal dialog message
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? You can undo right after.'**
  String goalsDeleteMessage(String name);

  /// Notice after deleting goal
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String goalsDeleted(String name);

  /// Goal days remaining
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Due today} =1{1 day left} other{{count} days left}}'**
  String goalsDaysLeft(int count);

  /// Goal past target date
  ///
  /// In en, this message translates to:
  /// **'Due date passed'**
  String get goalsPastDue;

  /// Edit goal icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalsEditTooltip;

  /// Goal progress bar accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String goalsSavedA11y(String name);

  /// Saved column label
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get goalsSavedLabel;

  /// Target column label
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get goalsTargetLabel;

  /// Add funds button
  ///
  /// In en, this message translates to:
  /// **'Add funds'**
  String get goalsAddFunds;

  /// Add funds dialog title
  ///
  /// In en, this message translates to:
  /// **'Contribute to {name}'**
  String goalsContributeTitle(String name);

  /// Contribution amount field label
  ///
  /// In en, this message translates to:
  /// **'Amount to add'**
  String get goalsAmountToAdd;

  /// Optional note field label
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get goalsNoteOptional;

  /// Notice after adding goal funds
  ///
  /// In en, this message translates to:
  /// **'Added {amount} to {name}.'**
  String goalsAddedFunds(String amount, String name);

  /// Goal name label
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalsNameLabel;

  /// Goal name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Emergency Fund, New Laptop, Vacation'**
  String get goalsNameHint;

  /// Target amount label
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalsTargetAmount;

  /// Current saved label
  ///
  /// In en, this message translates to:
  /// **'Current saved'**
  String get goalsCurrentSaved;

  /// Starting amount label
  ///
  /// In en, this message translates to:
  /// **'Starting amount'**
  String get goalsStartingAmount;

  /// Target date label
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get goalsTargetDate;

  /// Target date accessibility label
  ///
  /// In en, this message translates to:
  /// **'Target date, {date}'**
  String goalsTargetDateA11y(String date);

  /// Goal notes hint
  ///
  /// In en, this message translates to:
  /// **'Notes or motivations...'**
  String get goalsNotesHint;

  /// Empty goal name error
  ///
  /// In en, this message translates to:
  /// **'Please enter goal name'**
  String get goalsErrName;

  /// Invalid goal target error
  ///
  /// In en, this message translates to:
  /// **'Target amount must be greater than 0'**
  String get goalsErrTarget;

  /// Generic amount > 0 validation error
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get errAmountGtZero;

  /// Subscriptions screen title
  ///
  /// In en, this message translates to:
  /// **'Subscriptions & bills'**
  String get subsTitle;

  /// Add subscription tooltip
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get subsAddTooltip;

  /// Monthly burn rate label
  ///
  /// In en, this message translates to:
  /// **'Monthly burn rate'**
  String get subsMonthlyBurnRate;

  /// Active subscriptions count badge
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String subsActiveCount(int count);

  /// Paused subscription status badge
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get subsPausedBadge;

  /// Empty subscriptions title
  ///
  /// In en, this message translates to:
  /// **'No subscriptions'**
  String get subsEmptyTitle;

  /// Empty subscriptions subtitle
  ///
  /// In en, this message translates to:
  /// **'Track Netflix, Spotify, gym memberships, and renewal alerts in one place.'**
  String get subsEmptySubtitle;

  /// Subscription due in N days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Due today} =1{Due tomorrow} other{Due in {count} days}}'**
  String subsDueDays(int count);

  /// Paid this cycle badge
  ///
  /// In en, this message translates to:
  /// **'Paid for this cycle'**
  String get subsPaidCycle;

  /// Broken subscription warning
  ///
  /// In en, this message translates to:
  /// **'Needs attention: missing account or expense category. Tap to fix.'**
  String get subsNeedsAttention;

  /// Active switch semantics label
  ///
  /// In en, this message translates to:
  /// **'{name} active'**
  String subsActiveA11y(String name);

  /// Tooltip for disabled log button
  ///
  /// In en, this message translates to:
  /// **'Paused subscription cannot be logged'**
  String get subsPausedTooltip;

  /// Tooltip for broken subscription log button
  ///
  /// In en, this message translates to:
  /// **'Fix missing account or category first'**
  String get subsFixFirstTooltip;

  /// Tooltip for log payment button
  ///
  /// In en, this message translates to:
  /// **'Log this payment as an expense'**
  String get subsLogExpenseTooltip;

  /// Already logged confirmation title
  ///
  /// In en, this message translates to:
  /// **'Log again?'**
  String get subsLogAgainTitle;

  /// Already logged confirmation message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" was already logged for this billing cycle. Log another payment?'**
  String subsLogAgainMessage(String name);

  /// Confirm log anyway button
  ///
  /// In en, this message translates to:
  /// **'Log anyway'**
  String get subsLogAnyway;

  /// Error when logging subscription payment fails
  ///
  /// In en, this message translates to:
  /// **'Could not log this subscription payment.'**
  String get subsLogFailed;

  /// Notice when subscription logged
  ///
  /// In en, this message translates to:
  /// **'Logged {name} as an expense'**
  String subsLoggedNotice(String name);

  /// Delete subscription title
  ///
  /// In en, this message translates to:
  /// **'Delete subscription?'**
  String get subsDeleteTitle;

  /// Delete subscription message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will stop being tracked.'**
  String subsDeleteMessage(String name);

  /// Notice after subscription deleted
  ///
  /// In en, this message translates to:
  /// **'Subscription deleted'**
  String get subsDeleted;

  /// Edit subscription sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get subsEditTitle;

  /// New subscription sheet title
  ///
  /// In en, this message translates to:
  /// **'New subscription'**
  String get subsNewTitle;

  /// Service name field label
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get subsServiceName;

  /// Service name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Netflix, Spotify, Gym, iCloud'**
  String get subsServiceHint;

  /// Empty service name error
  ///
  /// In en, this message translates to:
  /// **'Please enter a service name'**
  String get subsErrName;

  /// Billing cycle label
  ///
  /// In en, this message translates to:
  /// **'Billing cycle'**
  String get subsBillingCycle;

  /// Billing day slider label
  ///
  /// In en, this message translates to:
  /// **'Billing day of month: {day}'**
  String subsBillingDay(int day);

  /// Billing day slider semantics
  ///
  /// In en, this message translates to:
  /// **'Billing day {day} of the month'**
  String subsBillingDayA11y(int day);

  /// Billing month dropdown label
  ///
  /// In en, this message translates to:
  /// **'Billing month'**
  String get subsBillingMonth;

  /// Update subscription button
  ///
  /// In en, this message translates to:
  /// **'Update subscription'**
  String get subsUpdateButton;

  /// Loans screen title
  ///
  /// In en, this message translates to:
  /// **'Loans & shared money'**
  String get loansTitle;

  /// Lent tab label
  ///
  /// In en, this message translates to:
  /// **'Lent ({count})'**
  String loansTabLent(int count);

  /// Borrowed tab label
  ///
  /// In en, this message translates to:
  /// **'Borrowed ({count})'**
  String loansTabBorrowed(int count);

  /// Add loan tooltip
  ///
  /// In en, this message translates to:
  /// **'Add loan'**
  String get loansAddTooltip;

  /// Receivable summary label
  ///
  /// In en, this message translates to:
  /// **'They owe me'**
  String get loansTheyOweMe;

  /// Payable summary label
  ///
  /// In en, this message translates to:
  /// **'I owe them'**
  String get loansIOweThem;

  /// Empty lent loans title
  ///
  /// In en, this message translates to:
  /// **'No lent money'**
  String get loansEmptyLentTitle;

  /// Empty borrowed loans title
  ///
  /// In en, this message translates to:
  /// **'No borrowed money'**
  String get loansEmptyBorrowedTitle;

  /// Empty lent loans subtitle
  ///
  /// In en, this message translates to:
  /// **'Keep track of money lent to friends or coworkers.'**
  String get loansEmptyLentSub;

  /// Empty borrowed loans subtitle
  ///
  /// In en, this message translates to:
  /// **'Keep track of money you borrowed.'**
  String get loansEmptyBorrowedSub;

  /// Log lent money button
  ///
  /// In en, this message translates to:
  /// **'Log lent money'**
  String get loansLogLent;

  /// Log borrowed money button
  ///
  /// In en, this message translates to:
  /// **'Log borrowed money'**
  String get loansLogBorrowed;

  /// Loan due date
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String loansDueDatePrefix(String date);

  /// Settled loan label
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get loansSettled;

  /// Remaining loan amount label
  ///
  /// In en, this message translates to:
  /// **'Remaining of {amount}'**
  String loansRemainingOf(String amount);

  /// Hidden remaining loan amount
  ///
  /// In en, this message translates to:
  /// **'Remaining amount hidden'**
  String get loansRemainingHiddenA11y;

  /// Loan progress bar semantics
  ///
  /// In en, this message translates to:
  /// **'Repayment progress with {name}'**
  String loansRepaymentA11y(String name);

  /// Delete loan dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete this loan?'**
  String get loansDeleteTitle;

  /// Delete loan dialog message
  ///
  /// In en, this message translates to:
  /// **'The loan with {name} and its payment history will be removed.'**
  String loansDeleteMessage(String name);

  /// Notice after loan deleted
  ///
  /// In en, this message translates to:
  /// **'Loan deleted'**
  String get loansDeleted;

  /// Record payment button
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get loansRecordPayment;

  /// New loan sheet title
  ///
  /// In en, this message translates to:
  /// **'New loan / debt'**
  String get loansNewTitle;

  /// Lent segment label
  ///
  /// In en, this message translates to:
  /// **'I lent (they owe me)'**
  String get loansSegLent;

  /// Borrowed segment label
  ///
  /// In en, this message translates to:
  /// **'I borrowed (I owe)'**
  String get loansSegBorrowed;

  /// Contact name field label
  ///
  /// In en, this message translates to:
  /// **'Contact name'**
  String get loansContactName;

  /// Contact name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex, Priya, Mom'**
  String get loansContactHint;

  /// Empty contact name error
  ///
  /// In en, this message translates to:
  /// **'Please enter a contact name'**
  String get loansErrContact;

  /// Loan notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes / reason (optional)'**
  String get loansNotesReason;

  /// Due date accessibility label
  ///
  /// In en, this message translates to:
  /// **'Due date, {date}'**
  String loansDueDateA11y(String date);

  /// Select due date label
  ///
  /// In en, this message translates to:
  /// **'Select due date'**
  String get loansSelectDueDate;

  /// Due date display label
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String loansDueLabel(String date);

  /// Record payment dialog title
  ///
  /// In en, this message translates to:
  /// **'Record payment ({name})'**
  String loansRecordTitle(String name);

  /// Payment amount label
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get loansPaymentAmount;

  /// Payment note hint
  ///
  /// In en, this message translates to:
  /// **'Note (e.g. Venmo, Cash)'**
  String get loansPaymentNoteHint;

  /// Confirm payment button
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get loansConfirmPayment;

  /// Notice when loan payment capped to remaining
  ///
  /// In en, this message translates to:
  /// **'Recorded {amount}, the amount still owed.'**
  String loansCappedNotice(String amount);

  /// Bill splitter screen title
  ///
  /// In en, this message translates to:
  /// **'Bill splitter'**
  String get billsTitle;

  /// New bill split tooltip
  ///
  /// In en, this message translates to:
  /// **'New bill split'**
  String get billsNewTooltip;

  /// Empty bill splits title
  ///
  /// In en, this message translates to:
  /// **'No shared bills'**
  String get billsEmptyTitle;

  /// Empty bill splits subtitle
  ///
  /// In en, this message translates to:
  /// **'Split restaurant checks, group trips, and groceries with friends.'**
  String get billsEmptySubtitle;

  /// Split a bill button
  ///
  /// In en, this message translates to:
  /// **'Split a bill'**
  String get billsSplitAction;

  /// Bill split totals line
  ///
  /// In en, this message translates to:
  /// **'Total {total}, collected {collected}'**
  String billsSummary(String total, String collected);

  /// Privacy mode bill split totals
  ///
  /// In en, this message translates to:
  /// **'Total: amount hidden, Collected: amount hidden'**
  String get billsSummaryHiddenA11y;

  /// Delete bill dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete this bill?'**
  String get billsDeleteTitle;

  /// Delete bill dialog message
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and its payment status will be removed.'**
  String billsDeleteMessage(String title);

  /// Notice after bill deleted
  ///
  /// In en, this message translates to:
  /// **'Bill deleted'**
  String get billsDeleted;

  /// Bill split progress bar semantics
  ///
  /// In en, this message translates to:
  /// **'{title} collected'**
  String billsCollectedA11y(String title);

  /// Participants heading
  ///
  /// In en, this message translates to:
  /// **'Participants:'**
  String get billsParticipantsLabel;

  /// Tooltip to mark participant unpaid
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as unpaid'**
  String billsMarkUnpaid(String name);

  /// Tooltip to mark participant paid
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as paid'**
  String billsMarkPaid(String name);

  /// New bill split sheet title
  ///
  /// In en, this message translates to:
  /// **'Split a new bill'**
  String get billsNewSheetTitle;

  /// Bill title field label
  ///
  /// In en, this message translates to:
  /// **'Bill title'**
  String get billsTitleLabel;

  /// Bill title hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Dinner with Friends, Airbnb, Road Trip'**
  String get billsTitleHint;

  /// Total bill field label
  ///
  /// In en, this message translates to:
  /// **'Total bill'**
  String get billsTotalLabel;

  /// Participants field label
  ///
  /// In en, this message translates to:
  /// **'Participants (comma-separated)'**
  String get billsNamesLabel;

  /// Participants hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex, Maria, David, Me'**
  String get billsNamesHint;

  /// Empty bill title error
  ///
  /// In en, this message translates to:
  /// **'Please enter a bill title'**
  String get billsErrTitle;

  /// Empty participants error
  ///
  /// In en, this message translates to:
  /// **'Enter at least one participant'**
  String get billsErrNames;

  /// Create bill split button
  ///
  /// In en, this message translates to:
  /// **'Split evenly & create'**
  String get billsCreateButton;

  /// Assets screen title
  ///
  /// In en, this message translates to:
  /// **'Assets & net worth'**
  String get assetsTitle;

  /// Add asset tooltip
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get assetsAddTooltip;

  /// Total net worth card label
  ///
  /// In en, this message translates to:
  /// **'Total net worth'**
  String get assetsTotalNetWorth;

  /// Bank & cash metric label
  ///
  /// In en, this message translates to:
  /// **'Bank & cash'**
  String get assetsBankAndCash;

  /// Tracked assets metric label
  ///
  /// In en, this message translates to:
  /// **'Tracked assets'**
  String get assetsTrackedAssets;

  /// Money lent metric label
  ///
  /// In en, this message translates to:
  /// **'Money lent'**
  String get assetsMoneyLent;

  /// Debts owed metric label
  ///
  /// In en, this message translates to:
  /// **'Debts owed'**
  String get assetsDebtsOwed;

  /// Empty assets title
  ///
  /// In en, this message translates to:
  /// **'No assets logged'**
  String get assetsEmptyTitle;

  /// Empty assets subtitle
  ///
  /// In en, this message translates to:
  /// **'Track your investments, real estate, gold, and crypto portfolios alongside daily spending.'**
  String get assetsEmptySubtitle;

  /// Add first asset button
  ///
  /// In en, this message translates to:
  /// **'Add first asset'**
  String get assetsAddFirst;

  /// Asset subtitle
  ///
  /// In en, this message translates to:
  /// **'{type}, updated {date}'**
  String assetsUpdatedMeta(String type, String date);

  /// Edit asset tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get assetsEditTooltip;

  /// Delete asset tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete asset'**
  String get assetsDeleteTooltip;

  /// Delete asset dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete asset?'**
  String get assetsDeleteTitle;

  /// Delete asset dialog message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your net worth.'**
  String assetsDeleteMessage(String name);

  /// Notice after asset deleted
  ///
  /// In en, this message translates to:
  /// **'Asset deleted'**
  String get assetsDeleted;

  /// Edit asset sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get assetsEditTitle;

  /// New asset sheet title
  ///
  /// In en, this message translates to:
  /// **'New asset'**
  String get assetsNewTitle;

  /// Asset name label
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get assetsNameLabel;

  /// Asset name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. S&P 500 Index, Bitcoin, Apartment 4B'**
  String get assetsNameHint;

  /// Empty asset name error
  ///
  /// In en, this message translates to:
  /// **'Please enter an asset name'**
  String get assetsErrName;

  /// Zero asset value error
  ///
  /// In en, this message translates to:
  /// **'Enter a value greater than 0'**
  String get assetsErrValue;

  /// Current value label
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get assetsCurrentValue;

  /// Asset category label
  ///
  /// In en, this message translates to:
  /// **'Asset category'**
  String get assetsCategoryLabel;

  /// Update asset button
  ///
  /// In en, this message translates to:
  /// **'Update asset'**
  String get assetsUpdateButton;

  /// Tags screen title
  ///
  /// In en, this message translates to:
  /// **'Labels, people & places'**
  String get tagsTitle;

  /// Labels tab
  ///
  /// In en, this message translates to:
  /// **'Labels ({count})'**
  String tagsTabLabels(int count);

  /// People tab
  ///
  /// In en, this message translates to:
  /// **'People ({count})'**
  String tagsTabPeople(int count);

  /// Places tab
  ///
  /// In en, this message translates to:
  /// **'Places ({count})'**
  String tagsTabPlaces(int count);

  /// Empty tags/people/places message
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Add labels, people, or places to transactions to see them here.'**
  String get tagsEmpty;

  /// Short transaction count badge
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tx} other{{count} tx}}'**
  String tagsTxBadge(int count);

  /// Templates screen title
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templatesTitle;

  /// Add template FAB tooltip
  ///
  /// In en, this message translates to:
  /// **'Create a new template'**
  String get templatesAddTooltip;

  /// Empty templates title
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get templatesEmptyTitle;

  /// Empty templates subtitle
  ///
  /// In en, this message translates to:
  /// **'Save the things you log again and again, like coffee or lunch, and add them in one tap.'**
  String get templatesEmptySubtitle;

  /// Create template button
  ///
  /// In en, this message translates to:
  /// **'Create a template'**
  String get templatesCreate;

  /// Broken templates warning banner
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 template needs attention. Its account or category was deleted.} other{{count} templates need attention. Their account or category was deleted.}}'**
  String templatesAttentionBanner(int count);

  /// Missing account fallback
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get templatesNoAccount;

  /// Missing category fallback
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get templatesNoCategory;

  /// Template issue text
  ///
  /// In en, this message translates to:
  /// **'Needs attention: {issue}'**
  String templatesNeedsAttentionPrefix(String issue);

  /// Popup menu tooltip for template
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String templatesMoreActions(String name);

  /// Fix broken template button
  ///
  /// In en, this message translates to:
  /// **'Fix this template'**
  String get templatesFixButton;

  /// Log template now button
  ///
  /// In en, this message translates to:
  /// **'Log \"{name}\" now'**
  String templatesLogNow(String name);

  /// Notice after duplicating template
  ///
  /// In en, this message translates to:
  /// **'Duplicated \"{name}\"'**
  String templatesDuplicated(String name);

  /// Delete template dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete template?'**
  String get templatesDeleteTitle;

  /// Delete template dialog message
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed. Transactions you already logged with it are not affected.'**
  String templatesDeleteMessage(String name);

  /// Notice after deleting template
  ///
  /// In en, this message translates to:
  /// **'Template deleted'**
  String get templatesDeleted;

  /// Edit template sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get templatesEditTitle;

  /// New template sheet title
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get templatesNewTitle;

  /// Template editor subtitle
  ///
  /// In en, this message translates to:
  /// **'A template fills in a transaction for you so you can log it in one tap.'**
  String get templatesEditorHint;

  /// Template editor warning banner
  ///
  /// In en, this message translates to:
  /// **'This template needs attention before it can be used: {issues}'**
  String templatesIssueBanner(String issues);

  /// Template name field label
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templatesNameLabel;

  /// Template name hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning coffee'**
  String get templatesNameHint;

  /// Template type selector accessibility label
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get templatesTypeA11y;

  /// Template payee field label
  ///
  /// In en, this message translates to:
  /// **'Payee or description (optional)'**
  String get templatesPayeeLabel;

  /// Template payee helper text
  ///
  /// In en, this message translates to:
  /// **'Shown on the transaction. Defaults to the template name.'**
  String get templatesPayeeHelper;

  /// Template notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get templatesNotesLabel;

  /// Save template edits button
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get templatesSaveChanges;

  /// Create template button
  ///
  /// In en, this message translates to:
  /// **'Save template'**
  String get templatesSaveButton;

  /// Empty template selector sheet text
  ///
  /// In en, this message translates to:
  /// **'No templates saved yet.'**
  String get templatesSelectorEmpty;

  /// Broken template row in selector sheet
  ///
  /// In en, this message translates to:
  /// **'Needs attention. Open Manage to fix it.'**
  String get templatesSelectorBroken;

  /// Hidden template selector row semantics
  ///
  /// In en, this message translates to:
  /// **'{title}, amount hidden'**
  String templatesSelectorHiddenA11y(String title);

  /// Expense capture screen title
  ///
  /// In en, this message translates to:
  /// **'Expense capture'**
  String get captureTitle;

  /// Disclosure dialog title
  ///
  /// In en, this message translates to:
  /// **'Read payment notifications?'**
  String get captureDisclosureTitle;

  /// Disclosure dialog body
  ///
  /// In en, this message translates to:
  /// **'To suggest expenses, Coinpath reads new notifications on this phone, including while the app is closed, and looks for payments.\n\n• From apps you switch on, it saves the amount, merchant, app name and time for you to review.\n• From a new payment app, it holds only the first payment so you can review it and choose whether to switch that app on.\n• Messaging, SMS and email apps are ignored.\n• Everything stays on this phone. Notification text is never saved or sent anywhere.\n\nYou can turn this off at any time.'**
  String get captureDisclosureBody;

  /// Decline disclosure button
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get captureNotNow;

  /// Agree disclosure button
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get captureAgree;

  /// Error opening notification access settings
  ///
  /// In en, this message translates to:
  /// **'This phone does not offer notification access.'**
  String get captureNoAccessSettings;

  /// Error opening app info settings
  ///
  /// In en, this message translates to:
  /// **'Could not open app info settings.'**
  String get captureNoAppInfo;

  /// Listener reconnected notice
  ///
  /// In en, this message translates to:
  /// **'Listener reconnected.'**
  String get captureReconnected;

  /// Listener still paused notice
  ///
  /// In en, this message translates to:
  /// **'Still paused. Turn notification access off and on again.'**
  String get captureStillPaused;

  /// Capture switch title
  ///
  /// In en, this message translates to:
  /// **'Read payment notifications'**
  String get captureToggleTitle;

  /// Capture switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Suggests expenses for you to review. Nothing is added by itself.'**
  String get captureToggleSubtitle;

  /// Warning card when access missing
  ///
  /// In en, this message translates to:
  /// **'Allow notification access to finish. If the switch is greyed out, open App info, tap ⋮, then “Allow restricted settings”.'**
  String get captureNeedAccessMsg;

  /// Open notification settings button
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get captureOpenSettings;

  /// Open app info button
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get captureAppInfo;

  /// Warning card when listener paused
  ///
  /// In en, this message translates to:
  /// **'Listener is paused by Android. Tap Reconnect, or set Battery to Unrestricted in App info if this keeps happening.'**
  String get capturePausedMsg;

  /// Reconnect button
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get captureReconnect;

  /// Pending review section header
  ///
  /// In en, this message translates to:
  /// **'To review ({count})'**
  String captureToReviewHeader(int count);

  /// Allowed apps section header
  ///
  /// In en, this message translates to:
  /// **'Apps to capture from'**
  String get captureAppsHeader;

  /// Empty apps tile title
  ///
  /// In en, this message translates to:
  /// **'No apps yet'**
  String get captureNoAppsTitle;

  /// Empty apps tile subtitle
  ///
  /// In en, this message translates to:
  /// **'After a bank or e-wallet sends a payment notification, its first payment appears in “To review” and the app is listed here.'**
  String get captureNoAppsSubtitle;

  /// Troubleshooting card title
  ///
  /// In en, this message translates to:
  /// **'Missing payments?'**
  String get captureMissingTitle;

  /// Troubleshooting card subtitle
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background. In App info, set Battery to Unrestricted. Force stop also pauses capture until you open Coinpath again.'**
  String get captureMissingSubtitle;

  /// Notice when pending expense saved and app enabled
  ///
  /// In en, this message translates to:
  /// **'Saved and enabled {app}.'**
  String captureSavedEnabled(String app);

  /// Notice when saved but app still disabled
  ///
  /// In en, this message translates to:
  /// **'Saved. {app} is still off. Turn it on in Capture settings.'**
  String captureSavedStillOff(String app);

  /// Tag for new payment app
  ///
  /// In en, this message translates to:
  /// **'New app'**
  String get captureNewApp;

  /// Tag for possible duplicate
  ///
  /// In en, this message translates to:
  /// **'May already be recorded'**
  String get captureMaybeRecorded;

  /// Tag when currency differs
  ///
  /// In en, this message translates to:
  /// **'Other currency: enter the amount yourself'**
  String get captureOtherCurrency;

  /// Dismiss pending payment tooltip
  ///
  /// In en, this message translates to:
  /// **'Dismiss {title}'**
  String captureDismissTooltip(String title);

  /// Home screen capture prompt card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment to review} other{{count} payments to review}}'**
  String captureReviewCount(int count);

  /// Quick Add widget name
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get widgetQuickAdd;

  /// Overview widget name
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get widgetOverview;

  /// Budgets widget name
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get widgetBudgets;

  /// Home screen widgets page title
  ///
  /// In en, this message translates to:
  /// **'Home screen widgets'**
  String get widgetsTitle;

  /// Fallback Android widget hint
  ///
  /// In en, this message translates to:
  /// **'Press and hold your home screen, then choose Widgets.'**
  String get widgetsPinFallback;

  /// iOS widget hint
  ///
  /// In en, this message translates to:
  /// **'Press and hold your home screen, tap +, then search Coinpath.'**
  String get widgetsIosHint;

  /// Widget already added label
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get widgetsAdded;

  /// Added widget semantics label
  ///
  /// In en, this message translates to:
  /// **'{title} widget is on your home screen'**
  String widgetsAddedA11y(String title);

  /// Confirming widget semantics label
  ///
  /// In en, this message translates to:
  /// **'Confirming {title} widget'**
  String widgetsConfirmingA11y(String title);

  /// Add widget semantics label
  ///
  /// In en, this message translates to:
  /// **'Add {title} widget to home screen'**
  String widgetsAddA11y(String title);

  /// Default export sheet title
  ///
  /// In en, this message translates to:
  /// **'Export file'**
  String get exportTitleDefault;

  /// Save to device export choice
  ///
  /// In en, this message translates to:
  /// **'Save to this device'**
  String get exportSaveDevice;

  /// Share export choice
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// File saved notice
  ///
  /// In en, this message translates to:
  /// **'Saved {fileName}'**
  String exportSavedNotice(String fileName);

  /// Export failure notice
  ///
  /// In en, this message translates to:
  /// **'Could not export the file. Please try again.'**
  String get exportFailedNotice;

  /// About & Legal screen title
  ///
  /// In en, this message translates to:
  /// **'About & legal'**
  String get aboutLegalTitle;

  /// Privacy Policy label
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacyPolicy;

  /// Terms of Service label
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get aboutTermsOfService;

  /// Replay intro row label
  ///
  /// In en, this message translates to:
  /// **'Replay intro'**
  String get aboutReplayIntro;

  /// Legal document meta line
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}  ·  Version {version}'**
  String legalMeta(String date, int version);

  /// Legal contact card title
  ///
  /// In en, this message translates to:
  /// **'Questions, privacy requests or data deletion'**
  String get legalContactTitle;

  /// Send email button
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get legalSendEmail;

  /// Copy email address button
  ///
  /// In en, this message translates to:
  /// **'Copy email address'**
  String get legalCopyEmail;

  /// Notice when no email app found
  ///
  /// In en, this message translates to:
  /// **'No email app found. You can write to {email}.'**
  String legalNoEmailApp(String email);

  /// Email copied notice
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get legalEmailCopied;

  /// Reconsent screen title
  ///
  /// In en, this message translates to:
  /// **'We’ve updated our terms'**
  String get reconsentTitle;

  /// Reconsent screen body
  ///
  /// In en, this message translates to:
  /// **'Please review the updated Terms of Service and Privacy Policy to keep using Coinpath. The records on your device are not affected.'**
  String get reconsentBody;

  /// Read terms button
  ///
  /// In en, this message translates to:
  /// **'Read Terms of Service'**
  String get reconsentReadTerms;

  /// Read privacy button
  ///
  /// In en, this message translates to:
  /// **'Read Privacy Policy'**
  String get reconsentReadPrivacy;

  /// Accept and continue button
  ///
  /// In en, this message translates to:
  /// **'Accept and continue'**
  String get reconsentAccept;

  /// Failed saving consent choice
  ///
  /// In en, this message translates to:
  /// **'Could not save your choice. Please try again.'**
  String get reconsentSaveFailed;

  /// Onboarding slide 1 title
  ///
  /// In en, this message translates to:
  /// **'Your money, at a glance'**
  String get onboardingSlide1Title;

  /// Onboarding slide 1 body
  ///
  /// In en, this message translates to:
  /// **'Track accounts, spending, budgets, and savings goals in one private ledger on your phone.'**
  String get onboardingSlide1Body;

  /// Onboarding slide 1 preview accessibility label
  ///
  /// In en, this message translates to:
  /// **'Sample of the home screen: a balance card with income and expenses, and recent transactions'**
  String get onboardingSlide1PreviewLabel;

  /// Onboarding slide 2 title
  ///
  /// In en, this message translates to:
  /// **'Log it in seconds'**
  String get onboardingSlide2Title;

  /// Onboarding slide 2 body
  ///
  /// In en, this message translates to:
  /// **'Add up items with the built-in calculator buttons, like 12.50 + 3.20. Save frequent purchases as templates for one-tap logging.'**
  String get onboardingSlide2Body;

  /// Onboarding slide 2 preview accessibility label
  ///
  /// In en, this message translates to:
  /// **'Sample of the amount field adding two typed amounts, and template shortcuts'**
  String get onboardingSlide2PreviewLabel;

  /// Onboarding slide 3 title
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onboardingSlide3Title;

  /// Onboarding slide 3 body
  ///
  /// In en, this message translates to:
  /// **'Stored on this device. Your phone\'s backup may keep a copy.'**
  String get onboardingSlide3Body;

  /// Onboarding slide 3 bullet 1
  ///
  /// In en, this message translates to:
  /// **'No account, ads or tracking.'**
  String get onboardingSlide3Point1;

  /// Onboarding slide 3 bullet 2
  ///
  /// In en, this message translates to:
  /// **'No special permissions needed to track manually. Optional notification access is only used if you enable expense capture; Coinpath never asks for your camera, contacts, or location.'**
  String get onboardingSlide3Point2;

  /// Onboarding slide 3 bullet 3
  ///
  /// In en, this message translates to:
  /// **'Files are saved or shared only when you choose to back up or export, using your phone’s own file picker.'**
  String get onboardingSlide3Point3;

  /// Onboarding slide 3 bullet 4
  ///
  /// In en, this message translates to:
  /// **'You can export or reset your data any time in Settings.'**
  String get onboardingSlide3Point4;

  /// Onboarding skip button
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Onboarding next button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Onboarding replay done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get onboardingDone;

  /// Onboarding get started button
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Hint under disabled Get Started button
  ///
  /// In en, this message translates to:
  /// **'Confirm the terms and age requirement to continue.'**
  String get onboardingTickToContinue;

  /// Onboarding page indicator semantics
  ///
  /// In en, this message translates to:
  /// **'Page {index} of {count}'**
  String onboardingPageOf(int index, int count);

  /// Replay mode agreed message without date
  ///
  /// In en, this message translates to:
  /// **'You agreed to the current terms.'**
  String get onboardingReplayAgreed;

  /// Replay mode agreed message with date
  ///
  /// In en, this message translates to:
  /// **'You agreed to the current terms on {date}.'**
  String onboardingReplayAgreedOn(String date);

  /// Sample badge on onboarding previews
  ///
  /// In en, this message translates to:
  /// **'SAMPLE'**
  String get onboardingSampleBadge;

  /// Sample transaction in onboarding preview
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get onboardingSampleBreakfast;

  /// Sample template in onboarding preview
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get onboardingSampleTrain;

  /// Sample template in onboarding preview
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get onboardingSampleCoffee;

  /// Fallback accessibility label for sample preview
  ///
  /// In en, this message translates to:
  /// **'Sample screen'**
  String get onboardingSampleScreen;

  /// Screen reader custom action to move an item earlier in a reorderable grid.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get reorderMoveEarlier;

  /// Screen reader custom action to move an item later in a reorderable grid.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get reorderMoveLater;

  /// Spoken addition operator for screen readers.
  ///
  /// In en, this message translates to:
  /// **'plus'**
  String get calcOpPlus;

  /// Spoken subtraction operator for screen readers.
  ///
  /// In en, this message translates to:
  /// **'minus'**
  String get calcOpMinus;

  /// Spoken multiplication operator for screen readers.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get calcOpTimes;

  /// Spoken division operator for screen readers.
  ///
  /// In en, this message translates to:
  /// **'divided by'**
  String get calcOpDividedBy;

  /// Validation error when template name is blank.
  ///
  /// In en, this message translates to:
  /// **'Give the template a name'**
  String get templateErrNameEmpty;

  /// Validation error when template name exceeds character limit.
  ///
  /// In en, this message translates to:
  /// **'Keep the name under {max} characters'**
  String templateErrNameTooLong(int max);

  /// Validation error when another template already has this name.
  ///
  /// In en, this message translates to:
  /// **'You already have a template called \"{name}\"'**
  String templateErrNameDuplicate(String name);

  /// Validation error when template amount exceeds upper bound.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large'**
  String get templateErrAmountTooLarge;

  /// Validation error when trying to save a transfer as a template.
  ///
  /// In en, this message translates to:
  /// **'Transfers can\'t be saved as templates'**
  String get templateErrNoTransfer;

  /// Template issue when no account is selected.
  ///
  /// In en, this message translates to:
  /// **'Pick an account'**
  String get templateIssuePickAccount;

  /// Template issue when its linked account was deleted.
  ///
  /// In en, this message translates to:
  /// **'The account for this template was deleted. Pick another.'**
  String get templateIssueAccountDeleted;

  /// Template issue when no category is selected.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get templateIssuePickCategory;

  /// Template issue when its linked category was deleted.
  ///
  /// In en, this message translates to:
  /// **'The category for this template was deleted. Pick another.'**
  String get templateIssueCategoryDeleted;

  /// Template issue when an income template points to an expense category.
  ///
  /// In en, this message translates to:
  /// **'Pick an income category'**
  String get templateIssuePickIncomeCategory;

  /// Template issue when an expense template points to an income category.
  ///
  /// In en, this message translates to:
  /// **'Pick an expense category'**
  String get templateIssuePickExpenseCategory;

  /// Error when logging a subscription whose account no longer exists.
  ///
  /// In en, this message translates to:
  /// **'The account for this subscription no longer exists. Edit it to pick another account.'**
  String get subsErrAccountMissing;

  /// Error when logging a subscription whose category is missing or not an expense category.
  ///
  /// In en, this message translates to:
  /// **'The category for this subscription is missing or not an expense category. Edit it to pick one.'**
  String get subsErrCategoryInvalid;

  /// Error when persisting a logged subscription payment fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the subscription payment. Please try again.'**
  String get subsErrSaveFailed;

  /// Error when acting on a template that no longer exists.
  ///
  /// In en, this message translates to:
  /// **'That template no longer exists.'**
  String get templatesErrNotFound;

  /// Error when attempting to log a template that has unresolved issues.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" needs attention: {issue}'**
  String templatesErrNeedsAttention(String name, String issue);

  /// Error when saving a transaction from a template fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save this transaction, so nothing was logged.'**
  String get templatesErrSaveFailed;

  /// Error when a backup fails consistency checks on apply.
  ///
  /// In en, this message translates to:
  /// **'This backup is inconsistent and cannot be restored. Nothing was changed.'**
  String get restoreErrInconsistent;

  /// Error when saving restored backup data to local storage fails.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved to this device, so nothing was changed.'**
  String get restoreErrSaveFailed;

  /// Warning shown on CSV preview when headers look like an invoice or order list.
  ///
  /// In en, this message translates to:
  /// **'This looks like an invoice or order list, not your transactions. Check the rows below before importing.'**
  String get csvWarnInvoiceList;

  /// Warning shown on CSV preview when Type, Account, and Category columns are absent.
  ///
  /// In en, this message translates to:
  /// **'This file has no Type, Account or Category column. Check that these are your transactions.'**
  String get csvWarnMissingColumns;

  /// Header title of exported PDF financial statement.
  ///
  /// In en, this message translates to:
  /// **'Coinpath financial report'**
  String get pdfReportTitle;

  /// Subtitle on PDF financial report when covering all dates.
  ///
  /// In en, this message translates to:
  /// **'All-time financial statement'**
  String get pdfAllTimeStatement;

  /// Timestamp label on PDF report header.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String pdfGeneratedOn(String date);

  /// Summary card title for net savings on PDF report.
  ///
  /// In en, this message translates to:
  /// **'Net savings'**
  String get pdfNetSavings;

  /// Section title for account balances table in PDF report.
  ///
  /// In en, this message translates to:
  /// **'Account balances'**
  String get pdfAccountBalances;

  /// Column header for account name in PDF report.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get pdfColAccountName;

  /// Column header for current balance in PDF report.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get pdfColCurrentBalance;

  /// Section title with entry count for transactions table in PDF report.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Transaction Ledger (1 entry)} other{Transaction Ledger ({count} entries)}}'**
  String pdfTransactionLedger(int count);

  /// Column header for transaction description in PDF report.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get pdfColDescription;

  /// Full consent agreement sentence with tappable Terms of Service and Privacy Policy placeholders.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the {terms} and {privacy}.'**
  String consentAgreementText(String terms, String privacy);

  /// Capture settings screen title
  ///
  /// In en, this message translates to:
  /// **'Capture settings'**
  String get captureSettingsTitle;

  /// Dismiss a pending payment button
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get captureDismiss;

  /// Save button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Save {title}'**
  String captureSaveA11y(String title);

  /// Edit button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Edit {title}'**
  String captureEditA11y(String title);

  /// Open the editor to check a payment
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get captureReviewAction;

  /// Review button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Review {title}'**
  String captureReviewA11y(String title);

  /// Button when the amount must be typed
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get captureEnterAmount;

  /// Button when no category is chosen
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get captureChooseCategory;

  /// Button when no account is chosen
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get captureChooseAccount;

  /// Bulk save button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Save {count} ready'**
  String captureSaveReady(int count);

  /// Notice after saving one payment
  ///
  /// In en, this message translates to:
  /// **'Saved {title}'**
  String captureSavedOne(String title);

  /// Notice after bulk saving
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 payment saved} other{{count} payments saved}}'**
  String captureSavedMany(int count);

  /// Notice after dismissing a payment
  ///
  /// In en, this message translates to:
  /// **'Dismissed {title}'**
  String captureDismissed(String title);

  /// Notice after dismissing the only preview from a new app
  ///
  /// In en, this message translates to:
  /// **'Dismissed. {app} stays off; turn it on in Capture settings.'**
  String captureDismissedNewApp(String app);

  /// Empty queue title
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get captureAllCaughtUp;

  /// Empty queue message
  ///
  /// In en, this message translates to:
  /// **'New payment notifications will appear here.'**
  String get captureAllCaughtUpBody;

  /// Queue could not be read
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load captured payments.'**
  String get captureLoadFailed;

  /// Try loading again button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get captureRetry;

  /// Turn capture on button
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get captureTurnOn;

  /// Turn capture off button
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get captureTurnOff;

  /// Turn off confirmation title
  ///
  /// In en, this message translates to:
  /// **'Turn off expense capture?'**
  String get captureTurnOffTitle;

  /// Turn off confirmation message
  ///
  /// In en, this message translates to:
  /// **'Payments waiting for review and your app choices will be deleted.'**
  String get captureTurnOffBody;

  /// Card note for an old pending payment
  ///
  /// In en, this message translates to:
  /// **'Removed soon if not reviewed'**
  String get captureExpiresSoon;

  /// Banner when the queue is at its limit
  ///
  /// In en, this message translates to:
  /// **'The review list is full. New payments will replace the oldest.'**
  String get captureQueueFull;

  /// Switch on a payment from a new app
  ///
  /// In en, this message translates to:
  /// **'Capture future payments from {app}'**
  String captureAllowFuture(String app);

  /// Display fallback title for a transaction imported from CSV with an empty title.
  ///
  /// In en, this message translates to:
  /// **'Imported item'**
  String get csvImportedItem;

  /// Error when an imported CSV contains NUL bytes or binary data.
  ///
  /// In en, this message translates to:
  /// **'This is not a text CSV file. Export it as CSV (UTF-8) and try again.'**
  String get csvErrNotTextCsv;

  /// Error when a CSV file has an unclosed quotation mark.
  ///
  /// In en, this message translates to:
  /// **'A quoted value is never closed, so the file is damaged. Nothing was imported.'**
  String get csvErrUnclosedQuote;

  /// Error when a CSV file exceeds the row limit with a known row count.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, one{This file has {rowCount} rows; the limit is 1 row per import. Split it and import the parts.} other{This file has {rowCount} rows; the limit is {limit} rows per import. Split it and import the parts.}}'**
  String csvErrTooManyRows(int rowCount, int limit);

  /// Error when a CSV file stops parsing after exceeding the row limit.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, one{This file has more than 1 row; the limit is 1 row per import. Split it and import the parts.} other{This file has more than {limit} rows; the limit is {limit} rows per import. Split it and import the parts.}}'**
  String csvErrTooManyRowsOverLimit(int limit);

  /// Error when a required CSV header column is missing.
  ///
  /// In en, this message translates to:
  /// **'No {column} column found. The first row must contain column names such as Date, Title, Amount.'**
  String csvErrMissingRequiredColumn(String column);

  /// Error when importing a CSV while no accounts exist.
  ///
  /// In en, this message translates to:
  /// **'There are no accounts to import into. Create an account first.'**
  String get csvErrNoAccounts;

  /// Skipped CSV row reason when a row has extra cells.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: has more values than there are columns'**
  String csvErrRowExtraValues(int row);

  /// Skipped CSV row reason when text fields or tag count exceed limits.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: text is too long or there are too many tags'**
  String csvErrRowTextTooLongOrTags(int row);

  /// Skipped CSV row reason when amount is missing, zero, or not numeric.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: amount is missing or not a number'**
  String csvErrRowInvalidAmount(int row);

  /// Skipped CSV row reason when amount exceeds the maximum bound.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: amount is unrealistically large'**
  String csvErrRowAmountTooLarge(int row);

  /// Skipped CSV row reason when a date cannot be parsed.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: unrecognised or impossible date \"{value}\"'**
  String csvErrRowInvalidDate(int row, String value);

  /// Skipped CSV row reason when a transfer lacks a distinct valid destination account.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: transfer needs a different, existing destination account'**
  String csvErrRowInvalidTransfer(int row);

  /// Fallback error when decoding a backup hits an unexpected value.
  ///
  /// In en, this message translates to:
  /// **'This file contains unexpected or damaged values, so nothing was imported.'**
  String get backupErrUnexpected;

  /// Error when a backup file cannot be parsed as JSON.
  ///
  /// In en, this message translates to:
  /// **'The file is not valid JSON.'**
  String get backupErrInvalidJson;

  /// Error when the root of a backup JSON file is not an object.
  ///
  /// In en, this message translates to:
  /// **'Unexpected file structure (expected a JSON object).'**
  String get backupErrNotJsonObject;

  /// Error when a backup's app identifier does not match Coinpath.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a different app.'**
  String get backupErrDifferentApp;

  /// Error when schemaVersion is missing, non-integer, or less than 1.
  ///
  /// In en, this message translates to:
  /// **'This file has an invalid version number.'**
  String get backupErrInvalidVersion;

  /// Error when a backup schema version is newer than supported.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer app version (schema {version}). Update the app and try again.'**
  String backupErrNewerSchema(int version);

  /// Error when no Coinpath collections exist in the backup JSON.
  ///
  /// In en, this message translates to:
  /// **'No Coinpath data found in this file.'**
  String get backupErrNoData;

  /// Error when one or more collections are missing from a backup.
  ///
  /// In en, this message translates to:
  /// **'This backup is incomplete (missing {collections}). It may have been cut off or edited, so nothing was imported.'**
  String backupErrIncomplete(String collections);

  /// Error when a backup collection value is not a JSON array.
  ///
  /// In en, this message translates to:
  /// **'\"{collection}\" must be a list.'**
  String backupErrCollectionNotList(String collection);

  /// Error when total records exceed the backup safety cap.
  ///
  /// In en, this message translates to:
  /// **'This backup contains too many records (over {limit}); nothing was imported.'**
  String backupErrTooManyRecords(int limit);

  /// Error when duplicate record ids appear in a backup collection.
  ///
  /// In en, this message translates to:
  /// **'Two {collection} share the same id (\"{id}\"); nothing was imported.'**
  String backupErrDuplicateId(String collection, String id);

  /// Error when a specific record fails validation during restore.
  ///
  /// In en, this message translates to:
  /// **'Record #{record} in \"{collection}\" is not valid ({reason}); nothing was imported.'**
  String backupErrInvalidRecord(int record, String collection, String reason);

  /// Error when a specific record cannot be parsed during restore.
  ///
  /// In en, this message translates to:
  /// **'Record #{record} in \"{collection}\" is damaged; nothing was imported.'**
  String backupErrDamagedRecord(int record, String collection);

  /// Error when an optional top-level backup field such as currency is invalid.
  ///
  /// In en, this message translates to:
  /// **'The {field} in this backup is not valid.'**
  String backupErrInvalidHeaderField(String field);

  /// Error when a backup contains zero accounts.
  ///
  /// In en, this message translates to:
  /// **'This backup contains no accounts, so restoring it would erase your data and leave nothing. Nothing was imported.'**
  String get backupErrNoAccounts;

  /// Error when the counts manifest is malformed.
  ///
  /// In en, this message translates to:
  /// **'The record counts in this file are not valid.'**
  String get backupErrInvalidCounts;

  /// Error when declared and actual record counts disagree.
  ///
  /// In en, this message translates to:
  /// **'This file lists {expected} {collection} but contains {actual}. It may have been cut off or edited, so nothing was imported.'**
  String backupErrCountMismatch(int expected, String collection, int actual);

  /// Error when transactions reference missing accounts in a backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction refers to an account that is not in this backup, so it cannot be restored safely.} other{{count} transactions refer to an account that is not in this backup, so it cannot be restored safely.}}'**
  String backupErrOrphanAccount(int count);

  /// Backup record validation reason for a missing id field.
  ///
  /// In en, this message translates to:
  /// **'missing id'**
  String get backupReasonMissingId;

  /// Backup record validation reason for excessive JSON nesting.
  ///
  /// In en, this message translates to:
  /// **'record is nested too deeply'**
  String get backupReasonNestedTooDeeply;

  /// Backup record validation reason for an out-of-range numeric field.
  ///
  /// In en, this message translates to:
  /// **'{field} is out of range'**
  String backupReasonOutOfRange(String field);

  /// Backup record validation reason for a string field exceeding max length.
  ///
  /// In en, this message translates to:
  /// **'{field} is too long'**
  String backupReasonTooLong(String field);

  /// Backup record validation reason for an unparseable or impossible date.
  ///
  /// In en, this message translates to:
  /// **'{field} is not a real date'**
  String backupReasonInvalidDate(String field);

  /// Backup record validation reason when a field must be a string array.
  ///
  /// In en, this message translates to:
  /// **'{field} must be a list of strings'**
  String backupReasonMustBeStringList(String field);

  /// Backup record validation reason when a numeric field is missing or out of range.
  ///
  /// In en, this message translates to:
  /// **'{field} is missing or out of range'**
  String backupReasonMissingOrOutOfRange(String field);

  /// Backup record validation reason when an amount must be positive.
  ///
  /// In en, this message translates to:
  /// **'{field} must be greater than zero'**
  String backupReasonMustBeGreaterThanZero(String field);

  /// Backup record validation reason for an unrecognised enum type.
  ///
  /// In en, this message translates to:
  /// **'unknown {field} type \"{value}\"'**
  String backupReasonUnknownType(String field, String value);

  /// Backup record validation reason when a field must be a string.
  ///
  /// In en, this message translates to:
  /// **'{field} must be text'**
  String backupReasonMustBeText(String field);

  /// Backup record validation reason when a category has no name.
  ///
  /// In en, this message translates to:
  /// **'category name is missing'**
  String get backupReasonCategoryNameMissing;

  /// Backup record validation reason for invalid transfer destination.
  ///
  /// In en, this message translates to:
  /// **'transfer needs a different destination account'**
  String get backupReasonTransferDestination;

  /// Backup record validation reason for an unknown budget period.
  ///
  /// In en, this message translates to:
  /// **'unknown budget period \"{value}\"'**
  String backupReasonUnknownBudgetPeriod(String value);

  /// Backup record validation reason when a field must be an array.
  ///
  /// In en, this message translates to:
  /// **'{field} must be a list'**
  String backupReasonMustBeList(String field);

  /// Backup record validation reason when an item must be a JSON object.
  ///
  /// In en, this message translates to:
  /// **'{field} must be an object'**
  String backupReasonMustBeObject(String field);

  /// Backup record validation reason when a goal contribution lacks an id.
  ///
  /// In en, this message translates to:
  /// **'contribution is missing id'**
  String get backupReasonContributionMissingId;

  /// Backup record validation reason for an unknown subscription cycle.
  ///
  /// In en, this message translates to:
  /// **'unknown billing cycle \"{value}\"'**
  String backupReasonUnknownBillingCycle(String value);

  /// Backup record validation reason for an out-of-range billingDay.
  ///
  /// In en, this message translates to:
  /// **'billingDay must be between 1 and 31'**
  String get backupReasonBillingDayRange;

  /// Backup record validation reason for an out-of-range billingMonth.
  ///
  /// In en, this message translates to:
  /// **'billingMonth must be between 1 and 12'**
  String get backupReasonBillingMonthRange;

  /// Backup record validation reason for an unknown loan type.
  ///
  /// In en, this message translates to:
  /// **'unknown loan type \"{value}\"'**
  String backupReasonUnknownLoanType(String value);

  /// Backup record validation reason when a bill-split participant lacks an id.
  ///
  /// In en, this message translates to:
  /// **'participant is missing id'**
  String get backupReasonParticipantMissingId;

  /// Backup record validation reason when a bill-split participant name is not text.
  ///
  /// In en, this message translates to:
  /// **'participant name must be text'**
  String get backupReasonParticipantNameText;

  /// Backup record validation reason for an unknown asset type.
  ///
  /// In en, this message translates to:
  /// **'unknown asset type \"{value}\"'**
  String backupReasonUnknownAssetType(String value);

  /// Backup record validation reason for an invalid template type.
  ///
  /// In en, this message translates to:
  /// **'invalid template type \"{value}\"'**
  String backupReasonInvalidTemplateType(String value);

  /// Non-fatal backup warning for transactions referencing missing categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction references a category that is not in the backup.} other{{count} transactions reference a category that is not in the backup.}}'**
  String backupWarnOrphanCategoryTx(int count);

  /// Non-fatal backup warning for budgets referencing missing categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget includes a category that is not in the backup.} other{{count} budgets include a category that is not in the backup.}}'**
  String backupWarnOrphanCategoryBudgets(int count);

  /// Non-fatal backup warning for subscriptions referencing missing accounts or categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription refers to an account or category that is not in the backup.} other{{count} subscriptions refer to an account or category that is not in the backup.}}'**
  String backupWarnInvalidSubRef(int count);

  /// Non-fatal backup warning for negative transaction amounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction has a negative amount.} other{{count} transactions have a negative amount.}}'**
  String backupWarnNegativeTxAmount(int count);

  /// Non-fatal backup warning for transaction dates outside 1990-2100.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction has a date before 1990 or after 2100.} other{{count} transactions have a date before 1990 or after 2100.}}'**
  String backupWarnOddTxDate(int count);

  /// Startup warning shown once when corrupted database records are skipped during load.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unreadable record ({collection}) was skipped.} other{{count} unreadable records ({collection}) were skipped.}}'**
  String startupUnreadableRecordsSkipped(int count, String collection);

  /// Localized prompt line inside the pre-filled support email body.
  ///
  /// In en, this message translates to:
  /// **'Describe your question or request here:'**
  String get legalEmailBodyPrompt;

  /// Amount remaining in a budget shown on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String widgetBudgetLeft(String amount);

  /// Amount over limit in a budget shown on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String widgetBudgetOver(String amount);

  /// Expense button label on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get widgetExpense;

  /// Income button label on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get widgetIncome;

  /// Transfer button label on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get widgetTransfer;

  /// Templates button label on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get widgetTemplates;

  /// Total balance caption on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get widgetTotalBalance;

  /// Header title on the Budgets home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get widgetBudgetsTitle;

  /// Status chip for budgets approaching their limit on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get widgetBudgetNear;

  /// Status chip for over-limit budgets on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get widgetBudgetOverChip;

  /// Empty state shown on the Budgets home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet. Tap to create one.'**
  String get widgetNoBudgets;

  /// Placeholder message on home-screen widgets before the first snapshot.
  ///
  /// In en, this message translates to:
  /// **'Open Coinpath to load your data'**
  String get widgetOpenToLoad;

  /// Stale month notice on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'New month · open Coinpath to refresh'**
  String get widgetNewMonth;

  /// Stale budget period notice on the Budgets home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'New period · tap to refresh'**
  String get widgetNewPeriod;

  /// Total budget count label on the Budgets home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{count} budgets}}'**
  String widgetBudgetCount(int count);

  /// Overflow indicator showing additional budgets on the small Budgets widget.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String widgetMoreBudgets(int count);

  /// Monthly income caption on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Income · {month}'**
  String widgetIncomeMonth(String month);

  /// Monthly spending caption on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Spent · {month}'**
  String widgetSpentMonth(String month);

  /// Monthly net total caption on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Net · {month}'**
  String widgetNetMonth(String month);

  /// Upcoming subscription line on the Overview home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Next bill · {name} · {when} · {amount}'**
  String widgetNextBillLine(String name, String when, String amount);

  /// Relative day label when a bill is due today on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get widgetRelativeToday;

  /// Relative day label when a bill is due tomorrow on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get widgetRelativeTomorrow;

  /// Relative day label when a bill is due in multiple days on home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{in 1 day} other{in {days} days}}'**
  String widgetRelativeInDays(int days);

  /// Name generated when duplicating a template.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String templateCopySuffix(String name);

  /// Name generated when duplicating a template whose copy name already exists.
  ///
  /// In en, this message translates to:
  /// **'{name} copy {number}'**
  String templateCopySuffixNumbered(String name, int number);

  /// Self-reference word in the localized Bill Splitter participants hint used to auto-mark the user as paid.
  ///
  /// In en, this message translates to:
  /// **'me'**
  String get billsSelfWord;

  /// About & Legal row opening the open-source licences screen
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutOpenSourceLicenses;

  /// Spoken label for a loading spinner
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// Open-source licences screen title
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licensesTitle;

  /// Error message when open-source licences fail to load
  ///
  /// In en, this message translates to:
  /// **'Could not load open-source licences.'**
  String get licensesLoadError;

  /// Group heading for licence entries without a valid package name
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get licensesOtherGroup;

  /// Self-declared minimum age confirmation checkbox label during consent
  ///
  /// In en, this message translates to:
  /// **'I confirm that I am at least 13 years old (or the minimum age required in my country).'**
  String get consentAgeConfirm;

  /// Localized legal copy for privacyTitle
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyTitle;

  /// Localized legal copy for privacySummary
  ///
  /// In en, this message translates to:
  /// **'Coinpath is a personal finance tracker that works entirely on your device. It is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). We do not run servers for it, we do not collect your data, and there are no accounts, ads or analytics.'**
  String get privacySummary;

  /// Localized legal copy for privacyS1Heading
  ///
  /// In en, this message translates to:
  /// **'Who we are'**
  String get privacyS1Heading;

  /// Localized legal copy for privacyS1P1
  ///
  /// In en, this message translates to:
  /// **'Coinpath is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). You can reach us at {email}.'**
  String privacyS1P1(String email);

  /// Localized legal copy for privacyS2Heading
  ///
  /// In en, this message translates to:
  /// **'What Coinpath stores'**
  String get privacyS2Heading;

  /// Localized legal copy for privacyS2P1
  ///
  /// In en, this message translates to:
  /// **'Everything you enter stays in a database inside the app’s private storage on your device. This includes:'**
  String get privacyS2P1;

  /// Localized legal copy for privacyS2B1
  ///
  /// In en, this message translates to:
  /// **'Accounts, balances, transactions, categories, tags, people and places you attach to transactions, and notes.'**
  String get privacyS2B1;

  /// Localized legal copy for privacyS2B2
  ///
  /// In en, this message translates to:
  /// **'Budgets, savings goals, subscriptions and bills, loans and debts, bill splits, assets and quick-add templates.'**
  String get privacyS2B2;

  /// Localized legal copy for privacyS2B3
  ///
  /// In en, this message translates to:
  /// **'Your preferences: currency, theme and Privacy Mode.'**
  String get privacyS2B3;

  /// Localized legal copy for privacyS2B4
  ///
  /// In en, this message translates to:
  /// **'Payments captured from notifications, if you turn that on: amount, currency, merchant, app name and time, plus the names of apps that send payment notifications.'**
  String get privacyS2B4;

  /// Localized legal copy for privacyS2B5
  ///
  /// In en, this message translates to:
  /// **'A record that you accepted these documents: the version, the date and time, that you confirmed you meet the minimum age requirement (only that yes, never your age or birthdate), and that onboarding was completed.'**
  String get privacyS2B5;

  /// Localized legal copy for privacyS3Heading
  ///
  /// In en, this message translates to:
  /// **'Reading notifications (optional, Android)'**
  String get privacyS3Heading;

  /// Localized legal copy for privacyS3P1
  ///
  /// In en, this message translates to:
  /// **'Expense capture is off until you turn it on, agree to the on-screen explanation and allow notification access in your phone’s settings. Coinpath then reads new notifications on your device, including while the app is closed, to find payments. It ignores messaging, SMS and email apps.'**
  String get privacyS3P1;

  /// Localized legal copy for privacyS3P2
  ///
  /// In en, this message translates to:
  /// **'For apps you switch on, it keeps the fields listed above so you can review them; for a newly detected payment app, it holds only the first payment for you to review and decide whether to switch that app on. Notification text is never saved, and nothing is sent off your device. Captured items are left out of device backups, are removed after you review them or after 30 days, and are all deleted when you turn the feature off (a coded duplicate check without readable details can remain for about a day while it is on). You can also remove access in your phone’s settings.'**
  String get privacyS3P2;

  /// Localized legal copy for privacyS4Heading
  ///
  /// In en, this message translates to:
  /// **'What we do not collect'**
  String get privacyS4Heading;

  /// Localized legal copy for privacyS4P1
  ///
  /// In en, this message translates to:
  /// **'We do not receive any of the information above. Coinpath has no account system, no servers, no advertising, no analytics and no crash reporting. As of version 1.0.0 the app does not request internet access at all, so it cannot send your data anywhere on its own.'**
  String get privacyS4P1;

  /// Localized legal copy for privacyS4P2
  ///
  /// In en, this message translates to:
  /// **'Coinpath does not access your location, contacts, camera, microphone, photos or advertising identifier.'**
  String get privacyS4P2;

  /// Localized legal copy for privacyS5Heading
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get privacyS5Heading;

  /// Localized legal copy for privacyS5P1
  ///
  /// In en, this message translates to:
  /// **'The only special access Coinpath can ask for is notification access, for the optional expense capture described above. When you choose to back up, restore, export or share a report, your phone’s own file picker, save screen, share sheet or print dialog opens. Coinpath only reads the file you pick or writes to the place you choose, and only when you ask it to.'**
  String get privacyS5P1;

  /// Localized legal copy for privacyS6Heading
  ///
  /// In en, this message translates to:
  /// **'Backups, exports and sharing'**
  String get privacyS6Heading;

  /// Localized legal copy for privacyS6P1
  ///
  /// In en, this message translates to:
  /// **'Backup (JSON), spreadsheet (CSV) and PDF report files contain your financial information in readable form and are not encrypted by Coinpath. When you save one or share it with another app or service, it leaves Coinpath’s control and that app’s or service’s own privacy policy applies. Please keep these files somewhere safe.'**
  String get privacyS6P1;

  /// Localized legal copy for privacyS6P2
  ///
  /// In en, this message translates to:
  /// **'Your phone’s operating system may also back up app data (for example through Google or Apple device backup) depending on your device settings. That is managed by you and your device provider, not by us.'**
  String get privacyS6P2;

  /// Localized legal copy for privacyS7Heading
  ///
  /// In en, this message translates to:
  /// **'Keeping and deleting your data'**
  String get privacyS7Heading;

  /// Localized legal copy for privacyS7P1
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your device until you remove it. Because we never receive it, we have no copy to access, return or delete on our side.'**
  String get privacyS7P1;

  /// Localized legal copy for privacyS7B1
  ///
  /// In en, this message translates to:
  /// **'Settings > Reset All Data clears your records. For safety it keeps one copy on your device so you can undo the reset.'**
  String get privacyS7B1;

  /// Localized legal copy for privacyS7B2
  ///
  /// In en, this message translates to:
  /// **'To remove everything, including that copy, uninstall Coinpath or clear its storage in your device settings.'**
  String get privacyS7B2;

  /// Localized legal copy for privacyS7B3
  ///
  /// In en, this message translates to:
  /// **'Individual records can be edited or deleted inside the app at any time.'**
  String get privacyS7B3;

  /// Localized legal copy for privacyS8Heading
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacyS8Heading;

  /// Localized legal copy for privacyS8P1
  ///
  /// In en, this message translates to:
  /// **'You can view and correct your records in the app, export them (Back Up My Data, Export to Spreadsheet, financial report), and delete them as described above. If you have a question or a request about your data, email {email}.'**
  String privacyS8P1(String email);

  /// Localized legal copy for privacyS9Heading
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get privacyS9Heading;

  /// Localized legal copy for privacyS9P1
  ///
  /// In en, this message translates to:
  /// **'Your data is kept in the app’s private storage, protected by your device’s operating system. Coinpath does not add its own encryption or lock, so please use a screen lock on your device and protect any backup files you create.'**
  String get privacyS9P1;

  /// Localized legal copy for privacyS10Heading
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get privacyS10Heading;

  /// Localized legal copy for privacyS10P1
  ///
  /// In en, this message translates to:
  /// **'Coinpath is intended for users who are at least 13 years old (or the minimum age required in your country), and we do not knowingly collect information from anyone. The app asks you to confirm this during setup. That confirmation is self-declared and not verified, and the app keeps only that yes, never your age or birthdate.'**
  String get privacyS10P1;

  /// Localized legal copy for privacyS11Heading
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get privacyS11Heading;

  /// Localized legal copy for privacyS11P1
  ///
  /// In en, this message translates to:
  /// **'If Coinpath changes in a way that affects your privacy (for example, adding cloud sync or analytics), we will update this policy first and ask for your agreement again when you next open the app. The version number and “Last updated” date above show which text applies.'**
  String get privacyS11P1;

  /// Localized legal copy for privacyS12Heading
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyS12Heading;

  /// Localized legal copy for privacyS12P1
  ///
  /// In en, this message translates to:
  /// **'Questions, privacy requests or concerns: {email}.'**
  String privacyS12P1(String email);

  /// Localized legal copy for termsTitle
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsTitle;

  /// Localized legal copy for termsSummary
  ///
  /// In en, this message translates to:
  /// **'These terms are the agreement between you and the developer of Coinpath (“we”, “us”, “our”) for using the app. In short: Coinpath is a record-keeping tool, your data is yours and stays on your device, and you are responsible for backing it up.'**
  String get termsSummary;

  /// Localized legal copy for termsS1Heading
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get termsS1Heading;

  /// Localized legal copy for termsS1P1
  ///
  /// In en, this message translates to:
  /// **'By ticking the agreement box in the app and using Coinpath, you agree to these Terms of Service and to the Privacy Policy. If you do not agree, please do not use the app.'**
  String get termsS1P1;

  /// Localized legal copy for termsS2Heading
  ///
  /// In en, this message translates to:
  /// **'What Coinpath is'**
  String get termsS2Heading;

  /// Localized legal copy for termsS2P1
  ///
  /// In en, this message translates to:
  /// **'Coinpath is a personal finance tracker for recording accounts, income, expenses, budgets, goals, subscriptions, loans, assets and shared bills. It is not a bank, it does not connect to your bank, and it does not move or hold money.'**
  String get termsS2P1;

  /// Localized legal copy for termsS3Heading
  ///
  /// In en, this message translates to:
  /// **'Not financial advice'**
  String get termsS3Heading;

  /// Localized legal copy for termsS3P1
  ///
  /// In en, this message translates to:
  /// **'Totals, balances, budgets, analytics, net worth and reports are calculated from what you enter and are provided for information only. They are not financial, tax, investment or legal advice. Please check important figures against your official statements before relying on them.'**
  String get termsS3P1;

  /// Localized legal copy for termsS4Heading
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get termsS4Heading;

  /// Localized legal copy for termsS4P1
  ///
  /// In en, this message translates to:
  /// **'You own the information you enter. We do not receive it, access it or claim any rights over it. You are responsible for the accuracy of what you record.'**
  String get termsS4P1;

  /// Localized legal copy for termsS5Heading
  ///
  /// In en, this message translates to:
  /// **'Backups and data loss'**
  String get termsS5Heading;

  /// Localized legal copy for termsS5P1
  ///
  /// In en, this message translates to:
  /// **'Your data lives only on your device. It can be lost if you uninstall the app, reset the data, lose or replace your device, or if the device storage fails. Use Back Up My Data regularly and keep the file somewhere safe.'**
  String get termsS5P1;

  /// Localized legal copy for termsS5P2
  ///
  /// In en, this message translates to:
  /// **'Restoring a backup replaces the data currently in the app. Coinpath keeps one on-device copy so a recent restore or reset can be undone, but that is a convenience, not a guaranteed backup.'**
  String get termsS5P2;

  /// Localized legal copy for termsS6Heading
  ///
  /// In en, this message translates to:
  /// **'Acceptable use'**
  String get termsS6Heading;

  /// Localized legal copy for termsS6P1
  ///
  /// In en, this message translates to:
  /// **'Use Coinpath lawfully and for its intended purpose. Do not try to tamper with the app, disrupt it, or copy, modify or reverse engineer it except where the law allows you to despite this restriction. Do not misrepresent exported reports as official financial statements.'**
  String get termsS6P1;

  /// Localized legal copy for termsS7Heading
  ///
  /// In en, this message translates to:
  /// **'Licence and ownership'**
  String get termsS7Heading;

  /// Localized legal copy for termsS7P1
  ///
  /// In en, this message translates to:
  /// **'We give you a personal, non-exclusive, non-transferable, revocable licence to install and use Coinpath on your own devices. The app, its name and its icon belong to us. Open-source components used in the app remain under their own licences, listed in the app under Settings > About & Legal > Open-source licences.'**
  String get termsS7P1;

  /// Localized legal copy for termsS8Heading
  ///
  /// In en, this message translates to:
  /// **'Free app'**
  String get termsS8Heading;

  /// Localized legal copy for termsS8P1
  ///
  /// In en, this message translates to:
  /// **'Coinpath is currently free, with no purchases, subscriptions or ads. If that changes, we will update these terms first.'**
  String get termsS8P1;

  /// Localized legal copy for termsS9Heading
  ///
  /// In en, this message translates to:
  /// **'Availability and changes'**
  String get termsS9Heading;

  /// Localized legal copy for termsS9P1
  ///
  /// In en, this message translates to:
  /// **'We may update, change or stop providing the app. We will try to avoid changes that put your stored data at risk, but you should keep your own backups.'**
  String get termsS9P1;

  /// Localized legal copy for termsS10Heading
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get termsS10Heading;

  /// Localized legal copy for termsS10P1
  ///
  /// In en, this message translates to:
  /// **'Coinpath is provided “as is” and “as available”, without warranties of any kind, to the fullest extent the law allows. We do not promise that it will be error-free, uninterrupted or that calculations will be accurate for every situation.'**
  String get termsS10P1;

  /// Localized legal copy for termsS11Heading
  ///
  /// In en, this message translates to:
  /// **'Limit of liability'**
  String get termsS11Heading;

  /// Localized legal copy for termsS11P1
  ///
  /// In en, this message translates to:
  /// **'To the fullest extent the law allows, we are not liable for any indirect or consequential loss, lost data, lost profits, or decisions you make based on the app. Nothing in these terms limits any right or liability that cannot be limited by law, including consumer rights that apply where you live.'**
  String get termsS11P1;

  /// Localized legal copy for termsS12Heading
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get termsS12Heading;

  /// Localized legal copy for termsS12P1
  ///
  /// In en, this message translates to:
  /// **'You must be at least 13 years old (or the minimum age required in your country) to use Coinpath. The app asks you to confirm this when you first accept these terms. That confirmation is self-declared and is not verified, and the app keeps only your yes, not your age or birthdate. If you are under the age of majority where you live, please use it with a parent or guardian’s permission.'**
  String get termsS12P1;

  /// Localized legal copy for termsS13Heading
  ///
  /// In en, this message translates to:
  /// **'Ending these terms'**
  String get termsS13Heading;

  /// Localized legal copy for termsS13P1
  ///
  /// In en, this message translates to:
  /// **'You can stop at any time by uninstalling the app. We may end your licence if you seriously breach these terms. Sections that by their nature should continue (such as the disclaimers and limit of liability) continue afterwards.'**
  String get termsS13P1;

  /// Localized legal copy for termsS14Heading
  ///
  /// In en, this message translates to:
  /// **'Governing law'**
  String get termsS14Heading;

  /// Terms: which language version applies
  ///
  /// In en, this message translates to:
  /// **'Translations of these terms and of the Privacy Policy are provided for convenience. If a translation differs from the English version, the English version applies, unless the law where you live says otherwise.'**
  String get termsS14P2;

  /// Localized legal copy for termsS14P1
  ///
  /// In en, this message translates to:
  /// **'These terms are governed by the laws of Malaysia, except where the mandatory consumer protection laws of your own country override this and give you additional rights.'**
  String get termsS14P1;

  /// Localized legal copy for termsS15Heading
  ///
  /// In en, this message translates to:
  /// **'Changes to these terms'**
  String get termsS15Heading;

  /// Localized legal copy for termsS15P1
  ///
  /// In en, this message translates to:
  /// **'If we change these terms in a meaningful way, we will update the version number and “Last updated” date and ask you to agree again when you next open the app.'**
  String get termsS15P1;

  /// Localized legal copy for termsS16Heading
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get termsS16Heading;

  /// Localized legal copy for termsS16P1
  ///
  /// In en, this message translates to:
  /// **'Questions about these terms: {email}.'**
  String termsS16P1(String email);

  /// Status badge label when a budget exceeds its limit
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get budgetStatusOverLimit;

  /// Status badge label when a budget is at 80-99% of its limit
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get budgetStatusNearLimit;

  /// Clarifies that the receipt switch is a reminder flag only
  ///
  /// In en, this message translates to:
  /// **'Reminder mark only. No file is attached.'**
  String get txFormHasAttachmentSubtitle;

  /// Hint text for optional transaction title showing default fallback
  ///
  /// In en, this message translates to:
  /// **'Optional (defaults to {fallback})'**
  String txFormTitleOptionalHint(String fallback);

  /// Default title for a transfer when title is left blank
  ///
  /// In en, this message translates to:
  /// **'Transfer to {account}'**
  String txDefaultTransferTo(String account);

  /// Inline hint shown when Transfer is selected with fewer than two accounts
  ///
  /// In en, this message translates to:
  /// **'Add a second account to record transfers between accounts.'**
  String get txFormTransferNeedTwoAccounts;

  /// Spoken label for a transaction marked with a kept receipt
  ///
  /// In en, this message translates to:
  /// **'receipt kept'**
  String get txTileHasReceipt;

  /// Spoken label for the person associated with a transaction
  ///
  /// In en, this message translates to:
  /// **'with {person}'**
  String txTilePersonA11y(String person);

  /// Spoken label for the place associated with a transaction
  ///
  /// In en, this message translates to:
  /// **'at {place}'**
  String txTilePlaceA11y(String place);

  /// Date header label for yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// Button and sheet title to browse all categories when more than the inline limit exist
  ///
  /// In en, this message translates to:
  /// **'All categories ({count})'**
  String txFormAllCategories(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ms', 'ta', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
    case 'ta':
      return AppLocalizationsTa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
