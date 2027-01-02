// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'Coinpath';

  @override
  String get actionCancel => 'ரத்து';

  @override
  String get actionDelete => 'நீக்கு';

  @override
  String get actionEdit => 'திருத்து';

  @override
  String get actionDuplicate => 'நகலெடு';

  @override
  String get actionSave => 'சேமி';

  @override
  String get actionSaveChanges => 'மாற்றங்களைச் சேமி';

  @override
  String get actionOk => 'சரி';

  @override
  String get actionClose => 'மூடு';

  @override
  String get actionUndo => 'செயல்தவிர்';

  @override
  String get actionFix => 'சரிசெய்';

  @override
  String get actionManage => 'நிர்வகி';

  @override
  String get actionExport => 'ஏற்றுமதி';

  @override
  String get actionWorking => 'செயலாக்கப்படுகிறது…';

  @override
  String get actionSaving => 'சேமிக்கப்படுகிறது';

  @override
  String get actionReset => 'மீட்டமை';

  @override
  String get actionClearAll => 'அனைத்தையும் அழி';

  @override
  String get actionCopy => 'நகலெடு';

  @override
  String get actionAdd => 'சேர்';

  @override
  String get actionDiscard => 'கைவிடு';

  @override
  String get amountHidden => 'தொகை மறைக்கப்பட்டது';

  @override
  String get fieldAmount => 'தொகை';

  @override
  String get makePositive => 'நேர்மறையாக்கு';

  @override
  String get makeNegative => 'எதிர்மறையாக்கு';

  @override
  String clearField(String label) {
    return '$label அழி';
  }

  @override
  String colorSwatchLabel(int index, int total) {
    return 'நிறம் $index / $total';
  }

  @override
  String iconOptionLabel(int index, int total) {
    return 'சின்னம் $index / $total';
  }

  @override
  String get bootstrapErrorTitle => 'உள்ளூர் தரவுத்தளத்தைத் திறக்க முடியவில்லை';

  @override
  String get bootstrapErrorBody =>
      'இந்த சாதனத்திலிருந்து Coinpath உங்கள் தரவை ஏற்ற முடியவில்லை. சேமிப்பக இடத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bootstrapErrorBodyRetry =>
      'உள்ளூர் சேமிப்பகத்தை இன்னும் திறக்க முடியவில்லை. சேமிப்பக இடத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bootstrapRetry => 'மீண்டும் முயற்சி';

  @override
  String get bootstrapRetrying => 'முயற்சிக்கிறது…';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navActivity => 'செயல்பாடு';

  @override
  String get navBudgets => 'பட்ஜெட்';

  @override
  String get navAnalytics => 'ஆய்வு';

  @override
  String get navMore => 'மேலும்';

  @override
  String get newTransactionTooltip => 'புதிய பரிவர்த்தனை';

  @override
  String get widgetActionFailed => 'அந்த விட்ஜெட் செயலை முடிக்க முடியவில்லை.';

  @override
  String get saveFailedNotice =>
      'கடைசி மாற்றத்தைச் சேமிக்க முடியவில்லை. சாதனத்தில் சேமிக்கப்பட்டவை காட்டப்படுகின்றன.';

  @override
  String get languageSettingsTitle => 'மொழி';

  @override
  String settingsLanguageRowSubtitleSystem(String language) {
    return 'சாதன இயல்பு ($language)';
  }

  @override
  String get languageSectionAutomatic => 'தானியங்கி';

  @override
  String get languageSectionLanguages => 'மொழிகள்';

  @override
  String get languageSystemDefault => 'சாதன இயல்பு';

  @override
  String languageSystemDefaultSubtitle(String language) {
    return 'தற்போதைய சாதன மொழி: $language';
  }

  @override
  String get languagePreviewTitle => 'நேரடி முன்னோட்டம்';

  @override
  String get languagePreviewDateLabel => 'மாதிரி தேதி';

  @override
  String get languagePreviewAmountLabel => 'மாதிரி தொகை';

  @override
  String languageCurrencyIndependenceNote(String code, String symbol) {
    return 'காட்சி மொழி நீங்கள் தேர்வு செய்த நாணயத்தை ($code · $symbol) மாற்றாது.';
  }

  @override
  String languageSelectedA11y(String language) {
    return '$language, தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String get languageNameEn => 'ஆங்கிலம்';

  @override
  String get languageNameMs => 'மலாய்';

  @override
  String get languageNameTa => 'தமிழ்';

  @override
  String get languageNameZhHans => 'சீனம் (எளிமையாக்கப்பட்டது)';

  @override
  String get languageNameZhHant => 'சீனம் (பாரம்பரியம்)';

  @override
  String get txTypeExpense => 'செலவு';

  @override
  String get txTypeIncome => 'வருமானம்';

  @override
  String get txTypeTransfer => 'பரிமாற்றம்';

  @override
  String get accountTypeBank => 'வங்கிக் கணக்கு';

  @override
  String get accountTypeCash => 'ரொக்கம்';

  @override
  String get accountTypeCreditCard => 'கடன் அட்டை';

  @override
  String get accountTypeWallet => 'டிஜிட்டல் பணப்பை';

  @override
  String get accountTypeSavings => 'சேமிப்பு';

  @override
  String get accountTypeInvestment => 'முதலீடு';

  @override
  String get accountDefaultCash => 'ரொக்கம்';

  @override
  String get budgetPeriodDaily => 'தினசரி';

  @override
  String get budgetPeriodWeekly => 'வாராந்திரம்';

  @override
  String get budgetPeriodMonthly => 'மாதாந்திரம்';

  @override
  String get budgetPeriodYearly => 'ஆண்டுதோறும்';

  @override
  String get billingCycleMonthly => 'மாதாந்திரம்';

  @override
  String get billingCycleYearly => 'ஆண்டுதோறும்';

  @override
  String get loanTypeLent => 'கொடுத்த கடன் (எனக்கு வரவேண்டியது)';

  @override
  String get loanTypeBorrowed => 'வாங்கிய கடன் (நான் தரவேண்டியது)';

  @override
  String get assetTypeStocks => 'பங்குகள் & ETF';

  @override
  String get assetTypeCrypto => 'கிரிப்டோ நாணயம்';

  @override
  String get assetTypeRealEstate => 'ரியல் எஸ்டேட்';

  @override
  String get assetTypeCashEquivalent => 'நிலை வைப்பு / பத்திரங்கள்';

  @override
  String get assetTypeVehicle => 'வாகனங்கள்';

  @override
  String get assetTypeGold => 'தங்கம் & பொருட்கள்';

  @override
  String get assetTypeOther => 'மற்ற சொத்து';

  @override
  String get catFood => 'உணவு & உணவகம்';

  @override
  String get catGroceries => 'மளிகைப் பொருட்கள்';

  @override
  String get catTransport => 'போக்குவரத்து & எரிபொருள்';

  @override
  String get catShopping => 'ஷாப்பிங்';

  @override
  String get catEntertainment => 'பொழுதுபோக்கு';

  @override
  String get catUtilities => 'பில் & பயன்பாடுகள்';

  @override
  String get catHealth => 'சுகாதாரம் & மருத்துவம்';

  @override
  String get catOther => 'மற்றவை';

  @override
  String get catSalary => 'சம்பளம்';

  @override
  String get catFreelance => 'பகுதிநேர வருமானம்';

  @override
  String get catInvestment => 'ஈவுத்தொகை & வட்டி';

  @override
  String get catOtherIncome => 'மற்ற வருமானம்';

  @override
  String get currencyUsd => 'அமெரிக்க டாலர்';

  @override
  String get currencyEur => 'யூரோ';

  @override
  String get currencyGbp => 'பிரிட்டிஷ் பவுண்ட்';

  @override
  String get currencyInr => 'இந்திய ரூபாய்';

  @override
  String get currencyJpy => 'ஜப்பானிய யென்';

  @override
  String get currencyCad => 'கனடிய டாலர்';

  @override
  String get currencyAud => 'ஆஸ்திரேலிய டாலர்';

  @override
  String get currencySgd => 'சிங்கப்பூர் டாலர்';

  @override
  String get currencyMyr => 'மலேசிய ரிங்கிட்';

  @override
  String get currencyIdr => 'இந்தோனேசிய ரூபியா';

  @override
  String get currencyBrl => 'பிரேசில் ரியல்';

  @override
  String get collectionAccounts => 'கணக்குகள்';

  @override
  String get collectionCategories => 'வகைகள்';

  @override
  String get collectionTransactions => 'பரிவர்த்தனைகள்';

  @override
  String get collectionBudgets => 'பட்ஜெட்கள்';

  @override
  String get collectionGoals => 'இலக்குகள்';

  @override
  String get collectionSubscriptions => 'சந்தாக்கள்';

  @override
  String get collectionLoans => 'கடன்கள்';

  @override
  String get collectionBillSplits => 'பகிர்ந்த பில்கள்';

  @override
  String get collectionAssets => 'சொத்துக்கள்';

  @override
  String get collectionTemplates => 'வார்ப்புருக்கள்';

  @override
  String countAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கணக்குகள்',
      one: '1 கணக்கு',
    );
    return '$_temp0';
  }

  @override
  String countCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வகைகள்',
      one: '1 வகை',
    );
    return '$_temp0';
  }

  @override
  String countTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரிவர்த்தனைகள்',
      one: '1 பரிவர்த்தனை',
    );
    return '$_temp0';
  }

  @override
  String countBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பட்ஜெட்கள்',
      one: '1 பட்ஜெட்',
    );
    return '$_temp0';
  }

  @override
  String countGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count இலக்குகள்',
      one: '1 இலக்கு',
    );
    return '$_temp0';
  }

  @override
  String countSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சந்தாக்கள்',
      one: '1 சந்தா',
    );
    return '$_temp0';
  }

  @override
  String countLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கடன்கள்',
      one: '1 கடன்',
    );
    return '$_temp0';
  }

  @override
  String countBillSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பகிர்ந்த பில்கள்',
      one: '1 பகிர்ந்த பில்',
    );
    return '$_temp0';
  }

  @override
  String countAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சொத்துக்கள்',
      one: '1 சொத்து',
    );
    return '$_temp0';
  }

  @override
  String countTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வார்ப்புருக்கள்',
      one: '1 வார்ப்புரு',
    );
    return '$_temp0';
  }

  @override
  String get homeDisablePrivacy => 'தனியுரிமை பயன்முறையை முடக்கு';

  @override
  String get homeEnablePrivacy => 'தனியுரிமை பயன்முறையை இயக்கு';

  @override
  String get homeBudgetHealth => 'பட்ஜெட் நிலை';

  @override
  String get homeViewAll => 'அனைத்தும்';

  @override
  String get homeRecentTransactions => 'சமீபத்திய பரிவர்த்தனைகள்';

  @override
  String get homeSeeAll => 'அனைத்தும்';

  @override
  String get homeNoTransactions =>
      'இன்னும் பரிவர்த்தனைகள் இல்லை. தொடங்க உங்கள் முதல் செலவு அல்லது வருமானத்தைப் பதிவு செய்யுங்கள்.';

  @override
  String get homeQuickTemplate => 'வார்ப்புரு';

  @override
  String homeLoggedTemplate(String name) {
    return '\"$name\" பதிவு செய்யப்பட்டது';
  }

  @override
  String get homeTemplateLogError =>
      'இந்த வார்ப்புருவைப் பதிவு செய்ய முடியவில்லை.';

  @override
  String homeRolloverLabel(String amount) {
    return 'முன்னெடுப்பு: $amount';
  }

  @override
  String get homeRolloverHiddenA11y => 'முன்னெடுப்பு: தொகை மறைக்கப்பட்டது';

  @override
  String homeBudgetUsedA11y(String name) {
    return '$name பட்ஜெட் பயன்பாடு';
  }

  @override
  String homeSpentLabel(String amount) {
    return 'செலவு: $amount';
  }

  @override
  String get homeSpentHiddenA11y => 'செலவு: தொகை மறைக்கப்பட்டது';

  @override
  String homeLimitLabel(String amount) {
    return 'வரம்பு: $amount';
  }

  @override
  String get homeLimitHiddenA11y => 'வரம்பு: தொகை மறைக்கப்பட்டது';

  @override
  String get homeEstimatedNetWorth => 'மதிப்பிடப்பட்ட நிகர மதிப்பு';

  @override
  String get homeNetWorthFormula => 'சொத்துக்கள் + இருப்பு - கடன்கள்';

  @override
  String get carouselTotalBalance => 'மொத்த இருப்பு';

  @override
  String get carouselAllAccounts => 'அனைத்து கணக்குகளும்';

  @override
  String carouselCardOf(String title, int index, int count) {
    return '$title, அட்டை $index / $count';
  }

  @override
  String get carouselNextCard => 'அடுத்த அட்டை';

  @override
  String get carouselPrevCard => 'முந்தைய அட்டை';

  @override
  String carouselShowTitle(String title) {
    return '$title காட்டு';
  }

  @override
  String carouselExcludedSuffix(int count) {
    return ' ($count விலக்கப்பட்டது)';
  }

  @override
  String get carouselMoneyIn => 'வரவு';

  @override
  String get carouselMoneyOut => 'செலவு';

  @override
  String get carouselNotInTotal => 'மொத்தத்தில் இல்லை';

  @override
  String get carouselNotInTotalTooltip =>
      'இந்தக் கணக்கு மொத்த இருப்பில் சேர்க்கப்படவில்லை';

  @override
  String carouselOpenAccountHint(String name) {
    return '$name செயல்பாடுகளைத் திறக்கும்';
  }

  @override
  String get txTitle => 'செயல்பாடு';

  @override
  String get txAddTooltip => 'பரிவர்த்தனை சேர்';

  @override
  String get txExportTooltip => 'வடிகட்டிய பரிவர்த்தனைகளை CSV ஆக ஏற்றுமதி';

  @override
  String get txExportEmpty => 'ஏற்றுமதி செய்ய பரிவர்த்தனைகள் இல்லை';

  @override
  String get txExportTitle => 'பரிவர்த்தனைகளை ஏற்றுமதி';

  @override
  String get txSearchLabel => 'பரிவர்த்தனைகளைத் தேடு';

  @override
  String get txSearchHint => 'தலைப்பு, குறியீடு, நபர், இடம், வகை...';

  @override
  String get txClearSearch => 'தேடலை அழி';

  @override
  String txRemoveFilterTooltip(String label) {
    return 'வடிகட்டியை நீக்கு: $label';
  }

  @override
  String txResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முடிவுகள்',
      one: '1 முடிவு',
    );
    return '$_temp0';
  }

  @override
  String get txInPrefix => 'வரவு: ';

  @override
  String get txOutPrefix => 'செலவு: ';

  @override
  String get txNoMatchingTitle => 'பொருந்தும் பரிவர்த்தனைகள் இல்லை';

  @override
  String get txNoMatchingSubtitle =>
      'தற்போதைய தேடல் மற்றும் வடிகட்டிகளுக்கு எதுவும் பொருந்தவில்லை.';

  @override
  String get txClearSearchAndFilters => 'தேடல் & வடிகட்டிகளை அழி';

  @override
  String get txEmptyTitle => 'பரிவர்த்தனைகள் இல்லை';

  @override
  String get txEmptySubtitle =>
      'உங்கள் வருமானம், செலவுகள் மற்றும் பரிமாற்றங்கள் இங்கே தோன்றும்.';

  @override
  String get txOpenFilters => 'வடிகட்டிகளைத் திற';

  @override
  String txOpenFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'வடிகட்டிகள், $count செயலில். திறக்கவும்',
      one: 'வடிகட்டிகள், 1 செயலில். திறக்கவும்',
    );
    return '$_temp0';
  }

  @override
  String get txTileAccountFallback => 'கணக்கு';

  @override
  String get txTileCategoryFallback => 'வகை';

  @override
  String get txTileTo => 'இற்கு';

  @override
  String get txTileRecurring => 'தொடர்';

  @override
  String get txTileOpenHint => 'திருத்துவதற்கு பரிவர்த்தனையைத் திறக்கும்';

  @override
  String get sortNewest => 'புதியது முதலில்';

  @override
  String get sortOldest => 'பழையது முதலில்';

  @override
  String get sortHighest => 'அதிக தொகை';

  @override
  String get sortLowest => 'குறைந்த தொகை';

  @override
  String get datePresetAllTime => 'எல்லா நேரமும்';

  @override
  String get datePresetToday => 'இன்று';

  @override
  String get datePresetThisWeek => 'இந்த வாரம்';

  @override
  String get datePresetThisMonth => 'இந்த மாதம்';

  @override
  String get datePresetLastMonth => 'கடந்த மாதம்';

  @override
  String get datePresetLast3Months => 'கடந்த 3 மாதங்கள்';

  @override
  String get datePresetThisYear => 'இந்த ஆண்டு';

  @override
  String get datePresetCustom => 'தனிப்பயன் தேதி';

  @override
  String get filterRecurringChip => 'தொடர்';

  @override
  String get filterAttachmentChip => 'இணைப்புடன்';

  @override
  String get filterTitle => 'வடிகட்டிகள்';

  @override
  String get filterCloseTooltip => 'பயன்படுத்தாமல் மூடு';

  @override
  String get filterSortBy => 'வரிசைப்படுத்து';

  @override
  String get filterType => 'வகை';

  @override
  String get filterTypeHint =>
      'அனைத்து வகைகளையும் காண எதையும் தேர்ந்தெடுக்க வேண்டாம்.';

  @override
  String get filterDate => 'தேதி';

  @override
  String get filterSelectDates => 'தேதிகளைத் தேர்ந்தெடு';

  @override
  String get filterChangeDates => 'தேதிகளை மாற்று';

  @override
  String get filterAmount => 'தொகை';

  @override
  String get filterAmountHint => 'வரம்பின்றி இருக்க காலியாக விடவும்.';

  @override
  String get filterMinimum => 'குறைந்தபட்சம்';

  @override
  String get filterMaximum => 'அதிகபட்சம்';

  @override
  String get filterMinGtMaxError =>
      'குறைந்தபட்சம் அதிகபட்சத்தைவிட அதிகமாக உள்ளது';

  @override
  String get filterAccounts => 'கணக்குகள்';

  @override
  String get filterCategories => 'வகைகள்';

  @override
  String get filterLabels => 'குறியீடுகள்';

  @override
  String get filterPeople => 'நபர்கள்';

  @override
  String get filterPlaces => 'இடங்கள்';

  @override
  String get filterMore => 'மேலும்';

  @override
  String get filterRecurringOnly => 'தொடர் மட்டும்';

  @override
  String get filterRecurringOnlySubtitle =>
      'தொடர்ந்து நடப்பதாகக் குறிக்கப்பட்டவை';

  @override
  String get filterAttachmentOnly => 'இணைப்பு உள்ளவை மட்டும்';

  @override
  String get filterNoMatches => 'இந்த வடிகட்டிகளுக்கு எதுவும் பொருந்தவில்லை.';

  @override
  String filterShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முடிவுகளைக் காட்டு',
      one: '1 முடிவைக் காட்டு',
    );
    return '$_temp0';
  }

  @override
  String get txFormNewTitle => 'புதிய பரிவர்த்தனை';

  @override
  String get txFormEditTitle => 'பரிவர்த்தனையைத் திருத்து';

  @override
  String get txFormDeleteTooltip => 'பரிவர்த்தனையை நீக்கு';

  @override
  String get txFormDeleteTitle => 'பரிவர்த்தனையை நீக்கவா?';

  @override
  String get txFormDeleteMessage =>
      'இது பரிவர்த்தனையை நீக்கி உங்கள் கணக்கு இருப்புகளைப் புதுப்பிக்கும். கீழே உள்ள அறிவிப்பிலிருந்து சிறிது நேரத்திற்கு இதை மீட்கலாம்.';

  @override
  String get txFormDeleted => 'பரிவர்த்தனை நீக்கப்பட்டது';

  @override
  String get txFormDiscardTitle => 'மாற்றங்களைக் கைவிடவா?';

  @override
  String get txFormDiscardMessage => 'சேமிக்காத விவரங்கள் இழக்கப்படும்.';

  @override
  String get txFormTitlePayee => 'தலைப்பு / பெறுநர்';

  @override
  String get txFormTitlePayeeA11y => 'தலைப்பு அல்லது பெறுநர்';

  @override
  String get txFormTitleHint => 'எ.கா. தேநீர், சம்பளம், மளிகை';

  @override
  String get txFormCategory => 'வகை';

  @override
  String get txFormAccount => 'கணக்கு';

  @override
  String get txFormSourceAccount => 'மூல கணக்கு';

  @override
  String get txFormDestAccount => 'இலக்கு கணக்கு';

  @override
  String txFormDateA11y(String date) {
    return 'பரிவர்த்தனை தேதி, $date';
  }

  @override
  String txFormTimeA11y(String time) {
    return 'பரிவர்த்தனை நேரம், $time';
  }

  @override
  String get txFormAdditionalDetails =>
      'கூடுதல் விவரங்கள் (நபர், இடம், குறிப்புகள்)';

  @override
  String get txFormNotes => 'குறிப்புகள்';

  @override
  String get txFormNotesHint => 'விவரம் அல்லது குறிப்புகளைச் சேர்க்கவும்...';

  @override
  String get txFormPerson => 'நபர்';

  @override
  String get txFormPersonHint => 'நபர் (எ.கா. குமார்)';

  @override
  String get txFormPlace => 'இடம்';

  @override
  String get txFormPlaceHint => 'இடம் (எ.கா. விமான நிலையம்)';

  @override
  String get txFormNewTag => 'புதிய குறியீடு';

  @override
  String get txFormAddTagHint => 'குறியீடு சேர் (எ.கா. பணி, பயணம்)';

  @override
  String get txFormAddTagTooltip => 'குறியீடு சேர்';

  @override
  String get txFormHasAttachment => 'ரசீதை வைத்திருக்கிறேன்';

  @override
  String get txFormRapidTitle => 'விரைவு பல-பதிவு பயன்முறை';

  @override
  String get txFormRapidSubtitle =>
      'விரைவாகப் பதிவு செய்ய தேதி, கணக்கு, வகையை வைத்திருக்கும்';

  @override
  String get txFormSaveAsTemplate => 'வார்ப்புருவாகச் சேமி';

  @override
  String get txFormTemplateSaved => 'வார்ப்புரு சேமிக்கப்பட்டது';

  @override
  String get txFormSaveAndAdd => 'சேமித்து மேலும் சேர்';

  @override
  String get txFormSaveTransaction => 'பரிவர்த்தனையைச் சேமி';

  @override
  String get txFormSavedNext => 'சேமிக்கப்பட்டது. அடுத்ததைப் பதிவு செய்யவும்.';

  @override
  String txFormTypeA11y(String type) {
    return '$type பரிவர்த்தனை வகை';
  }

  @override
  String get txErrEnterTitle => 'தலைப்பு / பெறுநரை உள்ளிடவும்';

  @override
  String get txErrInvalidCalc =>
      'செல்லாத கணக்கீடு (பூஜ்ஜியத்தால் வகுப்பதைச் சரிபார்க்கவும்)';

  @override
  String get txErrEnterAmount => '0 ஐ விட அதிகமான தொகையை உள்ளிடவும்';

  @override
  String get txErrSelectAccount => 'ஒரு கணக்கைத் தேர்ந்தெடுக்கவும்';

  @override
  String get txErrSelectDestAccount => 'இலக்கு கணக்கைத் தேர்ந்தெடுக்கவும்';

  @override
  String get txErrSameAccount =>
      'மூலமும் இலக்குக் கணக்கும் வெவ்வேறாக இருக்க வேண்டும்';

  @override
  String get calcNextNumber => 'அடுத்த எண்';

  @override
  String get calcRemoveLast => 'கடைசி படியை நீக்கு';

  @override
  String get calcClearAmount => 'தொகையை அழி';

  @override
  String get calcResultPrefix => 'முடிவு: ';

  @override
  String get calcInvalid => 'செல்லாத கணக்கீடு';

  @override
  String calcCalculationA11y(String expr) {
    return 'கணக்கீடு: $expr';
  }

  @override
  String calcThenOp(String op) {
    return 'பின்னர் $op';
  }

  @override
  String get calcEqualsA11y => 'முடிவைக் கணக்கிடு';

  @override
  String calcAddAmountA11y(int value) {
    return '$value கூட்டு';
  }

  @override
  String get budgetsTitle => 'பட்ஜெட்';

  @override
  String get budgetsAddTooltip => 'பட்ஜெட் சேர்';

  @override
  String get budgetsNewTooltip => 'புதிய பட்ஜெட்';

  @override
  String get budgetsEmptyTitle => 'பட்ஜெட்கள் அமைக்கப்படவில்லை';

  @override
  String get budgetsEmptySubtitle =>
      'செலவுகளைக் கட்டுப்படுத்த பட்ஜெட்டை உருவாக்கவும்.';

  @override
  String get budgetsCreate => 'பட்ஜெட் உருவாக்கு';

  @override
  String get budgetsEditTitle => 'பட்ஜெட்டைத் திருத்து';

  @override
  String get budgetsDeleteTooltip => 'பட்ஜெட்டை நீக்கு';

  @override
  String get budgetsDeleteTitle => 'பட்ஜெட்டை நீக்கவா?';

  @override
  String budgetsDeleteMessage(String name) {
    return '\"$name\" நீக்கப்படும். உங்கள் பரிவர்த்தனைகள் பாதிக்கப்படாது.';
  }

  @override
  String get budgetsDeleted => 'பட்ஜெட் நீக்கப்பட்டது';

  @override
  String get budgetsOverBudget => 'வரம்பை மீறியது';

  @override
  String get budgetsSpent => 'செலவு';

  @override
  String get budgetsRemaining => 'மீதம்';

  @override
  String get budgetsEffectiveLimit => 'நடைமுறை வரம்பு';

  @override
  String budgetsCarriedOver(String amount) {
    return 'முன்னெடுப்பு: $amount';
  }

  @override
  String get budgetsCarriedOverHiddenA11y =>
      'முன்னெடுப்பு: தொகை மறைக்கப்பட்டது';

  @override
  String budgetsOverspentLast(String amount) {
    return 'கடந்த கால அதிக செலவு: $amount';
  }

  @override
  String get budgetsOverspentLastHiddenA11y =>
      'கடந்த கால அதிக செலவு: தொகை மறைக்கப்பட்டது';

  @override
  String get budgetsNameLabel => 'பட்ஜெட் பெயர்';

  @override
  String get budgetsNameHint => 'எ.கா. உணவகம், பொழுதுபோக்கு, மளிகை';

  @override
  String get budgetsLimitLabel => 'செலவு வரம்பு';

  @override
  String get budgetsPeriodLabel => 'பட்ஜெட் கால அளவு';

  @override
  String get budgetsRolloverTitle => 'முன்னெடுப்பை இயக்கு';

  @override
  String get budgetsRolloverSubtitle =>
      'பயன்படுத்தாத தொகையை அடுத்த காலத்திற்குக் கொண்டு செல்லும்';

  @override
  String get budgetsInitialRollover =>
      'தொடக்க முன்னெடுப்பு இருப்பு (+ அல்லது -)';

  @override
  String get budgetsIncludedCategories => 'சேர்க்கப்பட்ட வகைகள்';

  @override
  String get budgetsAllCategoriesHint =>
      'அனைத்து செலவு வகைகளையும் சேர்க்க தேர்ந்தெடுக்க வேண்டாம்';

  @override
  String budgetsOrphanCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'நீக்கப்பட்ட $count வகை வடிகட்டிகள் அழிக்கப்பட்டன.',
      one: 'நீக்கப்பட்ட 1 வகை வடிகட்டி அழிக்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get budgetsErrName => 'பட்ஜெட் பெயரை உள்ளிடவும்';

  @override
  String get budgetsErrLimit => '0 ஐ விட அதிகமான வரம்பை உள்ளிடவும்';

  @override
  String get analyticsTitle => 'பகுப்பாய்வு & அறிக்கைகள்';

  @override
  String get analyticsExportPdfTooltip => 'PDF அறிக்கையை ஏற்றுமதி';

  @override
  String get analyticsCreatingPdf => 'PDF உருவாகிறது';

  @override
  String get analyticsPdfFailed =>
      'PDF உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get analyticsExportPdfTitle => 'PDF அறிக்கை ஏற்றுமதி';

  @override
  String get analyticsPeriodThisMonth => 'இந்த மாதம்';

  @override
  String get analyticsPeriodLast3Months => 'கடந்த 3 மாதங்கள்';

  @override
  String get analyticsPeriodThisYear => 'இந்த ஆண்டு';

  @override
  String get analyticsPeriodAllTime => 'எல்லா நேரமும்';

  @override
  String get analyticsTotalIncome => 'மொத்த வருமானம்';

  @override
  String get analyticsTotalExpense => 'மொத்த செலவு';

  @override
  String get analyticsNetCashFlow => 'நிகர பணப்பாய்வு';

  @override
  String get analyticsTrendTitle => 'வருமானம் மற்றும் செலவு';

  @override
  String get analyticsLegendIn => 'வரவு';

  @override
  String get analyticsLegendOut => 'செலவு';

  @override
  String analyticsTrendA11y(String summary) {
    return 'கடந்த 6 மாதங்களின் வருமானம் மற்றும் செலவு. $summary';
  }

  @override
  String analyticsTrendMonthHidden(String month) {
    return '$month: வருமானம் மறைக்கப்பட்டது, செலவு மறைக்கப்பட்டது';
  }

  @override
  String analyticsTrendMonth(String month, String income, String expense) {
    return '$month: வருமானம் $income, செலவு $expense';
  }

  @override
  String get analyticsSpendingByCategory => 'வகை வாரியான செலவு';

  @override
  String get analyticsNoExpenses => 'இந்தக் காலத்தில் செலவுகள் எதுவும் இல்லை.';

  @override
  String get analyticsPdfBannerTitle => 'நிதி அறிக்கையை ஏற்றுமதி செய்';

  @override
  String get analyticsPdfBannerSubtitle =>
      'கணக்கு இருப்புகள் மற்றும் பரிவர்த்தனைகளுடன் PDF உருவாக்கவும்.';

  @override
  String get moreTitle => 'மேலும் அம்சங்கள்';

  @override
  String get moreAccounts => 'கணக்குகள்';

  @override
  String moreAccountsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வங்கி, ரொக்கம் & அட்டைகள்',
      one: '1 வங்கி, ரொக்கம் & அட்டை',
    );
    return '$_temp0';
  }

  @override
  String get moreCategories => 'வகைகள்';

  @override
  String moreCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தனிப்பயன் வகைகள்',
      one: '1 தனிப்பயன் வகை',
    );
    return '$_temp0';
  }

  @override
  String get moreGoals => 'சேமிப்பு இலக்குகள்';

  @override
  String moreGoalsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சேமிப்பு இலக்குகள்',
      one: '1 சேமிப்பு இலக்கு',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptions => 'சந்தாக்கள் & பில்கள்';

  @override
  String moreSubscriptionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தொடர் சேவைகள்',
      one: '1 தொடர் சேவை',
    );
    return '$_temp0';
  }

  @override
  String get moreTemplates => 'வார்ப்புருக்கள்';

  @override
  String get moreTemplatesEmptySub =>
      'மீண்டும் வரும் பதிவுகளை ஒரே தட்டலில் சேர்க்கவும்';

  @override
  String moreTemplatesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count குறுக்குவழிகள்',
      one: '1 குறுக்குவழி',
    );
    return '$_temp0';
  }

  @override
  String moreTemplatesAttentionSub(int total, int broken) {
    return '$total குறுக்குவழிகள் • $broken சரிசெய்ய வேண்டும்';
  }

  @override
  String get moreLoans => 'கடன்கள்';

  @override
  String moreLoansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செயலில் உள்ள கடன்கள்',
      one: '1 செயலில் உள்ள கடன்',
    );
    return '$_temp0';
  }

  @override
  String get moreBillSplitter => 'பில் பகிர்வு';

  @override
  String moreBillSplitterSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count குழு செலவுகள்',
      one: '1 குழு செலவு',
    );
    return '$_temp0';
  }

  @override
  String get moreAssets => 'சொத்துக்கள் & நிகர மதிப்பு';

  @override
  String moreAssetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சொத்துக்கள்',
      one: '1 சொத்து',
    );
    return '$_temp0';
  }

  @override
  String get moreTags => 'குறியீடுகள், நபர்கள் & இடங்கள்';

  @override
  String moreTagsSub(int tags, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      tags,
      locale: localeName,
      other: '$tags குறியீடுகள்',
      one: '1 குறியீடு',
    );
    String _temp1 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people நபர்கள்',
      one: '1 நபர்',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get moreWidgets => 'முகப்புத் திரை விட்ஜெட்கள்';

  @override
  String get moreSettings => 'அமைப்புகள்';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get settingsSectionAppearance => 'தோற்றம்';

  @override
  String get settingsThemeSystem => 'சாதனம்';

  @override
  String get settingsThemeLight => 'வெளிச்சம்';

  @override
  String get settingsThemeDark => 'இருள்';

  @override
  String get settingsSectionPreferences => 'விருப்பங்கள்';

  @override
  String get settingsPrimaryCurrency => 'முதன்மை நாணயம்';

  @override
  String get settingsPrivacyMode => 'தனியுரிமை பயன்முறை';

  @override
  String get settingsExpenseCapture => 'செலவு கண்டறிதல்';

  @override
  String get settingsExpenseCaptureSub =>
      'கட்டண அறிவிப்புகளிலிருந்து செலவுகளைப் பரிந்துரைக்கும்';

  @override
  String get settingsSectionBackup => 'காப்பு & மீட்பு';

  @override
  String get settingsBackupData => 'தரவைக் காப்பு எடு';

  @override
  String get settingsBackupDataSub =>
      'முழுக் காப்பு (JSON). தரவை மீட்க இதைப் பயன்படுத்தவும்.';

  @override
  String get settingsRestoreData => 'காப்பிலிருந்து மீட்கவும்';

  @override
  String get settingsRestoreDataSub =>
      'JSON காப்பு தரவை மாற்றும். CSV பரிவர்த்தனைகளைச் சேர்க்கும்.';

  @override
  String get settingsExportCsv => 'விரிதாளாக ஏற்றுமதி';

  @override
  String get settingsExportCsvSub =>
      'பரிவர்த்தனைகள் மட்டும் (CSV). முழுக் காப்பு அல்ல.';

  @override
  String get settingsUndoRestore => 'கடைசி மீட்பை / மீட்டமைப்பை செயல்தவிர்';

  @override
  String get settingsUndoRestoreTitle => 'கடைசி மீட்பைச் செயல்தவிர்க்கவா?';

  @override
  String get settingsUndoRestoreMessage =>
      'இது தற்போதைய தரவை முந்தைய தரவால் மாற்றும்.';

  @override
  String get settingsRestoringPrev => 'முந்தைய தரவு மீட்கப்படுகிறது…';

  @override
  String get settingsPrevRestored => 'முந்தைய தரவு மீட்கப்பட்டது.';

  @override
  String get settingsNothingToUndo => 'செயல்தவிர்க்க எதுவும் இல்லை.';

  @override
  String get settingsSectionAbout => 'பற்றி';

  @override
  String get settingsAboutLegal => 'பற்றி & சட்டப்பூர்வம்';

  @override
  String get settingsSectionDanger => 'ஆபத்து மண்டலம்';

  @override
  String get settingsResetAll => 'அனைத்து தரவையும் மீட்டமை';

  @override
  String get settingsResetTitle => 'அனைத்தையும் மீட்டமைக்கவா?';

  @override
  String get settingsResetMessage =>
      'அனைத்து கணக்குகள், பரிவர்த்தனைகள், பட்ஜெட்கள், இலக்குகள் மற்றும் கணக்குப் பதிவுகள் அழிக்கப்படும். கணக்குப் பதிவுகளை உடனே செயல்தவிர்க்கலாம், ஆனால் அறிவிப்பு வரிசையும் அனுமதிக்கப்பட்ட செயலிகளும் உடனடியாக அழிக்கப்படும்.';

  @override
  String get settingsResetConfirm => 'மீட்டமை';

  @override
  String get settingsResetting => 'தரவு மீட்டமைக்கப்படுகிறது…';

  @override
  String get settingsResetFailed =>
      'மீட்டமைக்க முடியவில்லை. எதுவும் அழிக்கப்படவில்லை.';

  @override
  String get settingsResetDone => 'அனைத்து தரவும் மீட்டமைக்கப்பட்டன.';

  @override
  String get settingsPreparingBackup => 'காப்பு தயாராகிறது…';

  @override
  String get settingsBackupFailed =>
      'காப்பு கோப்பைத் தயாரிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get settingsBackupShareTitle => 'தரவைக் காப்பு எடு';

  @override
  String get settingsPreparingCsv => 'விரிதாள் தயாராகிறது…';

  @override
  String get settingsCsvFailed =>
      'விரிதாளைத் தயாரிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get settingsCsvShareTitle => 'விரிதாளாக ஏற்றுமதி';

  @override
  String settingsAndMore(int count) {
    return '…மேலும் $count';
  }

  @override
  String get settingsFileTooLarge =>
      'இறக்குமதி செய்ய கோப்பு மிகப் பெரியது (30 MB மேல்).';

  @override
  String get settingsInvalidFileExt =>
      '.json காப்பு அல்லது .csv விரிதாள் கோப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get settingsReadingFile => 'கோப்பு படிக்கப்படுகிறது…';

  @override
  String get settingsCorruptUtf8 =>
      'இந்த காப்பு கோப்பு சேதமடைந்துள்ளது அல்லது செல்லாத UTF-8 ஆகும்.';

  @override
  String get settingsImportFailed =>
      'இந்தக் கோப்பை இறக்குமதி செய்ய முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get settingsCheckingBackup => 'காப்பு சரிபார்க்கப்படுகிறது…';

  @override
  String settingsRestoreFailed(String error) {
    return 'மீட்பு தோல்வி: $error';
  }

  @override
  String get settingsReplaceAllTitle => 'அனைத்து தரவையும் மாற்றவா?';

  @override
  String get settingsRestoreConfirm => 'மீட்கவும்';

  @override
  String get settingsRestoring => 'தரவு மீட்கப்படுகிறது…';

  @override
  String get settingsRestoreSuccess => 'காப்பு வெற்றிகரமாக மீட்கப்பட்டது.';

  @override
  String get settingsRestoredWithNotes => 'குறிப்புகளுடன் மீட்கப்பட்டது';

  @override
  String get settingsReadingCsv => 'CSV படிக்கப்படுகிறது…';

  @override
  String settingsCsvDupes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் ஏற்கனவே உள்ளதால் தவிர்க்கப்பட்டன.',
      one: '1 வரி ஏற்கனவே உள்ளதால் தவிர்க்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் முதல் கணக்கைப் பயன்படுத்தின.',
      one: '1 வரி முதல் கணக்கைப் பயன்படுத்தியது.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் இயல்பு வகையைப் பயன்படுத்தின.',
      one: '1 வரி இயல்பு வகையைப் பயன்படுத்தியது.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகளுக்கு தேதி இல்லாததால் இன்றைய தேதி இடப்பட்டது.',
      one: '1 வரிக்கு தேதி இல்லாததால் இன்றைய தேதி இடப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvSignInferred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகளுக்கு வகை இல்லை; +/- குறியால் தீர்மானிக்கப்பட்டது.',
      one: '1 வரிக்கு வகை இல்லை; +/- குறியால் தீர்மானிக்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get settingsCsvSignUnavailable =>
      'சில வரிகளுக்கு வகை இல்லை; எனவே அவை செலவுகளாகச் சேர்க்கப்பட்டன.';

  @override
  String get settingsCsvNothingNew => 'இறக்குமதி செய்ய புதியது எதுவுமில்லை.';

  @override
  String get settingsCsvEmpty => 'இறக்குமதி செய்ய பரிவர்த்தனைகள் இல்லை.';

  @override
  String get settingsImportNotes => 'இறக்குமதி குறிப்புகள்';

  @override
  String get settingsImporting => 'இறக்குமதி ஆகிறது…';

  @override
  String get settingsImportSaveFailed =>
      'இறக்குமதி செய்தவற்றைச் சேமிக்க முடியவில்லை. எதுவும் சேர்க்கப்படவில்லை.';

  @override
  String settingsImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரிவர்த்தனைகள் இறக்குமதி செய்யப்பட்டன.',
      one: '1 பரிவர்த்தனை இறக்குமதி செய்யப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get restoreSummaryContains => 'இந்த காப்பில் உள்ளவை:';

  @override
  String restoreSummaryContainsDate(String date) {
    return '$date அன்று எடுக்கப்பட்ட இந்த காப்பில் உள்ளவை:';
  }

  @override
  String get restoreSummaryReplace => 'இது தற்போதைய தரவை மாற்றும்:';

  @override
  String restoreSummaryCarriedOver(String items) {
    return 'இந்தப் பழைய காப்பில் $items இல்லாததால் உங்களுடையவை பாதுகாக்கப்படும்.';
  }

  @override
  String get restoreSummaryUndoNote =>
      'அமைப்புகளில் செயல்தவிர்க்க தற்போதைய தரவு முதலில் சேமிக்கப்படும்.';

  @override
  String get restoreSummaryNothing => 'எதுவுமில்லை';

  @override
  String csvPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரிவர்த்தனைகளை இறக்குமதி செய்யவா?',
      one: '1 பரிவர்த்தனையை இறக்குமதி செய்யவா?',
    );
    return '$_temp0';
  }

  @override
  String get csvTotalExpenses => 'மொத்த செலவுகள்';

  @override
  String get csvTotalIncome => 'மொத்த வருமானம்';

  @override
  String get csvTotalTransfers => 'மொத்த பரிமாற்றங்கள்';

  @override
  String get csvHideAmounts => 'தொகைகளை மறை';

  @override
  String get csvShowAmounts => 'தொகைகளைக் காட்டு';

  @override
  String csvPreviewHiddenA11y(String title) {
    return '$title, தொகை மறைக்கப்பட்டது';
  }

  @override
  String csvSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் தவிர்க்கப்படும்.',
      one: '1 வரி தவிர்க்கப்படும்.',
    );
    return '$_temp0';
  }

  @override
  String csvDupesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நகல்கள் தவிர்க்கப்பட்டன.',
      one: '1 நகல் தவிர்க்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String csvNoDateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் இன்றைய தேதியைப் பெறும்.',
      one: '1 வரி இன்றைய தேதியைப் பெறும்.',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultAccNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் முதல் கணக்கைப் பயன்படுத்தும்.',
      one: '1 வரி முதல் கணக்கைப் பயன்படுத்தும்.',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultCatNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரிகள் இயல்பு வகையைப் பயன்படுத்தும்.',
      one: '1 வரி இயல்பு வகையைப் பயன்படுத்தும்.',
    );
    return '$_temp0';
  }

  @override
  String get csvNoTypeExpense =>
      'வகை இல்லாத வரிகள் செலவுகளாகச் சேர்க்கப்படும்.';

  @override
  String get csvUndoRightAfter => 'உடனேயே செயல்தவிர்க்கலாம்.';

  @override
  String csvImportButton(int count) {
    return '$count இறக்குமதி';
  }

  @override
  String get accountsTitle => 'கணக்குகள்';

  @override
  String get accountsAddTooltip => 'கணக்கு சேர்';

  @override
  String get accountsExcludedBadge => 'விலக்கப்பட்டது';

  @override
  String get accountsDeleteTitle => 'கணக்கை நீக்கவா?';

  @override
  String accountsDeleteMessage(String name) {
    return '\"$name\" நீக்கப்படும். பரிவர்த்தனைகள் உள்ள கணக்குகளை நீக்க முடியாது.';
  }

  @override
  String get accountsDeleted => 'கணக்கு நீக்கப்பட்டது';

  @override
  String get accountsEditTitle => 'கணக்கைத் திருத்து';

  @override
  String get accountsNewTitle => 'புதிய கணக்கு';

  @override
  String get accountsNameLabel => 'கணக்குப் பெயர்';

  @override
  String get accountsNameHint => 'எ.கா. வங்கி, ரொக்கப் பணப்பை';

  @override
  String get accountsErrName => 'கணக்குப் பெயரை உள்ளிடவும்';

  @override
  String get accountsCurrentBalance => 'தற்போதைய இருப்பு';

  @override
  String get accountsInitialBalance => 'தொடக்க இருப்பு';

  @override
  String get accountsTypeLabel => 'கணக்கு வகை';

  @override
  String get accountsColorAccent => 'நிறம்';

  @override
  String get accountsExcludeSwitch => 'மொத்த இருப்பிலிருந்து விலக்கு';

  @override
  String get accountsUpdateButton => 'கணக்கைப் புதுப்பி';

  @override
  String get accountsMinOneRequired => 'குறைந்தது ஒரு கணக்காவது அவசியம்.';

  @override
  String accountsStillInUse(String usage) {
    return 'இந்தக் கணக்கு $usage இல் பயன்படுத்தப்படுகிறது. முதலில் அவற்றை மாற்றவும் அல்லது நீக்கவும்.';
  }

  @override
  String get categoriesTitle => 'வகைகள்';

  @override
  String get categoriesAddTooltip => 'வகை சேர்';

  @override
  String get categoriesEditTitle => 'வகையைத் திருத்து';

  @override
  String get categoriesNewTitle => 'புதிய வகை';

  @override
  String get categoriesNameLabel => 'வகைப் பெயர்';

  @override
  String get categoriesNameHint => 'எ.கா. மளிகை, ஜிம், சம்பளம்';

  @override
  String get categoriesErrName => 'வகைப் பெயரை உள்ளிடவும்';

  @override
  String get categoriesErrDuplicate => 'இந்தப் பெயரில் வகை ஏற்கனவே உள்ளது';

  @override
  String get categoriesSelectIcon => 'சின்னம் தேர்ந்தெடு';

  @override
  String get categoriesColorPalette => 'நிறங்கள்';

  @override
  String get categoriesUpdateButton => 'வகையைப் புதுப்பி';

  @override
  String get categoriesDeleteAction => 'வகையை நீக்கு';

  @override
  String get categoriesDeleteTitle => 'வகையை நீக்கவா?';

  @override
  String categoriesDeleteMessage(String name, String fallback) {
    return '\"$name\" பயன்படுத்தும் பதிவுகள் \"$fallback\" இற்கு மாற்றப்படும்.';
  }

  @override
  String get categoriesCannotDeleteDefault =>
      'இது பொது வகை; இதை நீக்க முடியாது.';

  @override
  String get goalsTitle => 'சேமிப்பு இலக்குகள்';

  @override
  String get goalsNewTooltip => 'புதிய இலக்கு';

  @override
  String get goalsEmptyTitle => 'சேமிப்பு இலக்குகள் இல்லை';

  @override
  String get goalsEmptySubtitle =>
      'அவசர நிதி, பயணம் அல்லது பெரிய வாங்கலுக்கு இலக்கு அமைக்கவும்!';

  @override
  String get goalsCreate => 'இலக்கு உருவாக்கு';

  @override
  String get goalsEditTitle => 'இலக்கைத் திருத்து';

  @override
  String get goalsNewTitle => 'புதிய சேமிப்பு இலக்கு';

  @override
  String get goalsDeleteTooltip => 'இலக்கை நீக்கு';

  @override
  String get goalsDeleteTitle => 'இலக்கை நீக்கவா?';

  @override
  String goalsDeleteMessage(String name) {
    return '\"$name\" நீக்கவா? உடனேயே செயல்தவிர்க்கலாம்.';
  }

  @override
  String goalsDeleted(String name) {
    return '\"$name\" நீக்கப்பட்டது';
  }

  @override
  String goalsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் மீதம்',
      one: '1 நாள் மீதம்',
      zero: 'இன்று இறுதி',
    );
    return '$_temp0';
  }

  @override
  String get goalsPastDue => 'இலக்கு தேதி முடிந்தது';

  @override
  String get goalsEditTooltip => 'இலக்கைத் திருத்து';

  @override
  String goalsSavedA11y(String name) {
    return '$name சேமிப்பு';
  }

  @override
  String get goalsSavedLabel => 'சேமித்தது';

  @override
  String get goalsTargetLabel => 'இலக்கு';

  @override
  String get goalsAddFunds => 'நிதி சேர்';

  @override
  String goalsContributeTitle(String name) {
    return '$name இல் சேர்க்கவும்';
  }

  @override
  String get goalsAmountToAdd => 'சேர்க்கும் தொகை';

  @override
  String get goalsNoteOptional => 'குறிப்பு (விருப்பம்)';

  @override
  String goalsAddedFunds(String amount, String name) {
    return '$name இல் $amount சேர்க்கப்பட்டது.';
  }

  @override
  String get goalsNameLabel => 'இலக்குப் பெயர்';

  @override
  String get goalsNameHint => 'எ.கா. அவசர நிதி, மடிக்கணினி, சுற்றுலா';

  @override
  String get goalsTargetAmount => 'இலக்குத் தொகை';

  @override
  String get goalsCurrentSaved => 'தற்போது சேமித்தது';

  @override
  String get goalsStartingAmount => 'தொடக்கத் தொகை';

  @override
  String get goalsTargetDate => 'இலக்கு தேதி';

  @override
  String goalsTargetDateA11y(String date) {
    return 'இலக்கு தேதி, $date';
  }

  @override
  String get goalsNotesHint => 'குறிப்புகள்...';

  @override
  String get goalsErrName => 'இலக்குப் பெயரை உள்ளிடவும்';

  @override
  String get goalsErrTarget => 'இலக்குத் தொகை 0 ஐ விட அதிகமாக இருக்க வேண்டும்';

  @override
  String get errAmountGtZero => '0 ஐ விட அதிகமான தொகையை உள்ளிடவும்';

  @override
  String get subsTitle => 'சந்தாக்கள் & பில்கள்';

  @override
  String get subsAddTooltip => 'சந்தா சேர்';

  @override
  String get subsMonthlyBurnRate => 'மாதாந்திர செலவு';

  @override
  String subsActiveCount(int count) {
    return '$count செயல்பாட்டில்';
  }

  @override
  String get subsPausedBadge => 'இடைநிறுத்தப்பட்டது';

  @override
  String get subsEmptyTitle => 'சந்தாக்கள் இல்லை';

  @override
  String get subsEmptySubtitle =>
      'Netflix, Spotify, ஜிம் சந்தாக்களை ஒரே இடத்தில் கண்காணிக்கவும்.';

  @override
  String subsDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்களில் செலுத்த வேண்டும்',
      one: 'நாளை செலுத்த வேண்டும்',
      zero: 'இன்று செலுத்த வேண்டும்',
    );
    return '$_temp0';
  }

  @override
  String get subsPaidCycle => 'இந்தக் காலத்திற்குச் செலுத்தப்பட்டது';

  @override
  String get subsNeedsAttention =>
      'கவனம் தேவை: கணக்கு அல்லது வகை இல்லை. சரிசெய்ய தட்டவும்.';

  @override
  String subsActiveA11y(String name) {
    return '$name செயல்பாட்டில்';
  }

  @override
  String get subsPausedTooltip => 'நிறுத்திய சந்தாவைப் பதிவு செய்ய முடியாது';

  @override
  String get subsFixFirstTooltip =>
      'முதலில் கணக்கு அல்லது வகையைச் சரிசெய்யவும்';

  @override
  String get subsLogExpenseTooltip => 'இதை செலவாகப் பதிவு செய்';

  @override
  String get subsLogAgainTitle => 'மீண்டும் பதிவு செய்யவா?';

  @override
  String subsLogAgainMessage(String name) {
    return '\"$name\" இந்தக் காலத்திற்கு ஏற்கனவே பதிவு செய்யப்பட்டுள்ளது. மீண்டும் பதிவு செய்யவா?';
  }

  @override
  String get subsLogAnyway => 'எப்படியும் பதிவு செய்';

  @override
  String get subsLogFailed => 'சந்தா கட்டணத்தைப் பதிவு செய்ய முடியவில்லை.';

  @override
  String subsLoggedNotice(String name) {
    return '$name செலவாகப் பதிவு செய்யப்பட்டது';
  }

  @override
  String get subsDeleteTitle => 'சந்தாவை நீக்கவா?';

  @override
  String subsDeleteMessage(String name) {
    return '\"$name\" கண்காணிப்பு நிறுத்தப்படும்.';
  }

  @override
  String get subsDeleted => 'சந்தா நீக்கப்பட்டது';

  @override
  String get subsEditTitle => 'சந்தாவைத் திருத்து';

  @override
  String get subsNewTitle => 'புதிய சந்தா';

  @override
  String get subsServiceName => 'சேவைப் பெயர்';

  @override
  String get subsServiceHint => 'எ.கா. Netflix, Spotify, ஜிம்';

  @override
  String get subsErrName => 'சேவைப் பெயரை உள்ளிடவும்';

  @override
  String get subsBillingCycle => 'கட்டணக் காலம்';

  @override
  String subsBillingDay(int day) {
    return 'மாதத்தின் கட்டண நாள்: $day';
  }

  @override
  String subsBillingDayA11y(int day) {
    return 'மாதத்தின் $day ஆம் நாள்';
  }

  @override
  String get subsBillingMonth => 'கட்டண மாதம்';

  @override
  String get subsUpdateButton => 'சந்தாவைப் புதுப்பி';

  @override
  String get loansTitle => 'கடன்கள் & பகிர்ந்த பணம்';

  @override
  String loansTabLent(int count) {
    return 'கொடுத்தது ($count)';
  }

  @override
  String loansTabBorrowed(int count) {
    return 'வாங்கியது ($count)';
  }

  @override
  String get loansAddTooltip => 'கடன் சேர்';

  @override
  String get loansTheyOweMe => 'எனக்கு வரவேண்டியது';

  @override
  String get loansIOweThem => 'நான் தரவேண்டியது';

  @override
  String get loansEmptyLentTitle => 'கொடுத்த கடன்கள் இல்லை';

  @override
  String get loansEmptyBorrowedTitle => 'வாங்கிய கடன்கள் இல்லை';

  @override
  String get loansEmptyLentSub =>
      'நண்பர்களுக்குக் கொடுத்த பணத்தைக் கண்காணிக்கவும்.';

  @override
  String get loansEmptyBorrowedSub =>
      'நீங்கள் வாங்கிய பணத்தைக் கண்காணிக்கவும்.';

  @override
  String get loansLogLent => 'கொடுத்த கடனைப் பதிவு';

  @override
  String get loansLogBorrowed => 'வாங்கிய கடனைப் பதிவு';

  @override
  String loansDueDatePrefix(String date) {
    return 'கெடு $date';
  }

  @override
  String get loansSettled => 'தீர்க்கப்பட்டது';

  @override
  String loansRemainingOf(String amount) {
    return 'மொத்தம் $amount இல் மீதம்';
  }

  @override
  String get loansRemainingHiddenA11y => 'மீதத் தொகை மறைக்கப்பட்டது';

  @override
  String loansRepaymentA11y(String name) {
    return '$name திருப்பிச் செலுத்தல்';
  }

  @override
  String get loansDeleteTitle => 'இந்தக் கடனை நீக்கவா?';

  @override
  String loansDeleteMessage(String name) {
    return '$name உடன் உள்ள கடன் பதிவு நீக்கப்படும்.';
  }

  @override
  String get loansDeleted => 'கடன் நீக்கப்பட்டது';

  @override
  String get loansRecordPayment => 'கட்டணம் பதிவு';

  @override
  String get loansNewTitle => 'புதிய கடன்';

  @override
  String get loansSegLent => 'நான் கொடுத்தது';

  @override
  String get loansSegBorrowed => 'நான் வாங்கியது';

  @override
  String get loansContactName => 'தொடர்புப் பெயர்';

  @override
  String get loansContactHint => 'எ.கா. குமார், அம்மா';

  @override
  String get loansErrContact => 'தொடர்புப் பெயரை உள்ளிடவும்';

  @override
  String get loansNotesReason => 'குறிப்பு / காரணம் (விருப்பம்)';

  @override
  String loansDueDateA11y(String date) {
    return 'கெடு தேதி, $date';
  }

  @override
  String get loansSelectDueDate => 'கெடு தேதியைத் தேர்ந்தெடு';

  @override
  String loansDueLabel(String date) {
    return 'கெடு: $date';
  }

  @override
  String loansRecordTitle(String name) {
    return 'கட்டணம் பதிவு ($name)';
  }

  @override
  String get loansPaymentAmount => 'கட்டணத் தொகை';

  @override
  String get loansPaymentNoteHint => 'குறிப்பு (எ.கா. ரொக்கம், வங்கி)';

  @override
  String get loansConfirmPayment => 'கட்டணத்தை உறுதிப்படுத்து';

  @override
  String loansCappedNotice(String amount) {
    return 'பாக்கித் தொகை $amount பதிவு செய்யப்பட்டது.';
  }

  @override
  String get billsTitle => 'பில் பகிர்வு';

  @override
  String get billsNewTooltip => 'புதிய பில் பகிர்வு';

  @override
  String get billsEmptyTitle => 'பகிர்ந்த பில்கள் இல்லை';

  @override
  String get billsEmptySubtitle =>
      'உணவகம், சுற்றுலா மற்றும் குழு செலவுகளைப் பகிரவும்.';

  @override
  String get billsSplitAction => 'பில் பகிர்';

  @override
  String billsSummary(String total, String collected) {
    return 'மொத்தம் $total, வசூலித்தது $collected';
  }

  @override
  String get billsSummaryHiddenA11y =>
      'மொத்தம்: மறைக்கப்பட்டது, வசூலித்தது: மறைக்கப்பட்டது';

  @override
  String get billsDeleteTitle => 'இந்த பில்லை நீக்கவா?';

  @override
  String billsDeleteMessage(String title) {
    return '\"$title\" நீக்கப்படும்.';
  }

  @override
  String get billsDeleted => 'பில் நீக்கப்பட்டது';

  @override
  String billsCollectedA11y(String title) {
    return '$title வசூல்';
  }

  @override
  String get billsParticipantsLabel => 'பங்கேற்பாளர்கள்:';

  @override
  String billsMarkUnpaid(String name) {
    return '$name செலுத்தவில்லை எனக் குறி';
  }

  @override
  String billsMarkPaid(String name) {
    return '$name செலுத்தினார் எனக் குறி';
  }

  @override
  String get billsNewSheetTitle => 'புதிய பில்லைப் பகிர்';

  @override
  String get billsTitleLabel => 'பில் தலைப்பு';

  @override
  String get billsTitleHint => 'எ.கா. இரவு உணவு, பயணம்';

  @override
  String get billsTotalLabel => 'மொத்த பில்';

  @override
  String get billsNamesLabel => 'பங்கேற்பாளர்கள் (கமா பிரிப்பு)';

  @override
  String get billsNamesHint => 'எ.கா. குமார், பிரியா, நான்';

  @override
  String get billsErrTitle => 'பில் தலைப்பை உள்ளிடவும்';

  @override
  String get billsErrNames => 'குறைந்தது ஒரு பங்கேற்பாளரை உள்ளிடவும்';

  @override
  String get billsCreateButton => 'சமமாகப் பகிர்ந்து உருவாக்கு';

  @override
  String get assetsTitle => 'சொத்துக்கள் & நிகர மதிப்பு';

  @override
  String get assetsAddTooltip => 'சொத்து சேர்';

  @override
  String get assetsTotalNetWorth => 'மொத்த நிகர மதிப்பு';

  @override
  String get assetsBankAndCash => 'வங்கி & ரொக்கம்';

  @override
  String get assetsTrackedAssets => 'சொத்துக்கள்';

  @override
  String get assetsMoneyLent => 'கொடுத்த கடன்';

  @override
  String get assetsDebtsOwed => 'கடன் பாக்கி';

  @override
  String get assetsEmptyTitle => 'சொத்துக்கள் இல்லை';

  @override
  String get assetsEmptySubtitle =>
      'முதலீடுகள், நிலம், தங்கம், கிரிப்டோ ஆகியவற்றைக் கண்காணிக்கவும்.';

  @override
  String get assetsAddFirst => 'முதல் சொத்தைச் சேர்';

  @override
  String assetsUpdatedMeta(String type, String date) {
    return '$type, புதுப்பிக்கப்பட்டது $date';
  }

  @override
  String get assetsEditTooltip => 'சொத்தைத் திருத்து';

  @override
  String get assetsDeleteTooltip => 'சொத்தை நீக்கு';

  @override
  String get assetsDeleteTitle => 'சொத்தை நீக்கவா?';

  @override
  String assetsDeleteMessage(String name) {
    return '\"$name\" நிகர மதிப்பிலிருந்து நீக்கப்படும்.';
  }

  @override
  String get assetsDeleted => 'சொத்து நீக்கப்பட்டது';

  @override
  String get assetsEditTitle => 'சொத்தைத் திருத்து';

  @override
  String get assetsNewTitle => 'புதிய சொத்து';

  @override
  String get assetsNameLabel => 'சொத்துப் பெயர்';

  @override
  String get assetsNameHint => 'எ.கா. பங்குகள், பிட்காயின், வீடு';

  @override
  String get assetsErrName => 'சொத்துப் பெயரை உள்ளிடவும்';

  @override
  String get assetsErrValue => '0 ஐ விட அதிக மதிப்பை உள்ளிடவும்';

  @override
  String get assetsCurrentValue => 'தற்போதைய மதிப்பு';

  @override
  String get assetsCategoryLabel => 'சொத்து வகை';

  @override
  String get assetsUpdateButton => 'சொத்தைப் புதுப்பி';

  @override
  String get tagsTitle => 'குறியீடுகள், நபர்கள் & இடங்கள்';

  @override
  String tagsTabLabels(int count) {
    return 'குறியீடுகள் ($count)';
  }

  @override
  String tagsTabPeople(int count) {
    return 'நபர்கள் ($count)';
  }

  @override
  String tagsTabPlaces(int count) {
    return 'இடங்கள் ($count)';
  }

  @override
  String get tagsEmpty =>
      'இன்னும் பதிவுகள் இல்லை. பரிவர்த்தனைகளில் குறியீடுகள், நபர்கள் அல்லது இடங்களைச் சேர்த்தால் இங்கே தோன்றும்.';

  @override
  String tagsTxBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரி',
    );
    return '$_temp0';
  }

  @override
  String get templatesTitle => 'வார்ப்புருக்கள்';

  @override
  String get templatesAddTooltip => 'புதிய வார்ப்புரு உருவாக்கு';

  @override
  String get templatesEmptyTitle => 'வார்ப்புருக்கள் இல்லை';

  @override
  String get templatesEmptySubtitle =>
      'காபி, மதிய உணவு போன்ற தொடர் பதிவுகளை ஒரே தட்டலில் சேர்க்கச் சேமிக்கவும்.';

  @override
  String get templatesCreate => 'வார்ப்புரு உருவாக்கு';

  @override
  String templatesAttentionBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count வார்ப்புருக்களுக்கு கவனம் தேவை. கணக்கு அல்லது வகை நீக்கப்பட்டது.',
      one: '1 வார்ப்புருவுக்கு கவனம் தேவை. கணக்கு அல்லது வகை நீக்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get templatesNoAccount => 'கணக்கு இல்லை';

  @override
  String get templatesNoCategory => 'வகை இல்லை';

  @override
  String templatesNeedsAttentionPrefix(String issue) {
    return 'கவனம் தேவை: $issue';
  }

  @override
  String templatesMoreActions(String name) {
    return '$name கூடுதல் செயல்கள்';
  }

  @override
  String get templatesFixButton => 'இதைச் சரிசெய்';

  @override
  String templatesLogNow(String name) {
    return '\"$name\" இப்போது பதிவு';
  }

  @override
  String templatesDuplicated(String name) {
    return '\"$name\" நகலெடுக்கப்பட்டது';
  }

  @override
  String get templatesDeleteTitle => 'வார்ப்புருவை நீக்கவா?';

  @override
  String templatesDeleteMessage(String name) {
    return '\"$name\" நீக்கப்படும். ஏற்கனவே பதிவு செய்த பரிவர்த்தனைகள் பாதிக்கப்படாது.';
  }

  @override
  String get templatesDeleted => 'வார்ப்புரு நீக்கப்பட்டது';

  @override
  String get templatesEditTitle => 'வார்ப்புருவைத் திருத்து';

  @override
  String get templatesNewTitle => 'புதிய வார்ப்புரு';

  @override
  String get templatesEditorHint =>
      'ஒரே தட்டலில் பதிவு செய்ய வார்ப்புரு விவரங்களை நிரப்பும்.';

  @override
  String templatesIssueBanner(String issues) {
    return 'பயன்படுத்தும் முன் இதைச் சரிசெய்யவும்: $issues';
  }

  @override
  String get templatesNameLabel => 'வார்ப்புரு பெயர்';

  @override
  String get templatesNameHint => 'எ.கா. காலை காபி';

  @override
  String get templatesTypeA11y => 'பரிவர்த்தனை வகை';

  @override
  String get templatesPayeeLabel => 'பெறுநர் அல்லது விளக்கம் (விருப்பம்)';

  @override
  String get templatesPayeeHelper => 'பரிவர்த்தனையில் காட்டப்படும்.';

  @override
  String get templatesNotesLabel => 'குறிப்புகள் (விருப்பம்)';

  @override
  String get templatesSaveChanges => 'மாற்றங்களைச் சேமி';

  @override
  String get templatesSaveButton => 'வார்ப்புருவைச் சேமி';

  @override
  String get templatesSelectorEmpty => 'வார்ப்புருக்கள் எதுவும் இல்லை.';

  @override
  String get templatesSelectorBroken =>
      'கவனம் தேவை. நிர்வகிக்கச் சென்று சரிசெய்க.';

  @override
  String templatesSelectorHiddenA11y(String title) {
    return '$title, தொகை மறைக்கப்பட்டது';
  }

  @override
  String get captureTitle => 'செலவு கண்டறிதல்';

  @override
  String get captureDisclosureTitle => 'கட்டண அறிவிப்புகளைப் படிக்கவா?';

  @override
  String get captureDisclosureBody =>
      'செலவுகளைப் பரிந்துரைக்க, செயலி மூடியிருக்கும் போதும் இந்தத் தொலைபேசியில் வரும் புதிய அறிவிப்புகளை Coinpath படித்து கட்டணங்களைக் கண்டறிகிறது.\n\n• நீங்கள் இயக்கும் செயலிகளிலிருந்து தொகை, வணிகர், செயலி பெயர் மற்றும் நேரம் மட்டுமே உங்கள் சரிபார்ப்புக்காகச் சேமிக்கப்படும்.\n• புதிய கட்டணச் செயலியிலிருந்து முதல் கட்டணம் மட்டுமே நிறுத்தி வைக்கப்படும்; அதைச் சரிபார்த்து அந்தச் செயலியை இயக்கலாமா என முடிவு செய்யலாம்.\n• குறுஞ்செய்தி, SMS மற்றும் மின்னஞ்சல் செயலிகள் புறக்கணிக்கப்படும்.\n• அனைத்தும் இந்தத் தொலைபேசியிலேயே இருக்கும். அறிவிப்பு உரை ஒருபோதும் சேமிக்கப்படவோ வெளியே அனுப்பப்படவோ மாட்டாது.\n\nஎப்போது வேண்டுமானாலும் இதை நிறுத்தலாம்.';

  @override
  String get captureNotNow => 'இப்போது வேண்டாம்';

  @override
  String get captureAgree => 'சம்மதிக்கிறேன்';

  @override
  String get captureNoAccessSettings =>
      'இந்தத் தொலைபேசியில் அறிவிப்பு அணுகல் இல்லை.';

  @override
  String get captureNoAppInfo => 'செயலி தகவல் அமைப்புகளைத் திறக்க முடியவில்லை.';

  @override
  String get captureReconnected => 'மீண்டும் இணைக்கப்பட்டது.';

  @override
  String get captureStillPaused =>
      'இன்னும் நிறுத்தப்பட்டுள்ளது. அறிவிப்பு அணுகலை அணைத்து மீண்டும் இயக்கவும்.';

  @override
  String get captureToggleTitle => 'கட்டண அறிவிப்புகளைப் படி';

  @override
  String get captureToggleSubtitle =>
      'சரிபார்க்க செலவுகளைப் பரிந்துரைக்கும். தானாக எதுவும் சேர்க்கப்படாது.';

  @override
  String get captureNeedAccessMsg =>
      'முடிக்க அறிவிப்பு அணுகலை அனுமதிக்கவும். நிலைமாற்றி மங்கலாக இருந்தால், செயலி தகவல் திறந்து ⋮ தட்டி “கட்டுப்படுத்தப்பட்ட அமைப்புகளை அனுமதி” என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get captureOpenSettings => 'அமைப்புகளைத் திற';

  @override
  String get captureAppInfo => 'செயலி தகவல்';

  @override
  String get capturePausedMsg =>
      'Android இதை இடைநிறுத்தியுள்ளது. மீண்டும் இணை என்பதைத் தட்டவும்; இது தொடர்ந்தால் செயலி தகவலில் பேட்டரியை வரம்பற்றதாக அமைக்கவும்.';

  @override
  String get captureReconnect => 'மீண்டும் இணை';

  @override
  String captureToReviewHeader(int count) {
    return 'சரிபார்க்க ($count)';
  }

  @override
  String get captureAppsHeader => 'கண்டறியும் செயலிகள்';

  @override
  String get captureNoAppsTitle => 'செயலிகள் இல்லை';

  @override
  String get captureNoAppsSubtitle =>
      'வங்கி அல்லது மின்-பணப்பை கட்டண அறிவிப்பு அனுப்பிய பின் இங்கே தோன்றும்.';

  @override
  String get captureMissingTitle => 'கட்டணங்கள் விடுபட்டனவா?';

  @override
  String get captureMissingSubtitle =>
      'சில தொலைபேசிகள் பின்னணியில் செயலிகளை நிறுத்துகின்றன. செயலி தகவலில் பேட்டரியை வரம்பற்றதாக அமைக்கவும். கட்டாய நிறுத்தமும் Coinpath மீண்டும் திறக்கும் வரை கண்டறிதலை நிறுத்தும்.';

  @override
  String captureSavedEnabled(String app) {
    return 'சேமிக்கப்பட்டு $app இயக்கப்பட்டது.';
  }

  @override
  String captureSavedStillOff(String app) {
    return 'சேமிக்கப்பட்டது. $app இன்னும் முடக்கப்பட்டுள்ளது. பதிவு அமைப்புகளில் இயக்கவும்.';
  }

  @override
  String get captureNewApp => 'புதிய செயலி';

  @override
  String get captureMaybeRecorded => 'ஏற்கனவே பதிவாகியிருக்கலாம்';

  @override
  String get captureOtherCurrency => 'வேறு நாணயம்: தொகையை நீங்களே உள்ளிடவும்';

  @override
  String captureDismissTooltip(String title) {
    return '$title தள்ளுபடி';
  }

  @override
  String captureReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'சரிபார்க்க $count கட்டணங்கள்',
      one: 'சரிபார்க்க 1 கட்டணம்',
    );
    return '$_temp0';
  }

  @override
  String get widgetQuickAdd => 'விரைவு சேர்';

  @override
  String get widgetOverview => 'சுருக்கம்';

  @override
  String get widgetBudgets => 'பட்ஜெட்கள்';

  @override
  String get widgetsTitle => 'முகப்புத் திரை விட்ஜெட்கள்';

  @override
  String get widgetsPinFallback =>
      'முகப்புத் திரையை அழுத்திப் பிடித்து விட்ஜெட்களைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get widgetsIosHint =>
      'முகப்புத் திரையை அழுத்திப் பிடித்து + தட்டி Coinpath தேடவும்.';

  @override
  String get widgetsAdded => 'சேர்க்கப்பட்டது';

  @override
  String widgetsAddedA11y(String title) {
    return '$title விட்ஜெட் முகப்புத் திரையில் உள்ளது';
  }

  @override
  String widgetsConfirmingA11y(String title) {
    return '$title விட்ஜெட் உறுதிப்படுத்தப்படுகிறது';
  }

  @override
  String widgetsAddA11y(String title) {
    return '$title விட்ஜெட்டைச் சேர்';
  }

  @override
  String get exportTitleDefault => 'கோப்பை ஏற்றுமதி';

  @override
  String get exportSaveDevice => 'இந்த சாதனத்தில் சேமி';

  @override
  String get exportShare => 'பகிர்';

  @override
  String exportSavedNotice(String fileName) {
    return '$fileName சேமிக்கப்பட்டது';
  }

  @override
  String get exportFailedNotice =>
      'கோப்பை ஏற்றுமதி செய்ய முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get aboutLegalTitle => 'பற்றி & சட்டப்பூர்வம்';

  @override
  String get aboutPrivacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get aboutTermsOfService => 'சேவை விதிமுறைகள்';

  @override
  String get aboutReplayIntro => 'அறிமுகத்தை மீண்டும் பார்';

  @override
  String legalMeta(String date, int version) {
    return 'கடைசி புதுப்பிப்பு $date  ·  பதிப்பு $version';
  }

  @override
  String get legalContactTitle => 'கேள்விகள், தனியுரிமை அல்லது தரவு நீக்கம்';

  @override
  String get legalSendEmail => 'மின்னஞ்சல் அனுப்பு';

  @override
  String get legalCopyEmail => 'மின்னஞ்சல் முகவரியை நகலெடு';

  @override
  String legalNoEmailApp(String email) {
    return 'மின்னஞ்சல் செயலி இல்லை. $email இற்கு எழுதவும்.';
  }

  @override
  String get legalEmailCopied => 'மின்னஞ்சல் நகலெடுக்கப்பட்டது';

  @override
  String get reconsentTitle => 'எங்கள் விதிமுறைகள் புதுப்பிக்கப்பட்டன';

  @override
  String get reconsentBody =>
      'Coinpath ஐத் தொடர்ந்து பயன்படுத்த புதுப்பிக்கப்பட்ட சேவை விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையைப் படிக்கவும். உங்கள் சாதனத்தில் உள்ள பதிவுகள் பாதிக்கப்படாது.';

  @override
  String get reconsentReadTerms => 'சேவை விதிமுறைகளைப் படி';

  @override
  String get reconsentReadPrivacy => 'தனியுரிமைக் கொள்கையைப் படி';

  @override
  String get reconsentAccept => 'ஏற்றுத் தொடரவும்';

  @override
  String get reconsentSaveFailed =>
      'உங்கள் தேர்வைச் சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get onboardingSlide1Title => 'உங்கள் பணம், ஒரே பார்வையில்';

  @override
  String get onboardingSlide1Body =>
      'கணக்குகள், செலவுகள், பட்ஜெட்கள் மற்றும் சேமிப்பு இலக்குகளை உங்கள் மொபைலிலேயே தனிப்பட்ட பதிவேட்டில் கண்காணிக்கலாம்.';

  @override
  String get onboardingSlide1PreviewLabel =>
      'முகப்புத் திரையின் மாதிரி முன்னோட்டம்';

  @override
  String get onboardingSlide2Title => 'நொடிகளில் பதிவு செய்க';

  @override
  String get onboardingSlide2Body =>
      'உள்ளமைக்கப்பட்ட கணிப்பான் பொத்தான்களால் 12.50 + 3.20 போல தொகைகளைக் கூட்டலாம். அடிக்கடி வாங்குவதை வார்ப்புருவாகச் சேமிக்கலாம்.';

  @override
  String get onboardingSlide2PreviewLabel =>
      'கணக்கீடு மற்றும் வார்ப்புருக்களின் மாதிரி முன்னோட்டம்';

  @override
  String get onboardingSlide3Title => 'வடிவமைப்பிலேயே தனியுரிமை';

  @override
  String get onboardingSlide3Body =>
      'இந்த சாதனத்தில் சேமிக்கப்படுகிறது. உங்கள் தொலைபேசியின் காப்புப்பிரதியில் ஒரு நகல் இருக்கலாம்.';

  @override
  String get onboardingSlide3Point1 =>
      'கணக்கு, விளம்பரம் அல்லது கண்காணிப்பு இல்லை.';

  @override
  String get onboardingSlide3Point2 =>
      'கையேடாக பதிவு செய்ய சிறப்பு அனுமதிகள் தேவையில்லை. செலவு பிடிப்பை இயக்கினால் மட்டுமே விருப்பமான அறிவிப்பு அணுகல் பயன்படுத்தப்படும்; Coinpath உங்கள் கேமரா, தொடர்புகள் அல்லது இருப்பிடத்தை ஒருபோதும் கேட்காது.';

  @override
  String get onboardingSlide3Point3 =>
      'நீங்கள் காப்பு எடுக்கவோ ஏற்றுமதி செய்யவோ தேர்வு செய்தால் மட்டுமே தொலைபேசியின் கோப்புத் தேர்வி மூலம் கோப்புகள் சேமிக்கப்படும் அல்லது பகிரப்படும்.';

  @override
  String get onboardingSlide3Point4 =>
      'அமைப்புகளில் எப்போது வேண்டுமானாலும் ஏற்றுமதி அல்லது மீட்டமைக்கலாம்.';

  @override
  String get onboardingSkip => 'தவிர்';

  @override
  String get onboardingNext => 'அடுத்து';

  @override
  String get onboardingDone => 'முடிந்தது';

  @override
  String get onboardingGetStarted => 'தொடங்கவும்';

  @override
  String get onboardingTickToContinue =>
      'தொடர விதிமுறைகள் மற்றும் வயது நிபந்தனையை உறுதிப்படுத்தவும்.';

  @override
  String onboardingPageOf(int index, int count) {
    return 'பக்கம் $index / $count';
  }

  @override
  String get onboardingReplayAgreed =>
      'தற்போதைய விதிமுறைகளுக்கு ஒப்புக்கொண்டீர்கள்.';

  @override
  String onboardingReplayAgreedOn(String date) {
    return '$date அன்று விதிமுறைகளுக்கு ஒப்புக்கொண்டீர்கள்.';
  }

  @override
  String get onboardingSampleBadge => 'மாதிரி';

  @override
  String get onboardingSampleBreakfast => 'காலை உணவு';

  @override
  String get onboardingSampleTrain => 'ரயில்';

  @override
  String get onboardingSampleCoffee => 'காபி';

  @override
  String get onboardingSampleScreen => 'மாதிரி திரை';

  @override
  String get reorderMoveEarlier => 'முன்னால் நகர்த்து';

  @override
  String get reorderMoveLater => 'பின்னால் நகர்த்து';

  @override
  String get calcOpPlus => 'கூட்டல்';

  @override
  String get calcOpMinus => 'கழித்தல்';

  @override
  String get calcOpTimes => 'பெருக்கல்';

  @override
  String get calcOpDividedBy => 'வகுத்தல்';

  @override
  String get templateErrNameEmpty => 'வார்ப்புருவுக்கு ஒரு பெயரிடவும்';

  @override
  String templateErrNameTooLong(int max) {
    return 'பெயர் $max எழுத்துகளுக்குள் இருக்க வேண்டும்';
  }

  @override
  String templateErrNameDuplicate(String name) {
    return '\"$name\" என்ற பெயரில் வார்ப்புரு ஏற்கனவே உள்ளது';
  }

  @override
  String get templateErrAmountTooLarge => 'அந்தத் தொகை மிகப் பெரியது';

  @override
  String get templateErrNoTransfer =>
      'பரிமாற்றங்களை வார்ப்புருவாகச் சேமிக்க முடியாது';

  @override
  String get templateIssuePickAccount => 'ஒரு கணக்கைத் தேர்ந்தெடுக்கவும்';

  @override
  String get templateIssueAccountDeleted =>
      'இந்த வார்ப்புருவின் கணக்கு நீக்கப்பட்டது. வேறொரு கணக்கைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get templateIssuePickCategory => 'ஒரு வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get templateIssueCategoryDeleted =>
      'இந்த வார்ப்புருவின் வகை நீக்கப்பட்டது. வேறொரு வகையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get templateIssuePickIncomeCategory =>
      'வருமான வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get templateIssuePickExpenseCategory =>
      'செலவு வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get subsErrAccountMissing =>
      'இந்தச் சந்தாவின் கணக்கு இனி இல்லை. வேறொரு கணக்கைத் தேர்ந்தெடுக்கத் திருத்தவும்.';

  @override
  String get subsErrCategoryInvalid =>
      'இந்தச் சந்தாவின் வகை இல்லை அல்லது செலவு வகை அல்ல. திருத்தி வேறொன்றைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get subsErrSaveFailed =>
      'சந்தா கட்டணத்தைச் சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get templatesErrNotFound => 'அந்த வார்ப்புரு இனி இல்லை.';

  @override
  String templatesErrNeedsAttention(String name, String issue) {
    return '\"$name\" கவனம் தேவை: $issue';
  }

  @override
  String get templatesErrSaveFailed =>
      'இந்தப் பரிவர்த்தனையைச் சேமிக்க முடியவில்லை; எதுவும் பதிவாகவில்லை.';

  @override
  String get restoreErrInconsistent =>
      'இந்தக் காப்பு முரண்பாடாக உள்ளதால் மீட்க முடியாது. எதுவும் மாற்றப்படவில்லை.';

  @override
  String get restoreErrSaveFailed =>
      'இந்தச் சாதனத்தில் காப்பைச் சேமிக்க முடியவில்லை; எதுவும் மாற்றப்படவில்லை.';

  @override
  String get csvWarnInvoiceList =>
      'இது விலைப்பட்டியல் அல்லது ஆர்டர் பட்டியல் போல் தெரிகிறது. இறக்குமதி செய்யும் முன் கீழே உள்ள வரிகளைச் சரிபார்க்கவும்.';

  @override
  String get csvWarnMissingColumns =>
      'இந்தக் கோப்பில் வகை, கணக்கு அல்லது பிரிவு நெடுவரிசை இல்லை. இவை உங்கள் பரிவர்த்தனைகளா எனச் சரிபார்க்கவும்.';

  @override
  String get pdfReportTitle => 'Coinpath நிதி அறிக்கை';

  @override
  String get pdfAllTimeStatement => 'முழுக்கால நிதி அறிக்கை';

  @override
  String pdfGeneratedOn(String date) {
    return 'உருவாக்கப்பட்டது: $date';
  }

  @override
  String get pdfNetSavings => 'நிகர சேமிப்பு';

  @override
  String get pdfAccountBalances => 'கணக்கு இருப்புகள்';

  @override
  String get pdfColAccountName => 'கணக்குப் பெயர்';

  @override
  String get pdfColCurrentBalance => 'தற்போதைய இருப்பு';

  @override
  String pdfTransactionLedger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'பரிவர்த்தனைப் பதிவேடு ($count பதிவுகள்)',
      one: 'பரிவர்த்தனைப் பதிவேடு (1 பதிவு)',
    );
    return '$_temp0';
  }

  @override
  String get pdfColDescription => 'விவரம்';

  @override
  String consentAgreementText(String terms, String privacy) {
    return '$terms மற்றும் $privacy ஆகியவற்றைப் படித்து ஏற்றுக்கொள்கிறேன்.';
  }

  @override
  String get captureSettingsTitle => 'பதிவு அமைப்புகள்';

  @override
  String get captureDismiss => 'நிராகரி';

  @override
  String captureSaveA11y(String title) {
    return '$title ஐச் சேமி';
  }

  @override
  String captureEditA11y(String title) {
    return '$title ஐத் திருத்து';
  }

  @override
  String get captureReviewAction => 'சரிபார்';

  @override
  String captureReviewA11y(String title) {
    return '$title ஐச் சரிபார்';
  }

  @override
  String get captureEnterAmount => 'தொகையை உள்ளிடு';

  @override
  String get captureChooseCategory => 'வகையைத் தேர்ந்தெடு';

  @override
  String get captureChooseAccount => 'கணக்கைத் தேர்ந்தெடு';

  @override
  String captureSaveReady(int count) {
    return 'தயாரான $count ஐச் சேமி';
  }

  @override
  String captureSavedOne(String title) {
    return '$title சேமிக்கப்பட்டது';
  }

  @override
  String captureSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கட்டணங்கள் சேமிக்கப்பட்டன',
      one: '1 கட்டணம் சேமிக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String captureDismissed(String title) {
    return '$title நிராகரிக்கப்பட்டது';
  }

  @override
  String captureDismissedNewApp(String app) {
    return 'நிராகரிக்கப்பட்டது. $app முடக்கத்திலேயே இருக்கும்; பதிவு அமைப்புகளில் இயக்கவும்.';
  }

  @override
  String get captureAllCaughtUp => 'அனைத்தும் முடிந்தது';

  @override
  String get captureAllCaughtUpBody =>
      'புதிய கட்டண அறிவிப்புகள் இங்கே தோன்றும்.';

  @override
  String get captureLoadFailed => 'பதிவான கட்டணங்களை ஏற்ற முடியவில்லை.';

  @override
  String get captureRetry => 'மீண்டும் முயல்';

  @override
  String get captureTurnOn => 'இயக்கு';

  @override
  String get captureTurnOff => 'முடக்கு';

  @override
  String get captureTurnOffTitle => 'செலவுப் பதிவை முடக்கவா?';

  @override
  String get captureTurnOffBody =>
      'சரிபார்ப்புக்குக் காத்திருக்கும் கட்டணங்களும் ஆப் தேர்வுகளும் நீக்கப்படும்.';

  @override
  String get captureExpiresSoon => 'சரிபார்க்காவிட்டால் விரைவில் நீக்கப்படும்';

  @override
  String get captureQueueFull =>
      'சரிபார்ப்புப் பட்டியல் நிரம்பியது. புதிய கட்டணங்கள் பழையவற்றை மாற்றும்.';

  @override
  String captureAllowFuture(String app) {
    return '$app இன் எதிர்கால கட்டணங்களைப் பதிவு செய்';
  }

  @override
  String get csvImportedItem => 'இறக்குமதி செய்த உருப்படி';

  @override
  String get csvErrNotTextCsv =>
      'இது உரை CSV கோப்பு அல்ல. CSV (UTF-8) ஆக ஏற்றுமதி செய்து மீண்டும் முயலவும்.';

  @override
  String get csvErrUnclosedQuote =>
      'மேற்கோள் குறி மூடப்படாததால் கோப்பு சேதமடைந்துள்ளது. எதுவும் இறக்குமதி செய்யப்படவில்லை.';

  @override
  String csvErrTooManyRows(int rowCount, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'இந்தக் கோப்பில் $rowCount வரிசைகள் உள்ளன; ஒரு முறைக்கு $limit வரிசைகள் மட்டுமே அனுமதி. பிரித்து இறக்குமதி செய்யவும்.',
      one:
          'இந்தக் கோப்பில் $rowCount வரிசைகள் உள்ளன; ஒரு முறைக்கு 1 வரிசை மட்டுமே அனுமதி. பிரித்து இறக்குமதி செய்யவும்.',
    );
    return '$_temp0';
  }

  @override
  String csvErrTooManyRowsOverLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'இந்தக் கோப்பில் $limit வரிசைகளுக்கு மேல் உள்ளன; ஒரு முறைக்கு $limit வரிசைகள் மட்டுமே அனுமதி. பிரித்து இறக்குமதி செய்யவும்.',
      one: 'இந்தக் கோப்பில் 1 வரிசைக்கு மேல் உள்ளது; ஒரு முறைக்கு 1 வரிசை மட்டுமே அனுமதி. பிரித்து இறக்குமதி செய்யவும்.',
    );
    return '$_temp0';
  }

  @override
  String csvErrMissingRequiredColumn(String column) {
    return '$column நெடுவரிசை இல்லை. முதல் வரிசையில் Date, Title, Amount போன்ற தலைப்புகள் இருக்க வேண்டும்.';
  }

  @override
  String get csvErrNoAccounts =>
      'இறக்குமதி செய்ய கணக்குகள் இல்லை. முதலில் ஒரு கணக்கை உருவாக்கவும்.';

  @override
  String csvErrRowExtraValues(int row) {
    return 'வரிசை $row: நெடுவரிசைகளை விட அதிக மதிப்புகள் உள்ளன';
  }

  @override
  String csvErrRowTextTooLongOrTags(int row) {
    return 'வரிசை $row: உரை மிக நீளமானது அல்லது அதிக குறிச்சொற்கள் உள்ளன';
  }

  @override
  String csvErrRowInvalidAmount(int row) {
    return 'வரிசை $row: தொகை இல்லை அல்லது எண்ணாக இல்லை';
  }

  @override
  String csvErrRowAmountTooLarge(int row) {
    return 'வரிசை $row: தொகை மிகப் பெரியதாக உள்ளது';
  }

  @override
  String csvErrRowInvalidDate(int row, String value) {
    return 'வரிசை $row: அடையாளம் காண முடியாத அல்லது தவறான தேதி \"$value\"';
  }

  @override
  String csvErrRowInvalidTransfer(int row) {
    return 'வரிசை $row: பரிமாற்றத்திற்கு வேறொரு, உள்ள சேருமிடக் கணக்கு தேவை';
  }

  @override
  String get backupErrUnexpected =>
      'இந்தக் கோப்பில் எதிர்பாராத அல்லது சேதமடைந்த மதிப்புகள் உள்ளதால் எதுவும் இறக்குமதி செய்யப்படவில்லை.';

  @override
  String get backupErrInvalidJson => 'இந்தக் கோப்பு செல்லுபடியாகும் JSON அல்ல.';

  @override
  String get backupErrNotJsonObject =>
      'எதிர்பாராத கோப்பு அமைப்பு (JSON பொருள் தேவை).';

  @override
  String get backupErrDifferentApp =>
      'இந்தக் காப்பு வேறொரு செயலியால் உருவாக்கப்பட்டது.';

  @override
  String get backupErrInvalidVersion =>
      'இந்தக் கோப்பில் தவறான பதிப்பு எண் உள்ளது.';

  @override
  String backupErrNewerSchema(int version) {
    return 'இந்தக் காப்பு புதிய செயலிப் பதிப்பில் இருந்து வந்தது (schema $version). செயலியைப் புதுப்பித்து மீண்டும் முயலவும்.';
  }

  @override
  String get backupErrNoData =>
      'இந்தக் கோப்பில் Coinpath தரவு எதுவும் கிடைக்கவில்லை.';

  @override
  String backupErrIncomplete(String collections) {
    return 'இந்தக் காப்பு முழுமையடையவில்லை ($collections இல்லை). இது துண்டிக்கப்பட்டிருக்கலாம் அல்லது திருத்தப்பட்டிருக்கலாம்; எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrCollectionNotList(String collection) {
    return '\"$collection\" ஒரு பட்டியலாக இருக்க வேண்டும்.';
  }

  @override
  String backupErrTooManyRecords(int limit) {
    return 'இந்தக் காப்பில் அதிக பதிவுகள் உள்ளன ($limit இக்கும் மேல்); எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrDuplicateId(String collection, String id) {
    return 'இரண்டு $collection ஒரே id (\"$id\") கொண்டுள்ளன; எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrInvalidRecord(int record, String collection, String reason) {
    return '\"$collection\" இல் பதிவு #$record செல்லாது ($reason); எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrDamagedRecord(int record, String collection) {
    return '\"$collection\" இல் பதிவு #$record சேதமடைந்துள்ளது; எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrInvalidHeaderField(String field) {
    return 'இந்தக் காப்பில் உள்ள $field செல்லுபடியாகாது.';
  }

  @override
  String get backupErrNoAccounts =>
      'இந்தக் காப்பில் கணக்குகள் எதுவும் இல்லை. இதை மீட்டால் உங்கள் தரவு முழுவதும் அழிந்துவிடும்; எதுவும் இறக்குமதி செய்யப்படவில்லை.';

  @override
  String get backupErrInvalidCounts =>
      'இந்தக் கோப்பின் பதிவு எண்ணிக்கைகள் செல்லுபடியாகாது.';

  @override
  String backupErrCountMismatch(int expected, String collection, int actual) {
    return 'இந்தக் கோப்பு $expected $collection எனக் குறிப்பிடுகிறது, ஆனால் $actual மட்டுமே உள்ளன. எதுவும் இறக்குமதி செய்யப்படவில்லை.';
  }

  @override
  String backupErrOrphanAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count பரிவர்த்தனைகள் இந்தக் காப்பில் இல்லாத கணக்கைக் குறிக்கின்றன; பாதுகாப்பாக மீட்க முடியாது.',
      one: '1 பரிவர்த்தனை இந்தக் காப்பில் இல்லாத கணக்கைக் குறிக்கிறது; பாதுகாப்பாக மீட்க முடியாது.',
    );
    return '$_temp0';
  }

  @override
  String get backupReasonMissingId => 'id இல்லை';

  @override
  String get backupReasonNestedTooDeeply =>
      'பதிவு மிக ஆழமாக உள்ளமைக்கப்பட்டுள்ளது';

  @override
  String backupReasonOutOfRange(String field) {
    return '$field வரம்பிற்கு வெளியே உள்ளது';
  }

  @override
  String backupReasonTooLong(String field) {
    return '$field மிக நீளமானது';
  }

  @override
  String backupReasonInvalidDate(String field) {
    return '$field செல்லுபடியாகும் தேதி அல்ல';
  }

  @override
  String backupReasonMustBeStringList(String field) {
    return '$field உரைப் பட்டியலாக இருக்க வேண்டும்';
  }

  @override
  String backupReasonMissingOrOutOfRange(String field) {
    return '$field இல்லை அல்லது வரம்பிற்கு வெளியே உள்ளது';
  }

  @override
  String backupReasonMustBeGreaterThanZero(String field) {
    return '$field பூச்சியத்தை விட அதிகமாக இருக்க வேண்டும்';
  }

  @override
  String backupReasonUnknownType(String field, String value) {
    return 'தெரியாத $field வகை \"$value\"';
  }

  @override
  String backupReasonMustBeText(String field) {
    return '$field உரையாக இருக்க வேண்டும்';
  }

  @override
  String get backupReasonCategoryNameMissing => 'பிரிவுப் பெயர் இல்லை';

  @override
  String get backupReasonTransferDestination =>
      'பரிமாற்றத்திற்கு வேறொரு சேருமிடக் கணக்கு தேவை';

  @override
  String backupReasonUnknownBudgetPeriod(String value) {
    return 'தெரியாத பட்ஜெட் காலம் \"$value\"';
  }

  @override
  String backupReasonMustBeList(String field) {
    return '$field பட்டியலாக இருக்க வேண்டும்';
  }

  @override
  String backupReasonMustBeObject(String field) {
    return '$field பொருளாக இருக்க வேண்டும்';
  }

  @override
  String get backupReasonContributionMissingId => 'பங்களிப்பில் id இல்லை';

  @override
  String backupReasonUnknownBillingCycle(String value) {
    return 'தெரியாத கட்டணச் சுழற்சி \"$value\"';
  }

  @override
  String get backupReasonBillingDayRange =>
      'billingDay 1 முதல் 31 வரை இருக்க வேண்டும்';

  @override
  String get backupReasonBillingMonthRange =>
      'billingMonth 1 முதல் 12 வரை இருக்க வேண்டும்';

  @override
  String backupReasonUnknownLoanType(String value) {
    return 'தெரியாத கடன் வகை \"$value\"';
  }

  @override
  String get backupReasonParticipantMissingId => 'பங்கேற்பாளரில் id இல்லை';

  @override
  String get backupReasonParticipantNameText =>
      'பங்கேற்பாளர் பெயர் உரையாக இருக்க வேண்டும்';

  @override
  String backupReasonUnknownAssetType(String value) {
    return 'தெரியாத சொத்து வகை \"$value\"';
  }

  @override
  String backupReasonInvalidTemplateType(String value) {
    return 'தவறான வார்ப்புரு வகை \"$value\"';
  }

  @override
  String backupWarnOrphanCategoryTx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரிவர்த்தனைகள் காப்பில் இல்லாத பிரிவைக் குறிக்கின்றன.',
      one: '1 பரிவர்த்தனை காப்பில் இல்லாத பிரிவைக் குறிக்கிறது.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOrphanCategoryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பட்ஜெட்டுகள் காப்பில் இல்லாத பிரிவை உள்ளடக்கியுள்ளன.',
      one: '1 பட்ஜெட் காப்பில் இல்லாத பிரிவை உள்ளடக்கியுள்ளது.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnInvalidSubRef(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count சந்தாக்கள் காப்பில் இல்லாத கணக்கு அல்லது பிரிவைக் குறிக்கின்றன.',
      one: '1 சந்தா காப்பில் இல்லாத கணக்கு அல்லது பிரிவைக் குறிக்கிறது.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnNegativeTxAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பரிவர்த்தனைகள் எதிர்மறைத் தொகையைக் கொண்டுள்ளன.',
      one: '1 பரிவர்த்தனை எதிர்மறைத் தொகையைக் கொண்டுள்ளது.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOddTxDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count பரிவர்த்தனைகள் 1990க்கு முன் அல்லது 2100க்குப் பின் தேதியைக் கொண்டுள்ளன.',
      one: '1 பரிவர்த்தனை 1990க்கு முன் அல்லது 2100க்குப் பின் தேதியைக் கொண்டுள்ளது.',
    );
    return '$_temp0';
  }

  @override
  String startupUnreadableRecordsSkipped(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'படிக்க முடியாத $count பதிவுகள் ($collection) தவிர்க்கப்பட்டன.',
      one: 'படிக்க முடியாத 1 பதிவு ($collection) தவிர்க்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get legalEmailBodyPrompt =>
      'உங்கள் கேள்வி அல்லது கோரிக்கையை இங்கே விவரிக்கவும்:';

  @override
  String widgetBudgetLeft(String amount) {
    return '$amount மீதி';
  }

  @override
  String widgetBudgetOver(String amount) {
    return '$amount அதிகம்';
  }

  @override
  String get widgetExpense => 'செலவு';

  @override
  String get widgetIncome => 'வருமானம்';

  @override
  String get widgetTransfer => 'பரிமாற்றம்';

  @override
  String get widgetTemplates => 'வார்ப்புருக்கள்';

  @override
  String get widgetTotalBalance => 'மொத்த இருப்பு';

  @override
  String get widgetBudgetsTitle => 'பட்ஜெட்டுகள்';

  @override
  String get widgetBudgetNear => 'வரம்பை நெருங்குகிறது';

  @override
  String get widgetBudgetOverChip => 'அதிகம்';

  @override
  String get widgetNoBudgets => 'பட்ஜெட் இல்லை. உருவாக்கத் தட்டவும்.';

  @override
  String get widgetOpenToLoad => 'தரவை ஏற்ற Coinpath ஐத் திறக்கவும்';

  @override
  String get widgetNewMonth =>
      'புதிய மாதம் · புதுப்பிக்க Coinpath ஐத் திறக்கவும்';

  @override
  String get widgetNewPeriod => 'புதிய காலம் · புதுப்பிக்கத் தட்டவும்';

  @override
  String widgetBudgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பட்ஜெட்டுகள்',
      one: '1 பட்ஜெட்',
    );
    return '$_temp0';
  }

  @override
  String widgetMoreBudgets(int count) {
    return '+$count மேலும்';
  }

  @override
  String widgetIncomeMonth(String month) {
    return 'வருமானம் · $month';
  }

  @override
  String widgetSpentMonth(String month) {
    return 'செலவு · $month';
  }

  @override
  String widgetNetMonth(String month) {
    return 'நிகரம் · $month';
  }

  @override
  String widgetNextBillLine(String name, String when, String amount) {
    return 'அடுத்த பில் · $name · $when · $amount';
  }

  @override
  String get widgetRelativeToday => 'இன்று';

  @override
  String get widgetRelativeTomorrow => 'நாளை';

  @override
  String widgetRelativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்களில்',
      one: '1 நாளில்',
    );
    return '$_temp0';
  }

  @override
  String templateCopySuffix(String name) {
    return '$name நகல்';
  }

  @override
  String templateCopySuffixNumbered(String name, int number) {
    return '$name நகல் $number';
  }

  @override
  String get billsSelfWord => 'நான்';

  @override
  String get aboutOpenSourceLicenses => 'திறந்த மூல உரிமங்கள்';

  @override
  String get commonLoading => 'ஏற்றுகிறது';

  @override
  String get licensesTitle => 'திறந்த மூல உரிமங்கள்';

  @override
  String get licensesLoadError => 'திறந்த மூல உரிமங்களை ஏற்ற முடியவில்லை.';

  @override
  String get licensesOtherGroup => 'மற்றவை';

  @override
  String get consentAgeConfirm =>
      'எனக்கு குறைந்தது 13 வயது (அல்லது எனது நாட்டில் தேவையான குறைந்தபட்ச வயது) என்பதை உறுதிப்படுத்துகிறேன்.';

  @override
  String get privacyTitle => 'தனியுரிமைக் கொள்கை';

  @override
  String get privacySummary =>
      'Coinpath என்பது உங்கள் சாதனத்திலேயே முழுமையாக இயங்கும் தனிப்பட்ட நிதி கண்காணிப்புச் செயலியாகும். இதை மலேசியாவைச் சேர்ந்த தனிப்பட்ட டெவலப்பர் (“நாங்கள்”, “எங்கள்”, “எங்களுக்கு”) உருவாக்கிப் பராமரிக்கிறார். இதற்காக நாங்கள் சேவையகங்களை இயக்குவதில்லை, உங்கள் தரவைச் சேகரிப்பதில்லை; கணக்குகள், விளம்பரங்கள் அல்லது பகுப்பாய்வு எதுவும் இல்லை.';

  @override
  String get privacyS1Heading => 'நாங்கள் யார்';

  @override
  String privacyS1P1(String email) {
    return 'Coinpath மலேசியாவைச் சேர்ந்த தனிப்பட்ட டெவலப்பரால் (“நாங்கள்”, “எங்கள்”, “எங்களுக்கு”) உருவாக்கப்பட்டுப் பராமரிக்கப்படுகிறது. எங்களை $email என்ற முகவரியில் தொடர்பு கொள்ளலாம்.';
  }

  @override
  String get privacyS2Heading => 'Coinpath சேமிக்கும் தகவல்கள்';

  @override
  String get privacyS2P1 =>
      'நீங்கள் உள்ளிடும் அனைத்தும் உங்கள் சாதனத்தில் உள்ள செயலியின் தனிப்பட்ட சேமிப்பகத்தின் தரவுத்தளத்திலேயே இருக்கும். இதில் அடங்குபவை:';

  @override
  String get privacyS2B1 =>
      'கணக்குகள், இருப்புகள், பரிவர்த்தனைகள், வகைகள், குறிச்சொற்கள், பரிவர்த்தனைகளுடன் இணைக்கப்படும் நபர்கள் மற்றும் இடங்கள், மற்றும் குறிப்புகள்.';

  @override
  String get privacyS2B2 =>
      'பட்ஜெட்டுகள், சேமிப்பு இலக்குகள், சந்தாக்கள் மற்றும் பில்கள், கடன்கள் மற்றும் நிலுவைகள், பில் பிரிப்புகள், சொத்துக்கள் மற்றும் விரைவு-சேர் வார்ப்புருக்கள்.';

  @override
  String get privacyS2B3 =>
      'உங்கள் விருப்பத்தேர்வுகள்: நாணயம், தீம் மற்றும் தனியுரிமைப் பயன்முறை.';

  @override
  String get privacyS2B4 =>
      'நீங்கள் இயக்கினால், அறிவிப்புகளிலிருந்து பதிவு செய்யப்படும் கொடுப்பனவுகள்: தொகை, நாணயம், வணிகர், செயலிப் பெயர் மற்றும் நேரம், அத்துடன் கொடுப்பனவு அறிவிப்புகளை அனுப்பும் செயலிகளின் பெயர்கள்.';

  @override
  String get privacyS2B5 =>
      'இந்த ஆவணங்களை நீங்கள் ஏற்றுக்கொண்டதற்கான பதிவு: பதிப்பு, தேதி மற்றும் நேரம், குறைந்தபட்ச வயதுத் தேவையைப் பூர்த்தி செய்கிறீர்கள் என்ற உறுதிப்படுத்தல் (அந்த ஆம் என்பது மட்டுமே; ஒருபோதும் உங்கள் வயது அல்லது பிறந்த தேதி அல்ல), மற்றும் அறிமுகம் முடிந்தது என்ற தகவல்.';

  @override
  String get privacyS3Heading =>
      'அறிவிப்புகளைப் படித்தல் (விருப்பத்திற்குரியது, Android)';

  @override
  String get privacyS3P1 =>
      'நீங்கள் அதை இயக்கி, திரையில் உள்ள விளக்கத்திற்கு ஒப்புக்கொண்டு, உங்கள் தொலைபேசியின் அமைப்புகளில் அறிவிப்பு அணுகலை அனுமதிக்கும் வரை செலவுப் பதிவு முடக்கப்பட்டிருக்கும். அதன் பிறகு, செயலி மூடப்பட்டிருக்கும்போதும் கொடுப்பனவுகளைக் கண்டறிய Coinpath உங்கள் சாதனத்தில் புதிய அறிவிப்புகளைப் படிக்கிறது. செய்தி, SMS மற்றும் மின்னஞ்சல் செயலிகளை இது புறக்கணிக்கிறது.';

  @override
  String get privacyS3P2 =>
      'நீங்கள் இயக்கும் செயலிகளுக்கு, நீங்கள் மதிப்பாய்வு செய்வதற்காக மேலே பட்டியலிடப்பட்ட புலங்களை இது வைத்திருக்கும்; புதிதாகக் கண்டறியப்பட்ட கொடுப்பனவுச் செயலிக்கு, அதை இயக்கலாமா வேண்டாமா என நீங்கள் முடிவு செய்ய முதல் கொடுப்பனவை மட்டுமே வைத்திருக்கும். அறிவிப்பு உரை ஒருபோதும் சேமிக்கப்படாது, எதுவும் உங்கள் சாதனத்தை விட்டு வெளியே அனுப்பப்படாது. பதிவு செய்யப்பட்டவை சாதன காப்புப்பிரதிகளிலிருந்து விலக்கப்படும், நீங்கள் மதிப்பாய்வு செய்த பிறகு அல்லது 30 நாட்களுக்குப் பிறகு அகற்றப்படும், மற்றும் அம்சத்தை முடக்கும்போது அனைத்தும் நீக்கப்படும் (அது இயங்கியிருக்கும்போது படிக்க முடியாத விவரங்களுடன் கூடிய குறியிடப்பட்ட நகல் சரிபார்ப்பு சுமார் ஒரு நாள் இருக்கலாம்). உங்கள் தொலைபேசி அமைப்புகளிலும் அணுகலை நீக்கலாம்.';

  @override
  String get privacyS4Heading => 'நாங்கள் சேகரிக்காதவை';

  @override
  String get privacyS4P1 =>
      'மேலே உள்ள எந்தத் தகவலையும் நாங்கள் பெறுவதில்லை. Coinpath இல் கணக்கு அமைப்பு, சேவையகங்கள், விளம்பரம், பகுப்பாய்வு அல்லது செயலிழப்பு அறிக்கையிடல் எதுவும் இல்லை. பதிப்பு 1.0.0 இன் படி, செயலி இணைய அணுகலையே கோராததால், உங்கள் தரவைத் தானாக எங்கும் அனுப்ப முடியாது.';

  @override
  String get privacyS4P2 =>
      'Coinpath உங்கள் இருப்பிடம், தொடர்புகள், கேமரா, மைக்ரோஃபோன், புகைப்படங்கள் அல்லது விளம்பர அடையாளங்காட்டியை அணுகாது.';

  @override
  String get privacyS5Heading => 'அனுமதிகள்';

  @override
  String get privacyS5P1 =>
      'மேலே விவரிக்கப்பட்ட விருப்ப செலவுப் பதிவுக்காக அறிவிப்பு அணுகல் மட்டுமே Coinpath கேட்கக்கூடிய சிறப்பு அணுகலாகும். காப்புப்பிரதி எடுக்க, மீட்டமைக்க, ஏற்றுமதி செய்ய அல்லது அறிக்கையைப் பகிர நீங்கள் தேர்வு செய்யும்போது, உங்கள் தொலைபேசியின் சொந்தக் கோப்புத் தேர்வி, சேமிப்புத் திரை, பகிர்வுத் தாள் அல்லது அச்சு உரையாடல் திறக்கும். நீங்கள் கேட்கும்போது மட்டுமே, நீங்கள் தேர்ந்தெடுக்கும் கோப்பைப் படிக்கவோ நீங்கள் தேர்ந்தெடுக்கும் இடத்தில் எழுதவோ Coinpath செய்யும்.';

  @override
  String get privacyS6Heading =>
      'காப்புப்பிரதிகள், ஏற்றுமதிகள் மற்றும் பகிர்வு';

  @override
  String get privacyS6P1 =>
      'காப்புப்பிரதி (JSON), விரிதாள் (CSV) மற்றும் PDF அறிக்கை கோப்புகளில் உங்கள் நிதித் தகவல்கள் படிக்கக்கூடிய வடிவில் இருக்கும்; அவை Coinpath ஆல் குறியாக்கம் செய்யப்படவில்லை. அவற்றை வேறு செயலி அல்லது சேவையுடன் சேமிக்கும்போதோ பகிரும்போதோ, அவை Coinpath இன் கட்டுப்பாட்டிலிருந்து வெளியேறி அந்தச் செயலி அல்லது சேவையின் தனியுரிமைக் கொள்கைக்கு உட்படும். இந்தக் கோப்புகளைப் பாதுகாப்பான இடத்தில் வைத்திருங்கள்.';

  @override
  String get privacyS6P2 =>
      'உங்கள் சாதன அமைப்புகளைப் பொறுத்து, உங்கள் தொலைபேசியின் இயக்க முறைமையும் செயலித் தரவைக் காப்புப்பிரதி எடுக்கலாம் (எ.கா., Google அல்லது Apple சாதன காப்புப்பிரதி மூலம்). அது உங்களாலும் உங்கள் சாதன வழங்குநராலும் நிர்வகிக்கப்படுகிறது, எங்களால் அல்ல.';

  @override
  String get privacyS7Heading => 'உங்கள் தரவை வைத்திருத்தல் மற்றும் நீக்குதல்';

  @override
  String get privacyS7P1 =>
      'நீங்கள் அகற்றும் வரை உங்கள் தரவு உங்கள் சாதனத்திலேயே இருக்கும். நாங்கள் அதை ஒருபோதும் பெறுவதில்லை என்பதால், எங்கள் தரப்பில் அணுக, திருப்பித் தர அல்லது நீக்க எந்த நகலும் எங்களிடம் இல்லை.';

  @override
  String get privacyS7B1 =>
      'அமைப்புகள் > அனைத்துத் தரவையும் மீட்டமை என்பது உங்கள் பதிவுகளை அழிக்கும். பாதுகாப்பிற்காக, மீட்டமைப்பைச் செயல்தவிர்க்க உங்கள் சாதனத்தில் ஒரு நகலை வைத்திருக்கும்.';

  @override
  String get privacyS7B2 =>
      'அந்த நகல் உட்பட அனைத்தையும் அகற்ற, Coinpath ஐ நிறுவல் நீக்கவும் அல்லது உங்கள் சாதன அமைப்புகளில் அதன் சேமிப்பகத்தை அழிக்கவும்.';

  @override
  String get privacyS7B3 =>
      'தனிப்பட்ட பதிவுகளை எப்போது வேண்டுமானாலும் செயலியின் உள்ளே திருத்தலாம் அல்லது நீக்கலாம்.';

  @override
  String get privacyS8Heading => 'உங்கள் தேர்வுகள்';

  @override
  String privacyS8P1(String email) {
    return 'நீங்கள் உங்கள் பதிவுகளைச் செயலியில் பார்க்கவும் திருத்தவும், ஏற்றுமதி செய்யவும் (எனது தரவைக் காப்புப்பிரதி எடு, விரிதாளாக ஏற்றுமதி, நிதி அறிக்கை), மேலே விவரிக்கப்பட்டபடி நீக்கவும் முடியும். உங்கள் தரவு குறித்துக் கேள்வி அல்லது கோரிக்கை இருந்தால் $email என்ற முகவரிக்கு மின்னஞ்சல் அனுப்பவும்.';
  }

  @override
  String get privacyS9Heading => 'பாதுகாப்பு';

  @override
  String get privacyS9P1 =>
      'உங்கள் தரவு செயலியின் தனிப்பட்ட சேமிப்பகத்தில் வைக்கப்பட்டு, உங்கள் சாதனத்தின் இயக்க முறைமையால் பாதுகாக்கப்படுகிறது. Coinpath தனது சொந்த குறியாக்கத்தையோ பூட்டையோ சேர்க்காததால், உங்கள் சாதனத்தில் திரைப் பூட்டைப் பயன்படுத்தி, நீங்கள் உருவாக்கும் எந்தக் காப்புப்பிரதி கோப்புகளையும் பாதுகாக்கவும்.';

  @override
  String get privacyS10Heading => 'குழந்தைகள்';

  @override
  String get privacyS10P1 =>
      'Coinpath குறைந்தது 13 வயது (அல்லது உங்கள் நாட்டில் தேவையான குறைந்தபட்ச வயது) உள்ள பயனர்களுக்கானது; நாங்கள் யாருடைய தகவலையும் தெரிந்தே சேகரிப்பதில்லை. அமைப்பின் போது இதை உறுதிப்படுத்துமாறு செயலி உங்களிடம் கேட்கிறது. அந்த உறுதிப்படுத்தல் சுய அறிவிப்பு மற்றும் சரிபார்க்கப்படுவதில்லை; அந்த ஆம் என்பதை மட்டுமே செயலி வைத்திருக்கும், ஒருபோதும் உங்கள் வயது அல்லது பிறந்த தேதியை அல்ல.';

  @override
  String get privacyS11Heading => 'இந்தக் கொள்கையில் மாற்றங்கள்';

  @override
  String get privacyS11P1 =>
      'உங்கள் தனியுரிமையைப் பாதிக்கும் வகையில் Coinpath மாறினால் (எ.கா., கிளவுட் ஒத்திசைவு அல்லது பகுப்பாய்வைச் சேர்த்தால்), நாங்கள் முதலில் இந்தக் கொள்கையைப் புதுப்பித்து அடுத்த முறை செயலியைத் திறக்கும்போது மீண்டும் உங்கள் ஒப்புதலைக் கேட்போம். மேலே உள்ள பதிப்பு எண்ணும் “கடைசியாகப் புதுப்பிக்கப்பட்டது” தேதியும் எந்த உரை பொருந்தும் என்பதைக் காட்டுகின்றன.';

  @override
  String get privacyS12Heading => 'தொடர்புக்கு';

  @override
  String privacyS12P1(String email) {
    return 'கேள்விகள், தனியுரிமைக் கோரிக்கைகள் அல்லது கவலைகள்: $email.';
  }

  @override
  String get termsTitle => 'சேவை விதிமுறைகள்';

  @override
  String get termsSummary =>
      'இந்த விதிமுறைகள் செயலியைப் பயன்படுத்துவதற்கான உங்களுக்கும் Coinpath டெவலப்பருக்கும் (“நாங்கள்”, “எங்கள்”, “எங்களுக்கு”) இடையேயான ஒப்பந்தமாகும். சுருக்கமாக: Coinpath ஒரு பதிவேடு பராமரிப்புக் கருவி; உங்கள் தரவு உங்களுடையது மற்றும் உங்கள் சாதனத்திலேயே இருக்கும்; அதைக் காப்புப்பிரதி எடுப்பது உங்கள் பொறுப்பு.';

  @override
  String get termsS1Heading => 'ஒப்பந்தம்';

  @override
  String get termsS1P1 =>
      'செயலியில் உள்ள ஒப்புதல் பெட்டியைத் தேர்ந்தெடுத்து Coinpath ஐப் பயன்படுத்துவதன் மூலம், இந்தச் சேவை விதிமுறைகளையும் தனியுரிமைக் கொள்கையையும் நீங்கள் ஏற்றுக்கொள்கிறீர்கள். நீங்கள் ஏற்காவிட்டால், தயவுசெய்து செயலியைப் பயன்படுத்த வேண்டாம்.';

  @override
  String get termsS2Heading => 'Coinpath என்றால் என்ன';

  @override
  String get termsS2P1 =>
      'Coinpath என்பது கணக்குகள், வருமானம், செலவுகள், பட்ஜெட்டுகள், இலக்குகள், சந்தாக்கள், கடன்கள், சொத்துக்கள் மற்றும் பகிரப்பட்ட பில்களைப் பதிவு செய்வதற்கான தனிப்பட்ட நிதி கண்காணிப்புச் செயலியாகும். இது ஒரு வங்கி அல்ல, உங்கள் வங்கியுடன் இணையாது, பணத்தை நகர்த்தவோ வைத்திருக்கவோ செய்யாது.';

  @override
  String get termsS3Heading => 'நிதி ஆலோசனை அல்ல';

  @override
  String get termsS3P1 =>
      'மொத்தங்கள், இருப்புகள், பட்ஜெட்டுகள், பகுப்பாய்வு, நிகர மதிப்பு மற்றும் அறிக்கைகள் நீங்கள் உள்ளிடுவதிலிருந்து கணக்கிடப்பட்டுத் தகவலுக்காக மட்டுமே வழங்கப்படுகின்றன. இவை நிதி, வரி, முதலீடு அல்லது சட்ட ஆலோசனை அல்ல. முக்கியமான எண்களை நம்புவதற்கு முன் உங்கள் அதிகாரப்பூர்வ அறிக்கைகளுடன் சரிபார்க்கவும்.';

  @override
  String get termsS4Heading => 'உங்கள் தரவு';

  @override
  String get termsS4P1 =>
      'நீங்கள் உள்ளிடும் தகவல்களுக்கு நீங்களே உரிமையாளர். நாங்கள் அதைப் பெறுவதில்லை, அணுகுவதில்லை அல்லது அதன் மீது எந்த உரிமையையும் கோருவதில்லை. நீங்கள் பதிவு செய்யும் தகவல்களின் துல்லியத்திற்கு நீங்களே பொறுப்பு.';

  @override
  String get termsS5Heading => 'காப்புப்பிரதிகள் மற்றும் தரவு இழப்பு';

  @override
  String get termsS5P1 =>
      'உங்கள் தரவு உங்கள் சாதனத்தில் மட்டுமே உள்ளது. செயலியை நிறுவல் நீக்கினாலோ, தரவை மீட்டமைத்தாலோ, சாதனத்தை இழந்தாலோ அல்லது மாற்றினாலோ, அல்லது சாதன சேமிப்பகம் செயலிழந்தாலோ அது இழக்கப்படலாம். \"எனது தரவைக் காப்புப்பிரதி எடு\" என்பதைத் தொடர்ந்து பயன்படுத்தி, கோப்பைப் பாதுகாப்பான இடத்தில் வைத்திருங்கள்.';

  @override
  String get termsS5P2 =>
      'காப்புப்பிரதியை மீட்டமைப்பது செயலியில் தற்போதுள்ள தரவை மாற்றியமைக்கும். சமீபத்திய மீட்டமைப்பு அல்லது மீட்டமைப்பைச் செயல்தவிர்க்க Coinpath சாதனத்தில் ஒரு நகலை வைத்திருக்கிறது; ஆனால் அது ஒரு வசதி மட்டுமே, உத்தரவாதமான காப்புப்பிரதி அல்ல.';

  @override
  String get termsS6Heading => 'ஏற்றுக்கொள்ளக்கூடிய பயன்பாடு';

  @override
  String get termsS6P1 =>
      'Coinpath ஐச் சட்டப்பூர்வமாகவும் அதன் நோக்கத்திற்காகவும் பயன்படுத்தவும். இந்தத் தடையை மீறியும் சட்டம் அனுமதிக்கும் இடங்களைத் தவிர, செயலியில் தலையிட, இடையூறு செய்ய, நகலெடுக்க, மாற்ற அல்லது தலைகீழ் பொறியியல் செய்ய முயற்சிக்க வேண்டாம். ஏற்றுமதி செய்யப்பட்ட அறிக்கைகளை அதிகாரப்பூர்வ நிதி அறிக்கைகளாகத் தவறாகச் சித்தரிக்க வேண்டாம்.';

  @override
  String get termsS7Heading => 'உரிமம் மற்றும் உரிமை';

  @override
  String get termsS7P1 =>
      'உங்கள் சொந்த சாதனங்களில் Coinpath ஐ நிறுவிப் பயன்படுத்த தனிப்பட்ட, பிரத்தியேகமற்ற, மாற்ற முடியாத, ரத்து செய்யக்கூடிய உரிமத்தை நாங்கள் உங்களுக்கு வழங்குகிறோம். செயலி, அதன் பெயர் மற்றும் அதன் சின்னம் எங்களுடையது. செயலியில் பயன்படுத்தப்படும் திறந்த மூலக் கூறுகள் அவற்றின் சொந்த உரிமங்களின் கீழ் இருக்கும்; அவை செயலியில் அமைப்புகள் > பற்றி & சட்டம் > திறந்த மூல உரிமங்கள் என்பதன் கீழ் பட்டியலிடப்பட்டுள்ளன.';

  @override
  String get termsS8Heading => 'இலவசச் செயலி';

  @override
  String get termsS8P1 =>
      'Coinpath தற்போது இலவசம்; இதில் கொள்முதல், சந்தாக்கள் அல்லது விளம்பரங்கள் இல்லை. அது மாறினால், நாங்கள் முதலில் இந்த விதிமுறைகளைப் புதுப்பிப்போம்.';

  @override
  String get termsS9Heading => 'கிடைக்கும் தன்மை மற்றும் மாற்றங்கள்';

  @override
  String get termsS9P1 =>
      'நாங்கள் செயலியைப் புதுப்பிக்கலாம், மாற்றலாம் அல்லது வழங்குவதை நிறுத்தலாம். உங்கள் சேமித்த தரவை ஆபத்தில் ஆழ்த்தும் மாற்றங்களைத் தவிர்க்க முயற்சிப்போம்; ஆனால் நீங்களே உங்கள் காப்புப்பிரதிகளை வைத்திருக்க வேண்டும்.';

  @override
  String get termsS10Heading => 'உத்தரவாதம் இல்லை';

  @override
  String get termsS10P1 =>
      'சட்டம் அனுமதிக்கும் முழு வரம்பிற்குள், எந்தவொரு உத்தரவாதமும் இன்றி Coinpath “உள்ளது உள்ளபடி” மற்றும் “கிடைக்கும்போது” வழங்கப்படுகிறது. இது பிழையின்றி, தடையின்றி இயங்கும் என்றோ, எல்லாச் சூழ்நிலைகளிலும் கணக்கீடுகள் துல்லியமாக இருக்கும் என்றோ நாங்கள் உறுதியளிக்கவில்லை.';

  @override
  String get termsS11Heading => 'பொறுப்பு வரம்பு';

  @override
  String get termsS11P1 =>
      'சட்டம் அனுமதிக்கும் முழு வரம்பிற்குள், மறைமுக அல்லது விளைவான இழப்பு, தரவு இழப்பு, இலாப இழப்பு அல்லது செயலியின் அடிப்படையில் நீங்கள் எடுக்கும் முடிவுகளுக்கு நாங்கள் பொறுப்பல்ல. நீங்கள் வசிக்கும் இடத்தில் பொருந்தும் நுகர்வோர் உரிமைகள் உட்பட, சட்டத்தால் வரம்பிட முடியாத எந்த உரிமையையும் பொறுப்பையும் இந்த விதிமுறைகளில் உள்ள எதுவும் வரம்பிடாது.';

  @override
  String get termsS12Heading => 'வயது';

  @override
  String get termsS12P1 =>
      'Coinpath ஐப் பயன்படுத்த உங்களுக்குக் குறைந்தது 13 வயது (அல்லது உங்கள் நாட்டில் தேவையான குறைந்தபட்ச வயது) இருக்க வேண்டும். இந்த விதிமுறைகளை நீங்கள் முதலில் ஏற்றுக்கொள்ளும்போது இதை உறுதிப்படுத்துமாறு செயலி கேட்கிறது. அந்த உறுதிப்படுத்தல் சுய அறிவிப்பு மற்றும் சரிபார்க்கப்படுவதில்லை; உங்கள் ஆம் என்பதை மட்டுமே செயலி வைத்திருக்கும், உங்கள் வயது அல்லது பிறந்த தேதியை அல்ல. நீங்கள் வசிக்கும் இடத்தில் வயது வந்தவராக இல்லாவிட்டால், பெற்றோர் அல்லது பாதுகாவலரின் அனுமதியுடன் பயன்படுத்தவும்.';

  @override
  String get termsS13Heading => 'இந்த விதிமுறைகளை முடித்தல்';

  @override
  String get termsS13P1 =>
      'செயலியை நிறுவல் நீக்குவதன் மூலம் நீங்கள் எப்போது வேண்டுமானாலும் நிறுத்தலாம். இந்த விதிமுறைகளை நீங்கள் கடுமையாக மீறினால் நாங்கள் உங்கள் உரிமத்தை முடிவுக்குக் கொண்டுவரலாம். தங்கள் இயல்பினால் தொடர வேண்டிய பிரிவுகள் (பொறுப்புத்துறப்பு மற்றும் பொறுப்பு வரம்பு போன்றவை) அதன் பிறகும் தொடரும்.';

  @override
  String get termsS14Heading => 'ஆளும் சட்டம்';

  @override
  String get termsS14P2 =>
      'இந்த விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையின் மொழிபெயர்ப்புகள் வசதிக்காக வழங்கப்படுகின்றன. மொழிபெயர்ப்பு ஆங்கிலப் பதிப்பிலிருந்து வேறுபட்டால், நீங்கள் வசிக்கும் இடத்தின் சட்டம் வேறுவிதமாகக் கூறினால் தவிர, ஆங்கிலப் பதிப்பே பொருந்தும்.';

  @override
  String get termsS14P1 =>
      'உங்கள் சொந்த நாட்டின் கட்டாய நுகர்வோர் பாதுகாப்புச் சட்டங்கள் இதனை மீறி உங்களுக்குக் கூடுதல் உரிமைகளை வழங்கும் இடங்களைத் தவிர, இந்த விதிமுறைகள் மலேசியாவின் சட்டங்களால் நிர்வகிக்கப்படுகின்றன.';

  @override
  String get termsS15Heading => 'இந்த விதிமுறைகளில் மாற்றங்கள்';

  @override
  String get termsS15P1 =>
      'இந்த விதிமுறைகளை நாங்கள் முக்கியமான முறையில் மாற்றினால், பதிப்பு எண்ணையும் “கடைசியாகப் புதுப்பிக்கப்பட்டது” தேதியையும் புதுப்பித்து, அடுத்த முறை செயலியைத் திறக்கும்போது மீண்டும் ஒப்புக்கொள்ளுமாறு கேட்போம்.';

  @override
  String get termsS16Heading => 'தொடர்புக்கு';

  @override
  String termsS16P1(String email) {
    return 'இந்த விதிமுறைகள் குறித்த கேள்விகள்: $email.';
  }

  @override
  String get budgetStatusOverLimit => 'வரம்பை மீறியது';

  @override
  String get budgetStatusNearLimit => 'வரம்புக்கு அருகில்';

  @override
  String get txFormHasAttachmentSubtitle =>
      'நினைவூட்டல் குறிப்பு மட்டுமே. கோப்பு எதுவும் இணைக்கப்படாது.';

  @override
  String txFormTitleOptionalHint(String fallback) {
    return 'விருப்பம் (இயல்புநிலை: $fallback)';
  }

  @override
  String txDefaultTransferTo(String account) {
    return '$account கணக்கிற்கு பரிமாற்றம்';
  }

  @override
  String get txFormTransferNeedTwoAccounts =>
      'கணக்குகளுக்கு இடையே பரிமாற்றம் செய்ய இரண்டாவது கணக்கைச் சேர்க்கவும்.';

  @override
  String get txTileHasReceipt => 'ரசீது உள்ளது';

  @override
  String txTilePersonA11y(String person) {
    return '$person உடன்';
  }

  @override
  String txTilePlaceA11y(String place) {
    return '$place இல்';
  }

  @override
  String get dateYesterday => 'நேற்று';

  @override
  String txFormAllCategories(int count) {
    return 'அனைத்து வகைகளும் ($count)';
  }
}
