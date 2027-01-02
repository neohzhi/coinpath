// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'Coinpath';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionDelete => 'Padam';

  @override
  String get actionEdit => 'Sunting';

  @override
  String get actionDuplicate => 'Salin';

  @override
  String get actionSave => 'Simpan';

  @override
  String get actionSaveChanges => 'Simpan perubahan';

  @override
  String get actionOk => 'OK';

  @override
  String get actionClose => 'Tutup';

  @override
  String get actionUndo => 'Buat asal';

  @override
  String get actionFix => 'Betulkan';

  @override
  String get actionManage => 'Urus';

  @override
  String get actionExport => 'Eksport';

  @override
  String get actionWorking => 'Sedang diproses…';

  @override
  String get actionSaving => 'Menyimpan';

  @override
  String get actionReset => 'Tetap semula';

  @override
  String get actionClearAll => 'Kosongkan semua';

  @override
  String get actionCopy => 'Salin';

  @override
  String get actionAdd => 'Tambah';

  @override
  String get actionDiscard => 'Buang';

  @override
  String get amountHidden => 'Amaun disembunyikan';

  @override
  String get fieldAmount => 'Amaun';

  @override
  String get makePositive => 'Jadikan positif';

  @override
  String get makeNegative => 'Jadikan negatif';

  @override
  String clearField(String label) {
    return 'Kosongkan $label';
  }

  @override
  String colorSwatchLabel(int index, int total) {
    return 'Warna $index daripada $total';
  }

  @override
  String iconOptionLabel(int index, int total) {
    return 'Ikon $index daripada $total';
  }

  @override
  String get bootstrapErrorTitle =>
      'Tidak dapat membuka pangkalan data tempatan';

  @override
  String get bootstrapErrorBody =>
      'Coinpath tidak dapat memuatkan data anda daripada peranti ini. Semak ruang storan yang tersedia dan cuba lagi.';

  @override
  String get bootstrapErrorBodyRetry =>
      'Masih tidak dapat membuka storan tempatan. Semak ruang storan yang tersedia dan cuba lagi.';

  @override
  String get bootstrapRetry => 'Cuba lagi';

  @override
  String get bootstrapRetrying => 'Mencuba semula…';

  @override
  String get navHome => 'Utama';

  @override
  String get navActivity => 'Aktiviti';

  @override
  String get navBudgets => 'Bajet';

  @override
  String get navAnalytics => 'Analitik';

  @override
  String get navMore => 'Lagi';

  @override
  String get newTransactionTooltip => 'Transaksi baharu';

  @override
  String get widgetActionFailed =>
      'Tidak dapat melengkapkan tindakan widget tersebut.';

  @override
  String get saveFailedNotice =>
      'Perubahan terakhir tidak dapat disimpan. Memaparkan data yang tersimpan di peranti ini.';

  @override
  String get languageSettingsTitle => 'Bahasa';

  @override
  String settingsLanguageRowSubtitleSystem(String language) {
    return 'Lalai sistem ($language)';
  }

  @override
  String get languageSectionAutomatic => 'Automatik';

  @override
  String get languageSectionLanguages => 'Bahasa';

  @override
  String get languageSystemDefault => 'Lalai sistem';

  @override
  String languageSystemDefaultSubtitle(String language) {
    return 'Mengikut peranti semasa: $language';
  }

  @override
  String get languagePreviewTitle => 'Pratonton langsung';

  @override
  String get languagePreviewDateLabel => 'Contoh tarikh';

  @override
  String get languagePreviewAmountLabel => 'Contoh amaun';

  @override
  String languageCurrencyIndependenceNote(String code, String symbol) {
    return 'Bahasa paparan tidak menukar mata wang pilihan anda ($code · $symbol).';
  }

  @override
  String languageSelectedA11y(String language) {
    return '$language, dipilih';
  }

  @override
  String get languageNameEn => 'Bahasa Inggeris';

  @override
  String get languageNameMs => 'Bahasa Melayu';

  @override
  String get languageNameTa => 'Bahasa Tamil';

  @override
  String get languageNameZhHans => 'Bahasa Cina (Ringkas)';

  @override
  String get languageNameZhHant => 'Bahasa Cina (Tradisional)';

  @override
  String get txTypeExpense => 'Perbelanjaan';

  @override
  String get txTypeIncome => 'Pendapatan';

  @override
  String get txTypeTransfer => 'Pindahan';

  @override
  String get accountTypeBank => 'Akaun Bank';

  @override
  String get accountTypeCash => 'Tunai';

  @override
  String get accountTypeCreditCard => 'Kad Kredit';

  @override
  String get accountTypeWallet => 'Dompet Digital';

  @override
  String get accountTypeSavings => 'Simpanan';

  @override
  String get accountTypeInvestment => 'Pelaburan';

  @override
  String get accountDefaultCash => 'Tunai';

  @override
  String get budgetPeriodDaily => 'Harian';

  @override
  String get budgetPeriodWeekly => 'Mingguan';

  @override
  String get budgetPeriodMonthly => 'Bulanan';

  @override
  String get budgetPeriodYearly => 'Tahunan';

  @override
  String get billingCycleMonthly => 'Bulanan';

  @override
  String get billingCycleYearly => 'Tahunan';

  @override
  String get loanTypeLent => 'Dipinjamkan (Mereka berhutang)';

  @override
  String get loanTypeBorrowed => 'Dipinjam (Saya berhutang)';

  @override
  String get assetTypeStocks => 'Saham & ETF';

  @override
  String get assetTypeCrypto => 'Mata Wang Kripto';

  @override
  String get assetTypeRealEstate => 'Hartanah';

  @override
  String get assetTypeCashEquivalent => 'Simpanan Tetap / Bon';

  @override
  String get assetTypeVehicle => 'Kenderaan';

  @override
  String get assetTypeGold => 'Emas & Komoditi';

  @override
  String get assetTypeOther => 'Aset Lain';

  @override
  String get catFood => 'Makan & Minum';

  @override
  String get catGroceries => 'Barangan Dapur';

  @override
  String get catTransport => 'Pengangkutan & Minyak';

  @override
  String get catShopping => 'Membeli-belah';

  @override
  String get catEntertainment => 'Hiburan';

  @override
  String get catUtilities => 'Bil & Utiliti';

  @override
  String get catHealth => 'Kesihatan & Perubatan';

  @override
  String get catOther => 'Lain-lain';

  @override
  String get catSalary => 'Gaji';

  @override
  String get catFreelance => 'Kerja Bebas & Sampingan';

  @override
  String get catInvestment => 'Dividen & Faedah';

  @override
  String get catOtherIncome => 'Pendapatan Lain';

  @override
  String get currencyUsd => 'Dolar AS';

  @override
  String get currencyEur => 'Euro';

  @override
  String get currencyGbp => 'Paun British';

  @override
  String get currencyInr => 'Rupee India';

  @override
  String get currencyJpy => 'Yen Jepun';

  @override
  String get currencyCad => 'Dolar Kanada';

  @override
  String get currencyAud => 'Dolar Australia';

  @override
  String get currencySgd => 'Dolar Singapura';

  @override
  String get currencyMyr => 'Ringgit Malaysia';

  @override
  String get currencyIdr => 'Rupiah Indonesia';

  @override
  String get currencyBrl => 'Real Brazil';

  @override
  String get collectionAccounts => 'akaun';

  @override
  String get collectionCategories => 'kategori';

  @override
  String get collectionTransactions => 'transaksi';

  @override
  String get collectionBudgets => 'bajet';

  @override
  String get collectionGoals => 'matlamat';

  @override
  String get collectionSubscriptions => 'langganan';

  @override
  String get collectionLoans => 'pinjaman';

  @override
  String get collectionBillSplits => 'bil kongsi';

  @override
  String get collectionAssets => 'aset';

  @override
  String get collectionTemplates => 'templat';

  @override
  String countAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count akaun',
    );
    return '$_temp0';
  }

  @override
  String countCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori',
    );
    return '$_temp0';
  }

  @override
  String countTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0';
  }

  @override
  String countBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajet',
    );
    return '$_temp0';
  }

  @override
  String countGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matlamat',
    );
    return '$_temp0';
  }

  @override
  String countSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count langganan',
    );
    return '$_temp0';
  }

  @override
  String countLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pinjaman',
    );
    return '$_temp0';
  }

  @override
  String countBillSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bil kongsi',
    );
    return '$_temp0';
  }

  @override
  String countAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aset',
    );
    return '$_temp0';
  }

  @override
  String countTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templat',
    );
    return '$_temp0';
  }

  @override
  String get homeDisablePrivacy => 'Matikan mod privasi';

  @override
  String get homeEnablePrivacy => 'Aktifkan mod privasi';

  @override
  String get homeBudgetHealth => 'Status bajet';

  @override
  String get homeViewAll => 'Lihat semua';

  @override
  String get homeRecentTransactions => 'Transaksi terkini';

  @override
  String get homeSeeAll => 'Lihat semua';

  @override
  String get homeNoTransactions =>
      'Tiada transaksi lagi. Rekod perbelanjaan atau pendapatan pertama anda untuk bermula.';

  @override
  String get homeQuickTemplate => 'Templat';

  @override
  String homeLoggedTemplate(String name) {
    return '\"$name\" direkodkan';
  }

  @override
  String get homeTemplateLogError => 'Tidak dapat merekod templat ini.';

  @override
  String homeRolloverLabel(String amount) {
    return 'Bawa ke hadapan: $amount';
  }

  @override
  String get homeRolloverHiddenA11y => 'Bawa ke hadapan: amaun disembunyikan';

  @override
  String homeBudgetUsedA11y(String name) {
    return 'Bajet $name digunakan';
  }

  @override
  String homeSpentLabel(String amount) {
    return 'Dibelanja: $amount';
  }

  @override
  String get homeSpentHiddenA11y => 'Dibelanja: amaun disembunyikan';

  @override
  String homeLimitLabel(String amount) {
    return 'Had: $amount';
  }

  @override
  String get homeLimitHiddenA11y => 'Had: amaun disembunyikan';

  @override
  String get homeEstimatedNetWorth => 'Anggaran nilai bersih';

  @override
  String get homeNetWorthFormula => 'Aset + baki - hutang';

  @override
  String get carouselTotalBalance => 'Jumlah baki';

  @override
  String get carouselAllAccounts => 'Semua akaun';

  @override
  String carouselCardOf(String title, int index, int count) {
    return '$title, kad $index daripada $count';
  }

  @override
  String get carouselNextCard => 'Kad seterusnya';

  @override
  String get carouselPrevCard => 'Kad sebelumnya';

  @override
  String carouselShowTitle(String title) {
    return 'Papar $title';
  }

  @override
  String carouselExcludedSuffix(int count) {
    return ' ($count dikecualikan)';
  }

  @override
  String get carouselMoneyIn => 'Wang masuk';

  @override
  String get carouselMoneyOut => 'Wang keluar';

  @override
  String get carouselNotInTotal => 'Tidak termasuk';

  @override
  String get carouselNotInTotalTooltip =>
      'Akaun ini tidak dikira dalam jumlah baki anda';

  @override
  String carouselOpenAccountHint(String name) {
    return 'Membuka aktiviti untuk $name';
  }

  @override
  String get txTitle => 'Aktiviti';

  @override
  String get txAddTooltip => 'Tambah transaksi';

  @override
  String get txExportTooltip => 'Eksport transaksi ditapis ke hamparan';

  @override
  String get txExportEmpty => 'Tiada transaksi untuk dieksport';

  @override
  String get txExportTitle => 'Eksport transaksi';

  @override
  String get txSearchLabel => 'Cari transaksi';

  @override
  String get txSearchHint => 'Cari tajuk, label, orang, tempat, kategori...';

  @override
  String get txClearSearch => 'Kosongkan carian';

  @override
  String txRemoveFilterTooltip(String label) {
    return 'Buang penapis: $label';
  }

  @override
  String txResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keputusan',
    );
    return '$_temp0';
  }

  @override
  String get txInPrefix => 'Masuk: ';

  @override
  String get txOutPrefix => 'Keluar: ';

  @override
  String get txNoMatchingTitle => 'Tiada transaksi sepadan';

  @override
  String get txNoMatchingSubtitle =>
      'Tiada rekod yang sepadan dengan carian dan penapis semasa.';

  @override
  String get txClearSearchAndFilters => 'Kosongkan carian dan penapis';

  @override
  String get txEmptyTitle => 'Tiada transaksi lagi';

  @override
  String get txEmptySubtitle =>
      'Pendapatan, perbelanjaan dan pindahan anda akan dipaparkan di sini.';

  @override
  String get txOpenFilters => 'Buka penapis';

  @override
  String txOpenFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Penapis, $count aktif. Buka penapis',
    );
    return '$_temp0';
  }

  @override
  String get txTileAccountFallback => 'Akaun';

  @override
  String get txTileCategoryFallback => 'Kategori';

  @override
  String get txTileTo => 'ke';

  @override
  String get txTileRecurring => 'berulang';

  @override
  String get txTileOpenHint => 'Membuka transaksi untuk disunting';

  @override
  String get sortNewest => 'Terbaharu dahulu';

  @override
  String get sortOldest => 'Terlama dahulu';

  @override
  String get sortHighest => 'Amaun tertinggi';

  @override
  String get sortLowest => 'Amaun terendah';

  @override
  String get datePresetAllTime => 'Sepanjang masa';

  @override
  String get datePresetToday => 'Hari ini';

  @override
  String get datePresetThisWeek => 'Minggu ini';

  @override
  String get datePresetThisMonth => 'Bulan ini';

  @override
  String get datePresetLastMonth => 'Bulan lepas';

  @override
  String get datePresetLast3Months => '3 bulan lepas';

  @override
  String get datePresetThisYear => 'Tahun ini';

  @override
  String get datePresetCustom => 'Julat tersuai';

  @override
  String get filterRecurringChip => 'Berulang';

  @override
  String get filterAttachmentChip => 'Ada lampiran';

  @override
  String get filterTitle => 'Penapis';

  @override
  String get filterCloseTooltip => 'Tutup tanpa menggunakan';

  @override
  String get filterSortBy => 'Susun ikut';

  @override
  String get filterType => 'Jenis';

  @override
  String get filterTypeHint => 'Biarkan kosong untuk melihat semua jenis.';

  @override
  String get filterDate => 'Tarikh';

  @override
  String get filterSelectDates => 'Pilih tarikh';

  @override
  String get filterChangeDates => 'Tukar tarikh';

  @override
  String get filterAmount => 'Amaun';

  @override
  String get filterAmountHint => 'Biarkan kotak kosong jika tiada had.';

  @override
  String get filterMinimum => 'Minimum';

  @override
  String get filterMaximum => 'Maksimum';

  @override
  String get filterMinGtMaxError => 'Minimum melebihi maksimum';

  @override
  String get filterAccounts => 'Akaun';

  @override
  String get filterCategories => 'Kategori';

  @override
  String get filterLabels => 'Label';

  @override
  String get filterPeople => 'Orang';

  @override
  String get filterPlaces => 'Tempat';

  @override
  String get filterMore => 'Lagi';

  @override
  String get filterRecurringOnly => 'Berulang sahaja';

  @override
  String get filterRecurringOnlySubtitle =>
      'Transaksi yang ditanda sebagai berulang';

  @override
  String get filterAttachmentOnly => 'Ada lampiran sahaja';

  @override
  String get filterNoMatches => 'Tiada rekod sepadan dengan penapis ini.';

  @override
  String filterShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Papar $count keputusan',
    );
    return '$_temp0';
  }

  @override
  String get txFormNewTitle => 'Transaksi baharu';

  @override
  String get txFormEditTitle => 'Sunting transaksi';

  @override
  String get txFormDeleteTooltip => 'Padam transaksi';

  @override
  String get txFormDeleteTitle => 'Padam transaksi?';

  @override
  String get txFormDeleteMessage =>
      'Ini akan memadamkan transaksi dan mengemas kini baki akaun anda. Anda boleh membuat asal seketika daripada notis di bawah.';

  @override
  String get txFormDeleted => 'Transaksi dipadamkan';

  @override
  String get txFormDiscardTitle => 'Buang perubahan?';

  @override
  String get txFormDiscardMessage =>
      'Butiran transaksi yang belum disimpan akan hilang.';

  @override
  String get txFormTitlePayee => 'Tajuk / penerima';

  @override
  String get txFormTitlePayeeA11y => 'Tajuk atau penerima';

  @override
  String get txFormTitleHint => 'cth. Kopi, Gaji, Pasar raya';

  @override
  String get txFormCategory => 'Kategori';

  @override
  String get txFormAccount => 'Akaun';

  @override
  String get txFormSourceAccount => 'Akaun sumber';

  @override
  String get txFormDestAccount => 'Akaun destinasi';

  @override
  String txFormDateA11y(String date) {
    return 'Tarikh transaksi, $date';
  }

  @override
  String txFormTimeA11y(String time) {
    return 'Masa transaksi, $time';
  }

  @override
  String get txFormAdditionalDetails =>
      'Butiran tambahan (orang, tempat, label, nota)';

  @override
  String get txFormNotes => 'Nota';

  @override
  String get txFormNotesHint => 'Tambah penerangan atau nota...';

  @override
  String get txFormPerson => 'Orang';

  @override
  String get txFormPersonHint => 'Orang (cth. Ali)';

  @override
  String get txFormPlace => 'Tempat';

  @override
  String get txFormPlaceHint => 'Tempat (cth. Lapangan terbang)';

  @override
  String get txFormNewTag => 'Label baharu';

  @override
  String get txFormAddTagHint => 'Tambah label (cth. kerja, cuti)';

  @override
  String get txFormAddTagTooltip => 'Tambah label';

  @override
  String get txFormHasAttachment => 'Saya simpan resit';

  @override
  String get txFormRapidTitle => 'Mod rekod pantas';

  @override
  String get txFormRapidSubtitle =>
      'Kekalkan tarikh, akaun dan kategori untuk rekod berangkai';

  @override
  String get txFormSaveAsTemplate => 'Simpan sebagai templat';

  @override
  String get txFormTemplateSaved => 'Templat disimpan';

  @override
  String get txFormSaveAndAdd => 'Simpan & tambah lagi';

  @override
  String get txFormSaveTransaction => 'Simpan transaksi';

  @override
  String get txFormSavedNext => 'Transaksi disimpan. Sedia untuk seterusnya.';

  @override
  String txFormTypeA11y(String type) {
    return 'Jenis transaksi $type';
  }

  @override
  String get txErrEnterTitle => 'Sila masukkan tajuk / penerima';

  @override
  String get txErrInvalidCalc =>
      'Pengiraan tidak sah (semak pembahagian dengan sifar)';

  @override
  String get txErrEnterAmount => 'Sila masukkan amaun lebih daripada 0';

  @override
  String get txErrSelectAccount => 'Sila pilih satu akaun';

  @override
  String get txErrSelectDestAccount => 'Sila pilih akaun destinasi';

  @override
  String get txErrSameAccount => 'Akaun sumber dan destinasi mestilah berbeza';

  @override
  String get calcNextNumber => 'Nombor seterusnya';

  @override
  String get calcRemoveLast => 'Buang langkah terakhir';

  @override
  String get calcClearAmount => 'Kosongkan amaun';

  @override
  String get calcResultPrefix => 'Hasil: ';

  @override
  String get calcInvalid => 'Pengiraan tidak sah';

  @override
  String calcCalculationA11y(String expr) {
    return 'Pengiraan: $expr';
  }

  @override
  String calcThenOp(String op) {
    return 'Kemudian $op';
  }

  @override
  String get calcEqualsA11y => 'Kira hasil';

  @override
  String calcAddAmountA11y(int value) {
    return 'Tambah $value';
  }

  @override
  String get budgetsTitle => 'Bajet';

  @override
  String get budgetsAddTooltip => 'Tambah bajet';

  @override
  String get budgetsNewTooltip => 'Bajet baharu';

  @override
  String get budgetsEmptyTitle => 'Tiada bajet ditetapkan';

  @override
  String get budgetsEmptySubtitle =>
      'Cipta bajet untuk mengawal perbelanjaan dengan baki bawa ke hadapan.';

  @override
  String get budgetsCreate => 'Cipta bajet';

  @override
  String get budgetsEditTitle => 'Sunting bajet';

  @override
  String get budgetsDeleteTooltip => 'Padam bajet';

  @override
  String get budgetsDeleteTitle => 'Padam bajet?';

  @override
  String budgetsDeleteMessage(String name) {
    return '\"$name\" akan dibuang. Transaksi anda tidak terjejas.';
  }

  @override
  String get budgetsDeleted => 'Bajet dipadamkan';

  @override
  String get budgetsOverBudget => 'Melebihi bajet';

  @override
  String get budgetsSpent => 'Dibelanja';

  @override
  String get budgetsRemaining => 'Baki';

  @override
  String get budgetsEffectiveLimit => 'Had berkesan';

  @override
  String budgetsCarriedOver(String amount) {
    return 'Dibawa ke hadapan: $amount';
  }

  @override
  String get budgetsCarriedOverHiddenA11y =>
      'Dibawa ke hadapan: amaun disembunyikan';

  @override
  String budgetsOverspentLast(String amount) {
    return 'Terlebih belanja tempoh lalu: $amount';
  }

  @override
  String get budgetsOverspentLastHiddenA11y =>
      'Terlebih belanja tempoh lalu: amaun disembunyikan';

  @override
  String get budgetsNameLabel => 'Nama bajet';

  @override
  String get budgetsNameHint => 'cth. Makan Luar, Hiburan, Barangan Dapur';

  @override
  String get budgetsLimitLabel => 'Had perbelanjaan';

  @override
  String get budgetsPeriodLabel => 'Tempoh kitaran bajet';

  @override
  String get budgetsRolloverTitle => 'Aktifkan bawa ke hadapan';

  @override
  String get budgetsRolloverSubtitle =>
      'Membawa baki tidak digunakan atau menolak lebihan belanja';

  @override
  String get budgetsInitialRollover => 'Baki awal bawa ke hadapan (+ atau -)';

  @override
  String get budgetsIncludedCategories => 'Kategori disertakan';

  @override
  String get budgetsAllCategoriesHint =>
      'Biarkan tidak dipilih untuk menyertakan semua kategori perbelanjaan';

  @override
  String budgetsOrphanCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count penapis kategori yang tiada telah dikosongkan dan akan dikemas kini apabila anda menyimpan.',
    );
    return '$_temp0';
  }

  @override
  String get budgetsErrName => 'Sila masukkan nama bajet';

  @override
  String get budgetsErrLimit => 'Sila masukkan had bajet lebih daripada 0';

  @override
  String get analyticsTitle => 'Analitik & laporan';

  @override
  String get analyticsExportPdfTooltip => 'Eksport penyata PDF';

  @override
  String get analyticsCreatingPdf => 'Menjana PDF';

  @override
  String get analyticsPdfFailed => 'Tidak dapat menjana PDF. Sila cuba lagi.';

  @override
  String get analyticsExportPdfTitle => 'Eksport penyata PDF';

  @override
  String get analyticsPeriodThisMonth => 'Bulan ini';

  @override
  String get analyticsPeriodLast3Months => '3 bulan lepas';

  @override
  String get analyticsPeriodThisYear => 'Tahun ini';

  @override
  String get analyticsPeriodAllTime => 'Sepanjang masa';

  @override
  String get analyticsTotalIncome => 'Jumlah pendapatan';

  @override
  String get analyticsTotalExpense => 'Jumlah perbelanjaan';

  @override
  String get analyticsNetCashFlow => 'Aliran tunai bersih';

  @override
  String get analyticsTrendTitle => 'Pendapatan lwn perbelanjaan';

  @override
  String get analyticsLegendIn => 'Masuk';

  @override
  String get analyticsLegendOut => 'Keluar';

  @override
  String analyticsTrendA11y(String summary) {
    return 'Pendapatan berbanding perbelanjaan, 6 bulan lepas. $summary';
  }

  @override
  String analyticsTrendMonthHidden(String month) {
    return '$month: pendapatan disembunyikan, perbelanjaan disembunyikan';
  }

  @override
  String analyticsTrendMonth(String month, String income, String expense) {
    return '$month: pendapatan $income, perbelanjaan $expense';
  }

  @override
  String get analyticsSpendingByCategory => 'Perbelanjaan mengikut kategori';

  @override
  String get analyticsNoExpenses =>
      'Tiada perbelanjaan direkodkan untuk tempoh ini.';

  @override
  String get analyticsPdfBannerTitle => 'Eksport penyata kewangan';

  @override
  String get analyticsPdfBannerSubtitle =>
      'Jana PDF boleh cetak dengan baki akaun dan lejar transaksi.';

  @override
  String get moreTitle => 'Ciri lain';

  @override
  String get moreAccounts => 'Akaun';

  @override
  String moreAccountsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bank, tunai & kad',
    );
    return '$_temp0';
  }

  @override
  String get moreCategories => 'Kategori';

  @override
  String moreCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori tersuai',
    );
    return '$_temp0';
  }

  @override
  String get moreGoals => 'Matlamat simpanan';

  @override
  String moreGoalsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sasaran simpanan',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptions => 'Langganan & bil';

  @override
  String moreSubscriptionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perkhidmatan berulang',
    );
    return '$_temp0';
  }

  @override
  String get moreTemplates => 'Templat';

  @override
  String get moreTemplatesEmptySub => 'Rekod item berulang dengan sekali ketik';

  @override
  String moreTemplatesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pintasan pantas',
    );
    return '$_temp0';
  }

  @override
  String moreTemplatesAttentionSub(int total, int broken) {
    return '$total pintasan • $broken perlu perhatian';
  }

  @override
  String get moreLoans => 'Pinjaman & hutang';

  @override
  String moreLoansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baki aktif',
    );
    return '$_temp0';
  }

  @override
  String get moreBillSplitter => 'Pembahagi bil';

  @override
  String moreBillSplitterSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perbelanjaan kumpulan',
    );
    return '$_temp0';
  }

  @override
  String get moreAssets => 'Aset & nilai bersih';

  @override
  String moreAssetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aset portfolio',
    );
    return '$_temp0';
  }

  @override
  String get moreTags => 'Label, orang & tempat';

  @override
  String moreTagsSub(int tags, int people) {
    return '$tags label, $people orang';
  }

  @override
  String get moreWidgets => 'Widget skrin utama';

  @override
  String get moreSettings => 'Tetapan';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get settingsSectionAppearance => 'Penampilan';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Cerah';

  @override
  String get settingsThemeDark => 'Gelap';

  @override
  String get settingsSectionPreferences => 'Keutamaan';

  @override
  String get settingsPrimaryCurrency => 'Mata wang utama';

  @override
  String get settingsPrivacyMode => 'Mod privasi';

  @override
  String get settingsExpenseCapture => 'Kesan perbelanjaan';

  @override
  String get settingsExpenseCaptureSub =>
      'Cadangkan perbelanjaan daripada pemberitahuan bayaran';

  @override
  String get settingsSectionBackup => 'Sandaran & pulih';

  @override
  String get settingsBackupData => 'Sandarkan data saya';

  @override
  String get settingsBackupDataSub =>
      'Sandaran penuh (JSON). Gunakan ini untuk memulihkan data anda.';

  @override
  String get settingsRestoreData => 'Pulihkan dari sandaran';

  @override
  String get settingsRestoreDataSub =>
      'Sandaran JSON menggantikan data anda. Fail CSV menambah transaksi.';

  @override
  String get settingsExportCsv => 'Eksport ke hamparan';

  @override
  String get settingsExportCsvSub =>
      'Transaksi sahaja (CSV). Bukan sandaran penuh.';

  @override
  String get settingsUndoRestore => 'Buat asal pulih / set semula';

  @override
  String get settingsUndoRestoreTitle =>
      'Buat asal pemulihan / tetap semula terakhir?';

  @override
  String get settingsUndoRestoreMessage =>
      'Ini akan menggantikan data semasa dengan data sebelumnya.';

  @override
  String get settingsRestoringPrev => 'Memulihkan data sebelumnya…';

  @override
  String get settingsPrevRestored => 'Data sebelumnya dipulihkan.';

  @override
  String get settingsNothingToUndo => 'Tiada apa untuk dibuat asal.';

  @override
  String get settingsSectionAbout => 'Perihal';

  @override
  String get settingsAboutLegal => 'Perihal & undang-undang';

  @override
  String get settingsSectionDanger => 'Zon bahaya';

  @override
  String get settingsResetAll => 'Set semula semua data';

  @override
  String get settingsResetTitle => 'Tetap semula semuanya?';

  @override
  String get settingsResetMessage =>
      'Semua akaun, transaksi, bajet, matlamat dan rekod lejar lain akan dipadamkan. Rekod lejar boleh dibuat asal selepas ini, tetapi baris gilir pemberitahuan dan aplikasi diluluskan dipadam serta-merta.';

  @override
  String get settingsResetConfirm => 'Set semula semua';

  @override
  String get settingsResetting => 'Menetapkan semula data…';

  @override
  String get settingsResetFailed =>
      'Tidak dapat menetapkan semula data. Tiada apa yang dipadam.';

  @override
  String get settingsResetDone => 'Semua data telah ditetapkan semula.';

  @override
  String get settingsPreparingBackup => 'Menyediakan sandaran…';

  @override
  String get settingsBackupFailed =>
      'Tidak dapat menyediakan fail sandaran. Sila cuba lagi.';

  @override
  String get settingsBackupShareTitle => 'Sandarkan data anda';

  @override
  String get settingsPreparingCsv => 'Menyediakan hamparan…';

  @override
  String get settingsCsvFailed =>
      'Tidak dapat menyediakan hamparan. Sila cuba lagi.';

  @override
  String get settingsCsvShareTitle => 'Eksport ke hamparan';

  @override
  String settingsAndMore(int count) {
    return '…dan $count lagi';
  }

  @override
  String get settingsFileTooLarge =>
      'Fail tersebut terlalu besar untuk diimport (melebihi 30 MB).';

  @override
  String get settingsInvalidFileExt =>
      'Pilih fail sandaran .json atau fail hamparan .csv.';

  @override
  String get settingsReadingFile => 'Membaca fail…';

  @override
  String get settingsCorruptUtf8 =>
      'Fail sandaran ini rosak atau bukan teks UTF-8 yang sah.';

  @override
  String get settingsImportFailed =>
      'Tidak dapat mengimport fail ini. Sila cuba lagi.';

  @override
  String get settingsCheckingBackup => 'Menyemak sandaran…';

  @override
  String settingsRestoreFailed(String error) {
    return 'Pemulihan gagal: $error';
  }

  @override
  String get settingsReplaceAllTitle => 'Gantikan semua data?';

  @override
  String get settingsRestoreConfirm => 'Pulihkan';

  @override
  String get settingsRestoring => 'Memulihkan data anda…';

  @override
  String get settingsRestoreSuccess => 'Sandaran berjaya dipulihkan.';

  @override
  String get settingsRestoredWithNotes => 'Dipulihkan dengan nota';

  @override
  String get settingsReadingCsv => 'Membaca CSV…';

  @override
  String settingsCsvDupes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris sudah wujud dan ditinggalkan.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris menggunakan akaun pertama (nama tidak dikenali).',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris menggunakan kategori lalai (nama tidak dikenali).',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris tiada tarikh dan ditarikhkan hari ini.',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvSignInferred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count baris tiada Jenis; pendapatan/perbelanjaan diambil daripada tanda +/-.',
    );
    return '$_temp0';
  }

  @override
  String get settingsCsvSignUnavailable =>
      'Sesetengah baris tiada Jenis dan semua amaun mempunyai tanda sama, jadi dimasukkan sebagai perbelanjaan.';

  @override
  String get settingsCsvNothingNew =>
      'Tiada data baharu untuk diimport: baris tersebut sudah ada dalam aplikasi.';

  @override
  String get settingsCsvEmpty => 'Tiada transaksi untuk diimport.';

  @override
  String get settingsImportNotes => 'Nota import';

  @override
  String get settingsImporting => 'Mengimport…';

  @override
  String get settingsImportSaveFailed =>
      'Tidak dapat menyimpan transaksi import, jadi tiada apa ditambah. Sila cuba lagi.';

  @override
  String settingsImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi berjaya diimport.',
    );
    return '$_temp0';
  }

  @override
  String get restoreSummaryContains => 'Sandaran ini mengandungi:';

  @override
  String restoreSummaryContainsDate(String date) {
    return 'Sandaran ini, dibuat pada $date, mengandungi:';
  }

  @override
  String get restoreSummaryReplace => 'Ini akan MENGGANTIKAN data semasa anda:';

  @override
  String restoreSummaryCarriedOver(String items) {
    return 'Sandaran lama ini tidak mengandungi $items, jadi rekod semasa anda dikekalkan.';
  }

  @override
  String get restoreSummaryUndoNote =>
      'Data semasa anda disimpan dahulu supaya anda boleh membuat asal dari Tetapan.';

  @override
  String get restoreSummaryNothing => 'tiada';

  @override
  String csvPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transaksi?',
    );
    return '$_temp0';
  }

  @override
  String get csvTotalExpenses => 'Jumlah perbelanjaan';

  @override
  String get csvTotalIncome => 'Jumlah pendapatan';

  @override
  String get csvTotalTransfers => 'Jumlah pindahan';

  @override
  String get csvHideAmounts => 'Sembunyikan amaun';

  @override
  String get csvShowAmounts => 'Papar amaun';

  @override
  String csvPreviewHiddenA11y(String title) {
    return '$title, amaun disembunyikan';
  }

  @override
  String csvSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris akan dilangkau.',
    );
    return '$_temp0';
  }

  @override
  String csvDupesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendua telah ditinggalkan.',
    );
    return '$_temp0';
  }

  @override
  String csvNoDateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris tiada tarikh dan akan ditarikhkan hari ini.',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultAccNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris menggunakan akaun pertama (nama tidak dikenali).',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultCatNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris menggunakan kategori lalai.',
    );
    return '$_temp0';
  }

  @override
  String get csvNoTypeExpense =>
      'Baris tanpa Jenis dimasukkan sebagai perbelanjaan.';

  @override
  String get csvUndoRightAfter => 'Anda boleh buat asal selepas ini.';

  @override
  String csvImportButton(int count) {
    return 'Import $count';
  }

  @override
  String get accountsTitle => 'Akaun';

  @override
  String get accountsAddTooltip => 'Tambah akaun';

  @override
  String get accountsExcludedBadge => 'Dikecualikan';

  @override
  String get accountsDeleteTitle => 'Padam akaun?';

  @override
  String accountsDeleteMessage(String name) {
    return '\"$name\" akan dibuang. Akaun yang masih mempunyai transaksi tidak boleh dipadamkan.';
  }

  @override
  String get accountsDeleted => 'Akaun dipadamkan';

  @override
  String get accountsEditTitle => 'Sunting akaun';

  @override
  String get accountsNewTitle => 'Akaun baharu';

  @override
  String get accountsNameLabel => 'Nama akaun';

  @override
  String get accountsNameHint => 'cth. Akaun Semasa, Dompet Tunai';

  @override
  String get accountsErrName => 'Sila masukkan nama akaun';

  @override
  String get accountsCurrentBalance => 'Baki semasa';

  @override
  String get accountsInitialBalance => 'Baki awal';

  @override
  String get accountsTypeLabel => 'Jenis akaun';

  @override
  String get accountsColorAccent => 'Warna aksen';

  @override
  String get accountsExcludeSwitch => 'Kecualikan dari jumlah baki';

  @override
  String get accountsUpdateButton => 'Kemas kini akaun';

  @override
  String get accountsMinOneRequired =>
      'Sekurang-kurangnya satu akaun diperlukan.';

  @override
  String accountsStillInUse(String usage) {
    return 'Akaun ini masih digunakan oleh $usage. Alihkan atau padam rekod tersebut dahulu.';
  }

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get categoriesAddTooltip => 'Tambah kategori';

  @override
  String get categoriesEditTitle => 'Sunting kategori';

  @override
  String get categoriesNewTitle => 'Kategori baharu';

  @override
  String get categoriesNameLabel => 'Nama kategori';

  @override
  String get categoriesNameHint => 'cth. Barangan Dapur, Gim, Gaji';

  @override
  String get categoriesErrName => 'Sila masukkan nama kategori';

  @override
  String get categoriesErrDuplicate => 'Kategori dengan nama ini sudah wujud';

  @override
  String get categoriesSelectIcon => 'Pilih ikon';

  @override
  String get categoriesColorPalette => 'Palet warna';

  @override
  String get categoriesUpdateButton => 'Kemas kini kategori';

  @override
  String get categoriesDeleteAction => 'Padam kategori';

  @override
  String get categoriesDeleteTitle => 'Padam kategori?';

  @override
  String categoriesDeleteMessage(String name, String fallback) {
    return 'Transaksi, bajet, langganan dan templat menggunakan \"$name\" akan dipindahkan ke \"$fallback\".';
  }

  @override
  String get categoriesCannotDeleteDefault =>
      'Ini ialah kategori umum dan tidak boleh dipadamkan.';

  @override
  String get goalsTitle => 'Matlamat simpanan';

  @override
  String get goalsNewTooltip => 'Matlamat baharu';

  @override
  String get goalsEmptyTitle => 'Tiada matlamat simpanan';

  @override
  String get goalsEmptySubtitle =>
      'Tetapkan sasaran untuk dana kecemasan, percutian atau pembelian besar!';

  @override
  String get goalsCreate => 'Cipta matlamat';

  @override
  String get goalsEditTitle => 'Sunting matlamat';

  @override
  String get goalsNewTitle => 'Matlamat simpanan baharu';

  @override
  String get goalsDeleteTooltip => 'Padam matlamat';

  @override
  String get goalsDeleteTitle => 'Padam matlamat?';

  @override
  String goalsDeleteMessage(String name) {
    return 'Padam \"$name\"? Anda boleh buat asal selepas ini.';
  }

  @override
  String goalsDeleted(String name) {
    return '\"$name\" dipadamkan';
  }

  @override
  String goalsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lagi',
      zero: 'Tamat hari ini',
    );
    return '$_temp0';
  }

  @override
  String get goalsPastDue => 'Tarikh sasaran telah lepas';

  @override
  String get goalsEditTooltip => 'Sunting matlamat';

  @override
  String goalsSavedA11y(String name) {
    return '$name disimpan';
  }

  @override
  String get goalsSavedLabel => 'Terkumpul';

  @override
  String get goalsTargetLabel => 'Sasaran';

  @override
  String get goalsAddFunds => 'Tambah dana';

  @override
  String goalsContributeTitle(String name) {
    return 'Sumbang ke $name';
  }

  @override
  String get goalsAmountToAdd => 'Amaun untuk ditambah';

  @override
  String get goalsNoteOptional => 'Nota (pilihan)';

  @override
  String goalsAddedFunds(String amount, String name) {
    return '$amount ditambah ke $name.';
  }

  @override
  String get goalsNameLabel => 'Nama matlamat';

  @override
  String get goalsNameHint => 'cth. Dana Kecemasan, Komputer Riba, Percutian';

  @override
  String get goalsTargetAmount => 'Jumlah sasaran';

  @override
  String get goalsCurrentSaved => 'Simpanan semasa';

  @override
  String get goalsStartingAmount => 'Jumlah permulaan';

  @override
  String get goalsTargetDate => 'Tarikh sasaran';

  @override
  String goalsTargetDateA11y(String date) {
    return 'Tarikh sasaran, $date';
  }

  @override
  String get goalsNotesHint => 'Nota atau motivasi...';

  @override
  String get goalsErrName => 'Sila masukkan nama matlamat';

  @override
  String get goalsErrTarget => 'Amaun sasaran mestilah lebih daripada 0';

  @override
  String get errAmountGtZero => 'Masukkan amaun lebih daripada 0';

  @override
  String get subsTitle => 'Langganan & bil';

  @override
  String get subsAddTooltip => 'Tambah langganan';

  @override
  String get subsMonthlyBurnRate => 'Kadar bulanan';

  @override
  String subsActiveCount(int count) {
    return '$count aktif';
  }

  @override
  String get subsPausedBadge => 'Dijeda';

  @override
  String get subsEmptyTitle => 'Tiada langganan';

  @override
  String get subsEmptySubtitle =>
      'Jejak penstriman, keahlian gim dan peringatan pembaharuan di satu tempat.';

  @override
  String subsDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tamat dalam $count hari',
      one: 'Tamat esok',
      zero: 'Tamat hari ini',
    );
    return '$_temp0';
  }

  @override
  String get subsPaidCycle => 'Dibayar untuk kitaran ini';

  @override
  String get subsNeedsAttention =>
      'Perlu perhatian: akaun atau kategori perbelanjaan tiada. Ketik untuk baiki.';

  @override
  String subsActiveA11y(String name) {
    return '$name aktif';
  }

  @override
  String get subsPausedTooltip => 'Langganan dijeda tidak boleh direkod';

  @override
  String get subsFixFirstTooltip =>
      'Baiki akaun atau kategori yang hilang dahulu';

  @override
  String get subsLogExpenseTooltip => 'Rekod bayaran ini sebagai perbelanjaan';

  @override
  String get subsLogAgainTitle => 'Rekod lagi?';

  @override
  String subsLogAgainMessage(String name) {
    return '\"$name\" telah direkodkan untuk kitaran bil ini. Rekod bayaran lain?';
  }

  @override
  String get subsLogAnyway => 'Rekod juga';

  @override
  String get subsLogFailed => 'Tidak dapat merekod bayaran langganan ini.';

  @override
  String subsLoggedNotice(String name) {
    return '$name direkodkan sebagai perbelanjaan';
  }

  @override
  String get subsDeleteTitle => 'Padam langganan?';

  @override
  String subsDeleteMessage(String name) {
    return '\"$name\" tidak lagi akan dijejak.';
  }

  @override
  String get subsDeleted => 'Langganan dipadamkan';

  @override
  String get subsEditTitle => 'Sunting langganan';

  @override
  String get subsNewTitle => 'Langganan baharu';

  @override
  String get subsServiceName => 'Nama perkhidmatan';

  @override
  String get subsServiceHint => 'cth. Netflix, Spotify, Gim, iCloud';

  @override
  String get subsErrName => 'Sila masukkan nama perkhidmatan';

  @override
  String get subsBillingCycle => 'Kitaran bil';

  @override
  String subsBillingDay(int day) {
    return 'Hari bil setiap bulan: $day';
  }

  @override
  String subsBillingDayA11y(int day) {
    return 'Hari bil $day setiap bulan';
  }

  @override
  String get subsBillingMonth => 'Bulan bil';

  @override
  String get subsUpdateButton => 'Kemas kini langganan';

  @override
  String get loansTitle => 'Pinjaman & wang dikongsi';

  @override
  String loansTabLent(int count) {
    return 'Dipinjamkan ($count)';
  }

  @override
  String loansTabBorrowed(int count) {
    return 'Dipinjam ($count)';
  }

  @override
  String get loansAddTooltip => 'Tambah pinjaman';

  @override
  String get loansTheyOweMe => 'Mereka berhutang';

  @override
  String get loansIOweThem => 'Saya berhutang';

  @override
  String get loansEmptyLentTitle => 'Tiada wang dipinjamkan';

  @override
  String get loansEmptyBorrowedTitle => 'Tiada wang dipinjam';

  @override
  String get loansEmptyLentSub =>
      'Jejak wang yang dipinjamkan kepada rakan atau keluarga.';

  @override
  String get loansEmptyBorrowedSub => 'Jejak wang yang anda pinjam.';

  @override
  String get loansLogLent => 'Rekod wang dipinjamkan';

  @override
  String get loansLogBorrowed => 'Rekod wang dipinjam';

  @override
  String loansDueDatePrefix(String date) {
    return 'Tarikh akhir $date';
  }

  @override
  String get loansSettled => 'Selesai';

  @override
  String loansRemainingOf(String amount) {
    return 'Baki daripada $amount';
  }

  @override
  String get loansRemainingHiddenA11y => 'Baki amaun disembunyikan';

  @override
  String loansRepaymentA11y(String name) {
    return 'Kemajuan bayaran balik dengan $name';
  }

  @override
  String get loansDeleteTitle => 'Padam pinjaman ini?';

  @override
  String loansDeleteMessage(String name) {
    return 'Pinjaman dengan $name dan sejarah bayarannya akan dibuang.';
  }

  @override
  String get loansDeleted => 'Pinjaman dipadamkan';

  @override
  String get loansRecordPayment => 'Rekod bayaran';

  @override
  String get loansNewTitle => 'Pinjaman / hutang baharu';

  @override
  String get loansSegLent => 'Saya pinjamkan (mereka berhutang)';

  @override
  String get loansSegBorrowed => 'Saya pinjam (saya berhutang)';

  @override
  String get loansContactName => 'Nama kenalan';

  @override
  String get loansContactHint => 'cth. Ahmad, Ali, Ibu';

  @override
  String get loansErrContact => 'Sila masukkan nama kenalan';

  @override
  String get loansNotesReason => 'Nota / sebab (pilihan)';

  @override
  String loansDueDateA11y(String date) {
    return 'Tarikh akhir, $date';
  }

  @override
  String get loansSelectDueDate => 'Pilih tarikh akhir';

  @override
  String loansDueLabel(String date) {
    return 'Tarikh akhir: $date';
  }

  @override
  String loansRecordTitle(String name) {
    return 'Rekod bayaran ($name)';
  }

  @override
  String get loansPaymentAmount => 'Amaun bayaran';

  @override
  String get loansPaymentNoteHint => 'Nota (cth. DuitNow, Tunai)';

  @override
  String get loansConfirmPayment => 'Sahkan bayaran';

  @override
  String loansCappedNotice(String amount) {
    return '$amount direkodkan, iaitu jumlah yang masih terhutang.';
  }

  @override
  String get billsTitle => 'Pembahagi bil';

  @override
  String get billsNewTooltip => 'Pecahan bil baharu';

  @override
  String get billsEmptyTitle => 'Tiada bil dikongsi';

  @override
  String get billsEmptySubtitle =>
      'Bahagikan bil makan, percutian berkumpulan dan barangan dapur bersama rakan.';

  @override
  String get billsSplitAction => 'Bahagi bil';

  @override
  String billsSummary(String total, String collected) {
    return 'Jumlah $total, terkumpul $collected';
  }

  @override
  String get billsSummaryHiddenA11y =>
      'Jumlah: amaun disembunyikan, Terkumpul: amaun disembunyikan';

  @override
  String get billsDeleteTitle => 'Padam bil ini?';

  @override
  String billsDeleteMessage(String title) {
    return '\"$title\" dan status bayarannya akan dibuang.';
  }

  @override
  String get billsDeleted => 'Bil dipadamkan';

  @override
  String billsCollectedA11y(String title) {
    return '$title terkumpul';
  }

  @override
  String get billsParticipantsLabel => 'Peserta:';

  @override
  String billsMarkUnpaid(String name) {
    return 'Tandakan $name belum bayar';
  }

  @override
  String billsMarkPaid(String name) {
    return 'Tandakan $name sudah bayar';
  }

  @override
  String get billsNewSheetTitle => 'Bahagi bil baharu';

  @override
  String get billsTitleLabel => 'Tajuk bil';

  @override
  String get billsTitleHint => 'cth. Makan Malam, Penginapan, Percutian';

  @override
  String get billsTotalLabel => 'Jumlah bil';

  @override
  String get billsNamesLabel => 'Peserta (dipisahkan dengan koma)';

  @override
  String get billsNamesHint => 'cth. Ali, Mei, Ravi, Saya';

  @override
  String get billsErrTitle => 'Sila masukkan tajuk bil';

  @override
  String get billsErrNames => 'Masukkan sekurang-kurangnya seorang peserta';

  @override
  String get billsCreateButton => 'Bahagi rata & cipta';

  @override
  String get assetsTitle => 'Aset & nilai bersih';

  @override
  String get assetsAddTooltip => 'Tambah aset';

  @override
  String get assetsTotalNetWorth => 'Jumlah nilai bersih';

  @override
  String get assetsBankAndCash => 'Bank & tunai';

  @override
  String get assetsTrackedAssets => 'Aset dijejak';

  @override
  String get assetsMoneyLent => 'Wang dipinjamkan';

  @override
  String get assetsDebtsOwed => 'Hutang belum dibayar';

  @override
  String get assetsEmptyTitle => 'Tiada aset direkod';

  @override
  String get assetsEmptySubtitle =>
      'Jejak pelaburan, hartanah, emas dan portfolio kripto bersama perbelanjaan harian.';

  @override
  String get assetsAddFirst => 'Tambah aset pertama';

  @override
  String assetsUpdatedMeta(String type, String date) {
    return '$type, dikemas kini $date';
  }

  @override
  String get assetsEditTooltip => 'Sunting aset';

  @override
  String get assetsDeleteTooltip => 'Padam aset';

  @override
  String get assetsDeleteTitle => 'Padam aset?';

  @override
  String assetsDeleteMessage(String name) {
    return '\"$name\" akan dibuang daripada nilai bersih anda.';
  }

  @override
  String get assetsDeleted => 'Aset dipadamkan';

  @override
  String get assetsEditTitle => 'Sunting aset';

  @override
  String get assetsNewTitle => 'Aset baharu';

  @override
  String get assetsNameLabel => 'Nama aset';

  @override
  String get assetsNameHint => 'cth. Indeks Saham, Bitcoin, Pangsapuri';

  @override
  String get assetsErrName => 'Sila masukkan nama aset';

  @override
  String get assetsErrValue => 'Masukkan nilai lebih daripada 0';

  @override
  String get assetsCurrentValue => 'Nilai semasa';

  @override
  String get assetsCategoryLabel => 'Kategori aset';

  @override
  String get assetsUpdateButton => 'Kemas kini aset';

  @override
  String get tagsTitle => 'Label, orang & tempat';

  @override
  String tagsTabLabels(int count) {
    return 'Label ($count)';
  }

  @override
  String tagsTabPeople(int count) {
    return 'Orang ($count)';
  }

  @override
  String tagsTabPlaces(int count) {
    return 'Tempat ($count)';
  }

  @override
  String get tagsEmpty =>
      'Belum ada rekod. Tambah label, orang atau tempat pada transaksi untuk melihatnya di sini.';

  @override
  String tagsTxBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tr',
    );
    return '$_temp0';
  }

  @override
  String get templatesTitle => 'Templat';

  @override
  String get templatesAddTooltip => 'Cipta templat baharu';

  @override
  String get templatesEmptyTitle => 'Tiada templat lagi';

  @override
  String get templatesEmptySubtitle =>
      'Simpan perkara yang kerap direkod seperti kopi atau makan tengah hari untuk ditambah sekali ketik.';

  @override
  String get templatesCreate => 'Cipta templat';

  @override
  String templatesAttentionBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count templat perlu perhatian. Akaun atau kategorinya telah dipadamkan.',
    );
    return '$_temp0';
  }

  @override
  String get templatesNoAccount => 'Tiada akaun';

  @override
  String get templatesNoCategory => 'Tiada kategori';

  @override
  String templatesNeedsAttentionPrefix(String issue) {
    return 'Perlu perhatian: $issue';
  }

  @override
  String templatesMoreActions(String name) {
    return 'Tindakan lain untuk $name';
  }

  @override
  String get templatesFixButton => 'Baiki templat ini';

  @override
  String templatesLogNow(String name) {
    return 'Rekod \"$name\" sekarang';
  }

  @override
  String templatesDuplicated(String name) {
    return '\"$name\" disalin';
  }

  @override
  String get templatesDeleteTitle => 'Padam templat?';

  @override
  String templatesDeleteMessage(String name) {
    return '\"$name\" akan dibuang. Transaksi yang telah direkod dengannya tidak terjejas.';
  }

  @override
  String get templatesDeleted => 'Templat dipadamkan';

  @override
  String get templatesEditTitle => 'Sunting templat';

  @override
  String get templatesNewTitle => 'Templat baharu';

  @override
  String get templatesEditorHint =>
      'Templat mengisi transaksi untuk anda supaya boleh direkod dengan sekali ketik.';

  @override
  String templatesIssueBanner(String issues) {
    return 'Templat ini perlu perhatian sebelum boleh digunakan: $issues';
  }

  @override
  String get templatesNameLabel => 'Nama templat';

  @override
  String get templatesNameHint => 'cth. Kopi pagi';

  @override
  String get templatesTypeA11y => 'Jenis transaksi';

  @override
  String get templatesPayeeLabel => 'Penerima atau penerangan (pilihan)';

  @override
  String get templatesPayeeHelper =>
      'Dipaparkan pada transaksi. Lalai kepada nama templat.';

  @override
  String get templatesNotesLabel => 'Nota (pilihan)';

  @override
  String get templatesSaveChanges => 'Simpan perubahan';

  @override
  String get templatesSaveButton => 'Simpan templat';

  @override
  String get templatesSelectorEmpty => 'Tiada templat disimpan lagi.';

  @override
  String get templatesSelectorBroken =>
      'Perlu perhatian. Buka Urus untuk membaikinya.';

  @override
  String templatesSelectorHiddenA11y(String title) {
    return '$title, amaun disembunyikan';
  }

  @override
  String get captureTitle => 'Kesan perbelanjaan';

  @override
  String get captureDisclosureTitle => 'Baca pemberitahuan bayaran?';

  @override
  String get captureDisclosureBody =>
      'Untuk mencadangkan perbelanjaan, Coinpath membaca pemberitahuan baharu pada telefon ini, termasuk semasa aplikasi ditutup, bagi mencari bayaran.\n\n• Daripada aplikasi yang anda aktifkan, ia menyimpan amaun, peniaga, nama aplikasi dan masa untuk semakan anda.\n• Daripada aplikasi bayaran baharu, ia menyimpan bayaran pertama sahaja supaya anda boleh menyemak dan memilih untuk mengaktifkannya.\n• Aplikasi mesej, SMS dan e-mel diabaikan.\n• Segalanya kekal di telefon ini. Teks pemberitahuan tidak pernah disimpan atau dihantar ke mana-mana.\n\nAnda boleh mematikannya pada bila-bila masa.';

  @override
  String get captureNotNow => 'Bukan sekarang';

  @override
  String get captureAgree => 'Setuju';

  @override
  String get captureNoAccessSettings =>
      'Telefon ini tidak menyediakan akses pemberitahuan.';

  @override
  String get captureNoAppInfo =>
      'Tidak dapat membuka tetapan maklumat aplikasi.';

  @override
  String get captureReconnected => 'Pendengar disambung semula.';

  @override
  String get captureStillPaused =>
      'Masih dijeda. Matikan dan hidupkan semula akses pemberitahuan.';

  @override
  String get captureToggleTitle => 'Baca pemberitahuan bayaran';

  @override
  String get captureToggleSubtitle =>
      'Mencadangkan perbelanjaan untuk disemak. Tiada apa ditambah secara automatik.';

  @override
  String get captureNeedAccessMsg =>
      'Benarkan akses pemberitahuan untuk melengkapkan. Jika suis kelabu, buka Maklumat aplikasi, ketik ⋮, kemudian “Benarkan tetapan terhad”.';

  @override
  String get captureOpenSettings => 'Buka tetapan';

  @override
  String get captureAppInfo => 'Maklumat aplikasi';

  @override
  String get capturePausedMsg =>
      'Pendengar dijeda oleh Android. Ketik Sambung semula, atau tetapkan Bateri kepada Tanpa had dalam Maklumat aplikasi.';

  @override
  String get captureReconnect => 'Sambung semula';

  @override
  String captureToReviewHeader(int count) {
    return 'Untuk disemak ($count)';
  }

  @override
  String get captureAppsHeader => 'Aplikasi untuk dikesan';

  @override
  String get captureNoAppsTitle => 'Tiada aplikasi lagi';

  @override
  String get captureNoAppsSubtitle =>
      'Selepas bank atau e-dompet menghantar pemberitahuan bayaran, bayaran pertamanya muncul di “Untuk disemak” dan disenaraikan di sini.';

  @override
  String get captureMissingTitle => 'Bayaran tercicir?';

  @override
  String get captureMissingSubtitle =>
      'Sesetengah telefon menghentikan aplikasi di latar belakang. Dalam Maklumat aplikasi, tetapkan Bateri kepada Tanpa had.';

  @override
  String captureSavedEnabled(String app) {
    return 'Disimpan dan $app diaktifkan.';
  }

  @override
  String captureSavedStillOff(String app) {
    return 'Disimpan. $app masih dimatikan. Aktifkannya dalam tetapan Tangkap.';
  }

  @override
  String get captureNewApp => 'Aplikasi baharu';

  @override
  String get captureMaybeRecorded => 'Mungkin sudah direkod';

  @override
  String get captureOtherCurrency => 'Mata wang lain: masukkan amaun sendiri';

  @override
  String captureDismissTooltip(String title) {
    return 'Ketepikan $title';
  }

  @override
  String captureReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bayaran untuk disemak',
    );
    return '$_temp0';
  }

  @override
  String get widgetQuickAdd => 'Tambah pantas';

  @override
  String get widgetOverview => 'Ringkasan';

  @override
  String get widgetBudgets => 'Bajet';

  @override
  String get widgetsTitle => 'Widget skrin utama';

  @override
  String get widgetsPinFallback =>
      'Tekan dan tahan skrin utama anda, kemudian pilih Widget.';

  @override
  String get widgetsIosHint =>
      'Tekan dan tahan skrin utama anda, ketik +, kemudian cari Coinpath.';

  @override
  String get widgetsAdded => 'Ditambah';

  @override
  String widgetsAddedA11y(String title) {
    return 'Widget $title berada di skrin utama anda';
  }

  @override
  String widgetsConfirmingA11y(String title) {
    return 'Mengesahkan widget $title';
  }

  @override
  String widgetsAddA11y(String title) {
    return 'Tambah widget $title ke skrin utama';
  }

  @override
  String get exportTitleDefault => 'Eksport fail';

  @override
  String get exportSaveDevice => 'Simpan ke peranti ini';

  @override
  String get exportShare => 'Kongsi';

  @override
  String exportSavedNotice(String fileName) {
    return '$fileName disimpan';
  }

  @override
  String get exportFailedNotice =>
      'Tidak dapat mengeksport fail. Sila cuba lagi.';

  @override
  String get aboutLegalTitle => 'Perihal & undang-undang';

  @override
  String get aboutPrivacyPolicy => 'Dasar Privasi';

  @override
  String get aboutTermsOfService => 'Syarat Perkhidmatan';

  @override
  String get aboutReplayIntro => 'Ulang pengenalan';

  @override
  String legalMeta(String date, int version) {
    return 'Kemas kini terakhir $date  ·  Versi $version';
  }

  @override
  String get legalContactTitle =>
      'Soalan, permintaan privasi atau pemadaman data';

  @override
  String get legalSendEmail => 'Hantar e-mel';

  @override
  String get legalCopyEmail => 'Salin alamat e-mel';

  @override
  String legalNoEmailApp(String email) {
    return 'Tiada aplikasi e-mel ditemui. Anda boleh menulis ke $email.';
  }

  @override
  String get legalEmailCopied => 'Alamat e-mel disalin';

  @override
  String get reconsentTitle => 'Kami telah mengemas kini syarat kami';

  @override
  String get reconsentBody =>
      'Sila semak Syarat Perkhidmatan dan Dasar Privasi yang dikemas kini untuk terus menggunakan Coinpath. Rekod di peranti anda tidak terjejas.';

  @override
  String get reconsentReadTerms => 'Baca Syarat Perkhidmatan';

  @override
  String get reconsentReadPrivacy => 'Baca Dasar Privasi';

  @override
  String get reconsentAccept => 'Terima dan teruskan';

  @override
  String get reconsentSaveFailed =>
      'Tidak dapat menyimpan pilihan anda. Sila cuba lagi.';

  @override
  String get onboardingSlide1Title => 'Wang anda, sepintas lalu';

  @override
  String get onboardingSlide1Body =>
      'Jejak akaun, perbelanjaan, bajet dan matlamat simpanan dalam satu lejar peribadi di telefon anda.';

  @override
  String get onboardingSlide1PreviewLabel =>
      'Contoh skrin utama: kad baki dengan pendapatan dan perbelanjaan, serta transaksi terkini';

  @override
  String get onboardingSlide2Title => 'Rekod dalam beberapa saat';

  @override
  String get onboardingSlide2Body =>
      'Jumlahkan item dengan butang kalkulator terbina, seperti 12.50 + 3.20. Simpan perbelanjaan kerap sebagai templat satu ketik.';

  @override
  String get onboardingSlide2PreviewLabel =>
      'Contoh ruangan amaun menambah dua nilai dan pintasan templat';

  @override
  String get onboardingSlide3Title => 'Peribadi sejak awal';

  @override
  String get onboardingSlide3Body =>
      'Disimpan di peranti ini. Sandaran telefon anda mungkin menyimpan salinan.';

  @override
  String get onboardingSlide3Point1 => 'Tiada akaun, iklan atau penjejakan.';

  @override
  String get onboardingSlide3Point2 =>
      'Tiada kebenaran khas diperlukan untuk rekod manual. Akses pemberitahuan pilihan hanya digunakan jika anda mengaktifkan tangkapan perbelanjaan; Coinpath tidak pernah meminta kamera, kenalan atau lokasi anda.';

  @override
  String get onboardingSlide3Point3 =>
      'Fail hanya disimpan atau dikongsi apabila anda memilih untuk menyandarkan atau mengeksport.';

  @override
  String get onboardingSlide3Point4 =>
      'Anda boleh mengeksport atau menetapkan semula data pada bila-bila masa di Tetapan.';

  @override
  String get onboardingSkip => 'Langkau';

  @override
  String get onboardingNext => 'Seterusnya';

  @override
  String get onboardingDone => 'Selesai';

  @override
  String get onboardingGetStarted => 'Mula sekarang';

  @override
  String get onboardingTickToContinue =>
      'Sahkan terma dan syarat umur untuk meneruskan.';

  @override
  String onboardingPageOf(int index, int count) {
    return 'Halaman $index daripada $count';
  }

  @override
  String get onboardingReplayAgreed =>
      'Anda telah bersetuju dengan syarat semasa.';

  @override
  String onboardingReplayAgreedOn(String date) {
    return 'Anda telah bersetuju dengan syarat semasa pada $date.';
  }

  @override
  String get onboardingSampleBadge => 'CONTOH';

  @override
  String get onboardingSampleBreakfast => 'Sarapan';

  @override
  String get onboardingSampleTrain => 'Kereta api';

  @override
  String get onboardingSampleCoffee => 'Kopi';

  @override
  String get onboardingSampleScreen => 'Skrin contoh';

  @override
  String get reorderMoveEarlier => 'Gerak ke awal';

  @override
  String get reorderMoveLater => 'Gerak ke kemudian';

  @override
  String get calcOpPlus => 'tambah';

  @override
  String get calcOpMinus => 'tolak';

  @override
  String get calcOpTimes => 'darab';

  @override
  String get calcOpDividedBy => 'bahagi';

  @override
  String get templateErrNameEmpty => 'Berikan nama untuk templat';

  @override
  String templateErrNameTooLong(int max) {
    return 'Pastikan nama tidak melebihi $max aksara';
  }

  @override
  String templateErrNameDuplicate(String name) {
    return 'Anda sudah mempunyai templat bernama \"$name\"';
  }

  @override
  String get templateErrAmountTooLarge => 'Amaun tersebut terlalu besar';

  @override
  String get templateErrNoTransfer =>
      'Pindahan tidak boleh disimpan sebagai templat';

  @override
  String get templateIssuePickAccount => 'Pilih satu akaun';

  @override
  String get templateIssueAccountDeleted =>
      'Akaun bagi templat ini telah dipadamkan. Pilih akaun lain.';

  @override
  String get templateIssuePickCategory => 'Pilih satu kategori';

  @override
  String get templateIssueCategoryDeleted =>
      'Kategori bagi templat ini telah dipadamkan. Pilih kategori lain.';

  @override
  String get templateIssuePickIncomeCategory => 'Pilih kategori pendapatan';

  @override
  String get templateIssuePickExpenseCategory => 'Pilih kategori perbelanjaan';

  @override
  String get subsErrAccountMissing =>
      'Akaun untuk langganan ini tidak lagi wujud. Sunting untuk memilih akaun lain.';

  @override
  String get subsErrCategoryInvalid =>
      'Kategori untuk langganan ini tiada atau bukan kategori perbelanjaan. Sunting untuk memilih kategori.';

  @override
  String get subsErrSaveFailed =>
      'Tidak dapat menyimpan bayaran langganan. Sila cuba lagi.';

  @override
  String get templatesErrNotFound => 'Templat tersebut tidak lagi wujud.';

  @override
  String templatesErrNeedsAttention(String name, String issue) {
    return '\"$name\" perlu perhatian: $issue';
  }

  @override
  String get templatesErrSaveFailed =>
      'Tidak dapat menyimpan transaksi ini, jadi tiada apa direkodkan.';

  @override
  String get restoreErrInconsistent =>
      'Sandaran ini tidak konsisten dan tidak dapat dipulihkan. Tiada apa yang diubah.';

  @override
  String get restoreErrSaveFailed =>
      'Sandaran tidak dapat disimpan ke peranti ini, jadi tiada apa yang diubah.';

  @override
  String get csvWarnInvoiceList =>
      'Fail ini kelihatan seperti senarai invois atau pesanan, bukan transaksi anda. Semak baris di bawah sebelum mengimport.';

  @override
  String get csvWarnMissingColumns =>
      'Fail ini tiada lajur Jenis, Akaun atau Kategori. Pastikan ini ialah transaksi anda.';

  @override
  String get pdfReportTitle => 'Laporan kewangan Coinpath';

  @override
  String get pdfAllTimeStatement => 'Penyata kewangan sepanjang masa';

  @override
  String pdfGeneratedOn(String date) {
    return 'Dijana: $date';
  }

  @override
  String get pdfNetSavings => 'Simpanan bersih';

  @override
  String get pdfAccountBalances => 'Baki akaun';

  @override
  String get pdfColAccountName => 'Nama akaun';

  @override
  String get pdfColCurrentBalance => 'Baki semasa';

  @override
  String pdfTransactionLedger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lejar Transaksi ($count rekod)',
    );
    return '$_temp0';
  }

  @override
  String get pdfColDescription => 'Penerangan';

  @override
  String consentAgreementText(String terms, String privacy) {
    return 'Saya telah membaca dan bersetuju dengan $terms dan $privacy.';
  }

  @override
  String get captureSettingsTitle => 'Tetapan tangkapan';

  @override
  String get captureDismiss => 'Ketepikan';

  @override
  String captureSaveA11y(String title) {
    return 'Simpan $title';
  }

  @override
  String captureEditA11y(String title) {
    return 'Sunting $title';
  }

  @override
  String get captureReviewAction => 'Semak';

  @override
  String captureReviewA11y(String title) {
    return 'Semak $title';
  }

  @override
  String get captureEnterAmount => 'Masukkan amaun';

  @override
  String get captureChooseCategory => 'Pilih kategori';

  @override
  String get captureChooseAccount => 'Pilih akaun';

  @override
  String captureSaveReady(int count) {
    return 'Simpan $count yang sedia';
  }

  @override
  String captureSavedOne(String title) {
    return '$title disimpan';
  }

  @override
  String captureSavedMany(int count) {
    return '$count bayaran disimpan';
  }

  @override
  String captureDismissed(String title) {
    return '$title diketepikan';
  }

  @override
  String captureDismissedNewApp(String app) {
    return 'Diketepikan. $app kekal dimatikan; hidupkannya dalam Tetapan tangkapan.';
  }

  @override
  String get captureAllCaughtUp => 'Semua sudah disemak';

  @override
  String get captureAllCaughtUpBody =>
      'Pemberitahuan bayaran baharu akan muncul di sini.';

  @override
  String get captureLoadFailed =>
      'Tidak dapat memuatkan bayaran yang ditangkap.';

  @override
  String get captureRetry => 'Cuba lagi';

  @override
  String get captureTurnOn => 'Hidupkan';

  @override
  String get captureTurnOff => 'Matikan';

  @override
  String get captureTurnOffTitle => 'Matikan tangkapan perbelanjaan?';

  @override
  String get captureTurnOffBody =>
      'Bayaran yang menunggu semakan dan pilihan aplikasi anda akan dipadamkan.';

  @override
  String get captureExpiresSoon =>
      'Akan dibuang tidak lama lagi jika tidak disemak';

  @override
  String get captureQueueFull =>
      'Senarai semakan penuh. Bayaran baharu akan menggantikan yang paling lama.';

  @override
  String captureAllowFuture(String app) {
    return 'Tangkap bayaran akan datang daripada $app';
  }

  @override
  String get csvImportedItem => 'Item diimport';

  @override
  String get csvErrNotTextCsv =>
      'Ini bukan fail CSV teks. Eksport sebagai CSV (UTF-8) dan cuba lagi.';

  @override
  String get csvErrUnclosedQuote =>
      'Nilai bertanda petik tidak ditutup, jadi fail ini rosak. Tiada apa yang diimport.';

  @override
  String csvErrTooManyRows(int rowCount, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Fail ini mempunyai $rowCount baris; hadnya ialah $limit baris setiap import. Bahagikan fail dan import secara berperingkat.',
    );
    return '$_temp0';
  }

  @override
  String csvErrTooManyRowsOverLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Fail ini mempunyai lebih daripada $limit baris; hadnya ialah $limit baris setiap import. Bahagikan fail dan import secara berperingkat.',
    );
    return '$_temp0';
  }

  @override
  String csvErrMissingRequiredColumn(String column) {
    return 'Tiada lajur $column ditemui. Baris pertama mesti mengandungi nama lajur seperti Date, Title, Amount.';
  }

  @override
  String get csvErrNoAccounts =>
      'Tiada akaun untuk diimport. Cipta satu akaun terlebih dahulu.';

  @override
  String csvErrRowExtraValues(int row) {
    return 'Baris $row: mempunyai lebih banyak nilai daripada bilangan lajur';
  }

  @override
  String csvErrRowTextTooLongOrTags(int row) {
    return 'Baris $row: teks terlalu panjang atau terlalu banyak tag';
  }

  @override
  String csvErrRowInvalidAmount(int row) {
    return 'Baris $row: amaun tiada atau bukan nombor';
  }

  @override
  String csvErrRowAmountTooLarge(int row) {
    return 'Baris $row: amaun terlalu besar dan tidak munasabah';
  }

  @override
  String csvErrRowInvalidDate(int row, String value) {
    return 'Baris $row: tarikh tidak dikenali atau tidak sah \"$value\"';
  }

  @override
  String csvErrRowInvalidTransfer(int row) {
    return 'Baris $row: pindahan memerlukan akaun destinasi lain yang sedia ada';
  }

  @override
  String get backupErrUnexpected =>
      'Fail ini mengandungi nilai yang tidak dijangka atau rosak, jadi tiada apa yang diimport.';

  @override
  String get backupErrInvalidJson => 'Fail ini bukan JSON yang sah.';

  @override
  String get backupErrNotJsonObject =>
      'Struktur fail tidak dijangka (objek JSON diperlukan).';

  @override
  String get backupErrDifferentApp => 'Sandaran ini dibuat oleh aplikasi lain.';

  @override
  String get backupErrInvalidVersion =>
      'Fail ini mempunyai nombor versi yang tidak sah.';

  @override
  String backupErrNewerSchema(int version) {
    return 'Sandaran ini datang daripada versi aplikasi yang lebih baharu (skema $version). Kemas kini aplikasi dan cuba lagi.';
  }

  @override
  String get backupErrNoData => 'Tiada data Coinpath ditemui dalam fail ini.';

  @override
  String backupErrIncomplete(String collections) {
    return 'Sandaran ini tidak lengkap (tiada $collections). Ia mungkin terpotong atau disunting, jadi tiada apa yang diimport.';
  }

  @override
  String backupErrCollectionNotList(String collection) {
    return '\"$collection\" mestilah berbentuk senarai.';
  }

  @override
  String backupErrTooManyRecords(int limit) {
    return 'Sandaran ini mengandungi terlalu banyak rekod (melebihi $limit); tiada apa yang diimport.';
  }

  @override
  String backupErrDuplicateId(String collection, String id) {
    return 'Dua $collection berkongsi id yang sama (\"$id\"); tiada apa yang diimport.';
  }

  @override
  String backupErrInvalidRecord(int record, String collection, String reason) {
    return 'Rekod #$record dalam \"$collection\" tidak sah ($reason); tiada apa yang diimport.';
  }

  @override
  String backupErrDamagedRecord(int record, String collection) {
    return 'Rekod #$record dalam \"$collection\" rosak; tiada apa yang diimport.';
  }

  @override
  String backupErrInvalidHeaderField(String field) {
    return 'Medan $field dalam sandaran ini tidak sah.';
  }

  @override
  String get backupErrNoAccounts =>
      'Sandaran ini tidak mengandungi sebarang akaun, jadi memulihkannya akan memadamkan semua data anda. Tiada apa yang diimport.';

  @override
  String get backupErrInvalidCounts =>
      'Bilangan rekod dalam fail ini tidak sah.';

  @override
  String backupErrCountMismatch(int expected, String collection, int actual) {
    return 'Fail ini menyenaraikan $expected $collection tetapi mengandungi $actual. Ia mungkin terpotong atau disunting, jadi tiada apa yang diimport.';
  }

  @override
  String backupErrOrphanAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transaksi merujuk kepada akaun yang tiada dalam sandaran ini, jadi ia tidak boleh dipulihkan dengan selamat.',
    );
    return '$_temp0';
  }

  @override
  String get backupReasonMissingId => 'id tiada';

  @override
  String get backupReasonNestedTooDeeply => 'rekod bersarang terlalu dalam';

  @override
  String backupReasonOutOfRange(String field) {
    return '$field di luar julat';
  }

  @override
  String backupReasonTooLong(String field) {
    return '$field terlalu panjang';
  }

  @override
  String backupReasonInvalidDate(String field) {
    return '$field bukan tarikh yang sah';
  }

  @override
  String backupReasonMustBeStringList(String field) {
    return '$field mestilah senarai teks';
  }

  @override
  String backupReasonMissingOrOutOfRange(String field) {
    return '$field tiada atau di luar julat';
  }

  @override
  String backupReasonMustBeGreaterThanZero(String field) {
    return '$field mestilah lebih besar daripada sifar';
  }

  @override
  String backupReasonUnknownType(String field, String value) {
    return 'jenis $field tidak dikenali \"$value\"';
  }

  @override
  String backupReasonMustBeText(String field) {
    return '$field mestilah teks';
  }

  @override
  String get backupReasonCategoryNameMissing => 'nama kategori tiada';

  @override
  String get backupReasonTransferDestination =>
      'pindahan memerlukan akaun destinasi yang berbeza';

  @override
  String backupReasonUnknownBudgetPeriod(String value) {
    return 'tempoh bajet tidak dikenali \"$value\"';
  }

  @override
  String backupReasonMustBeList(String field) {
    return '$field mestilah senarai';
  }

  @override
  String backupReasonMustBeObject(String field) {
    return '$field mestilah objek';
  }

  @override
  String get backupReasonContributionMissingId => 'sumbangan tiada id';

  @override
  String backupReasonUnknownBillingCycle(String value) {
    return 'kitaran bil tidak dikenali \"$value\"';
  }

  @override
  String get backupReasonBillingDayRange =>
      'billingDay mestilah antara 1 dan 31';

  @override
  String get backupReasonBillingMonthRange =>
      'billingMonth mestilah antara 1 dan 12';

  @override
  String backupReasonUnknownLoanType(String value) {
    return 'jenis pinjaman tidak dikenali \"$value\"';
  }

  @override
  String get backupReasonParticipantMissingId => 'peserta tiada id';

  @override
  String get backupReasonParticipantNameText => 'nama peserta mestilah teks';

  @override
  String backupReasonUnknownAssetType(String value) {
    return 'jenis aset tidak dikenali \"$value\"';
  }

  @override
  String backupReasonInvalidTemplateType(String value) {
    return 'jenis templat tidak sah \"$value\"';
  }

  @override
  String backupWarnOrphanCategoryTx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi merujuk kategori yang tiada dalam sandaran.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOrphanCategoryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajet merangkumi kategori yang tiada dalam sandaran.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnInvalidSubRef(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count langganan merujuk akaun atau kategori yang tiada dalam sandaran.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnNegativeTxAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi mempunyai amaun negatif.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOddTxDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transaksi mempunyai tarikh sebelum 1990 atau selepas 2100.',
    );
    return '$_temp0';
  }

  @override
  String startupUnreadableRecordsSkipped(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rekod yang tidak boleh dibaca ($collection) telah dilangkau.',
    );
    return '$_temp0';
  }

  @override
  String get legalEmailBodyPrompt =>
      'Terangkan soalan atau permintaan anda di sini:';

  @override
  String widgetBudgetLeft(String amount) {
    return 'Baki $amount';
  }

  @override
  String widgetBudgetOver(String amount) {
    return 'Lebih $amount';
  }

  @override
  String get widgetExpense => 'Perbelanjaan';

  @override
  String get widgetIncome => 'Pendapatan';

  @override
  String get widgetTransfer => 'Pindahan';

  @override
  String get widgetTemplates => 'Templat';

  @override
  String get widgetTotalBalance => 'Jumlah baki';

  @override
  String get widgetBudgetsTitle => 'Bajet';

  @override
  String get widgetBudgetNear => 'Hampir had';

  @override
  String get widgetBudgetOverChip => 'Melebihi';

  @override
  String get widgetNoBudgets => 'Belum ada bajet. Ketik untuk mencipta.';

  @override
  String get widgetOpenToLoad => 'Buka Coinpath untuk memuatkan data anda';

  @override
  String get widgetNewMonth =>
      'Bulan baharu · buka Coinpath untuk segar semula';

  @override
  String get widgetNewPeriod => 'Tempoh baharu · ketik untuk segar semula';

  @override
  String widgetBudgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajet',
    );
    return '$_temp0';
  }

  @override
  String widgetMoreBudgets(int count) {
    return '+$count lagi';
  }

  @override
  String widgetIncomeMonth(String month) {
    return 'Pendapatan · $month';
  }

  @override
  String widgetSpentMonth(String month) {
    return 'Belanja · $month';
  }

  @override
  String widgetNetMonth(String month) {
    return 'Bersih · $month';
  }

  @override
  String widgetNextBillLine(String name, String when, String amount) {
    return 'Bil seterusnya · $name · $when · $amount';
  }

  @override
  String get widgetRelativeToday => 'hari ini';

  @override
  String get widgetRelativeTomorrow => 'esok';

  @override
  String widgetRelativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dalam $days hari',
    );
    return '$_temp0';
  }

  @override
  String templateCopySuffix(String name) {
    return '$name salinan';
  }

  @override
  String templateCopySuffixNumbered(String name, int number) {
    return '$name salinan $number';
  }

  @override
  String get billsSelfWord => 'saya';

  @override
  String get aboutOpenSourceLicenses => 'Lesen sumber terbuka';

  @override
  String get commonLoading => 'Memuatkan';

  @override
  String get licensesTitle => 'Lesen sumber terbuka';

  @override
  String get licensesLoadError => 'Tidak dapat memuatkan lesen sumber terbuka.';

  @override
  String get licensesOtherGroup => 'Lain-lain';

  @override
  String get consentAgeConfirm =>
      'Saya mengesahkan bahawa saya berumur sekurang-kurangnya 13 tahun (atau umur minimum yang diperlukan di negara saya).';

  @override
  String get privacyTitle => 'Dasar Privasi';

  @override
  String get privacySummary =>
      'Coinpath ialah penjejak kewangan peribadi yang berfungsi sepenuhnya pada peranti anda. Ia dibangunkan dan diselenggara oleh pembangun individu yang berpangkalan di Malaysia (“kami”). Kami tidak mengendalikan pelayan untuknya, kami tidak mengumpul data anda, dan tiada akaun, iklan atau analitik.';

  @override
  String get privacyS1Heading => 'Siapa kami';

  @override
  String privacyS1P1(String email) {
    return 'Coinpath dibangunkan dan diselenggara oleh pembangun individu yang berpangkalan di Malaysia (“kami”). Anda boleh menghubungi kami di $email.';
  }

  @override
  String get privacyS2Heading => 'Perkara yang disimpan oleh Coinpath';

  @override
  String get privacyS2P1 =>
      'Semua yang anda masukkan kekal dalam pangkalan data di dalam storan peribadi aplikasi pada peranti anda. Ini termasuk:';

  @override
  String get privacyS2B1 =>
      'Akaun, baki, transaksi, kategori, tag, orang dan tempat yang anda lampirkan pada transaksi, serta nota.';

  @override
  String get privacyS2B2 =>
      'Belanjawan, matlamat simpanan, langganan dan bil, pinjaman dan hutang, pembahagian bil, aset serta templat tambah pantas.';

  @override
  String get privacyS2B3 => 'Keutamaan anda: mata wang, tema dan Mod Privasi.';

  @override
  String get privacyS2B4 =>
      'Pembayaran yang dirakam daripada pemberitahuan, jika anda mengaktifkannya: jumlah, mata wang, peniaga, nama aplikasi dan masa, serta nama aplikasi yang menghantar pemberitahuan pembayaran.';

  @override
  String get privacyS2B5 =>
      'Rekod bahawa anda telah menerima dokumen ini: versi, tarikh dan masa, pengesahan bahawa anda memenuhi keperluan umur minimum (hanya jawapan ya itu, bukan umur atau tarikh lahir anda), dan bahawa pengenalan awal telah diselesaikan.';

  @override
  String get privacyS3Heading => 'Membaca pemberitahuan (pilihan, Android)';

  @override
  String get privacyS3P1 =>
      'Rakaman perbelanjaan dimatikan sehingga anda mengaktifkannya, bersetuju dengan penerangan pada skrin dan membenarkan akses pemberitahuan dalam tetapan telefon anda. Coinpath kemudian membaca pemberitahuan baharu pada peranti anda, termasuk semasa aplikasi ditutup, untuk mencari pembayaran. Ia mengabaikan aplikasi pemesejan, SMS dan e-mel.';

  @override
  String get privacyS3P2 =>
      'Bagi aplikasi yang anda hidupkan, ia menyimpan medan yang disenaraikan di atas untuk anda semak; bagi aplikasi pembayaran yang baru dikesan, ia hanya menyimpan pembayaran pertama untuk anda semak dan membuat keputusan sama ada mahu menghidupkan aplikasi tersebut. Teks pemberitahuan tidak pernah disimpan, dan tiada apa-apa dihantar keluar dari peranti anda. Item yang dirakam dikecualikan daripada sandaran peranti, dipadam selepas anda menyemaknya atau selepas 30 hari, dan semuanya dipadam apabila anda mematikan ciri ini (semakan pendua berkod tanpa butiran boleh dibaca mungkin kekal kira-kira sehari semasa ciri ini dihidupkan). Anda juga boleh membuang akses dalam tetapan telefon anda.';

  @override
  String get privacyS4Heading => 'Perkara yang kami tidak kumpul';

  @override
  String get privacyS4P1 =>
      'Kami tidak menerima mana-mana maklumat di atas. Coinpath tidak mempunyai sistem akaun, tiada pelayan, tiada pengiklanan, tiada analitik dan tiada pelaporan ranap. Setakat versi 1.0.0 aplikasi ini langsung tidak meminta akses internet, jadi ia tidak boleh menghantar data anda ke mana-mana secara sendiri.';

  @override
  String get privacyS4P2 =>
      'Coinpath tidak mengakses lokasi, kenalan, kamera, mikrofon, foto atau pengecam pengiklanan anda.';

  @override
  String get privacyS5Heading => 'Kebenaran';

  @override
  String get privacyS5P1 =>
      'Satu-satunya akses khas yang mungkin diminta oleh Coinpath ialah akses pemberitahuan, untuk rakaman perbelanjaan pilihan yang diterangkan di atas. Apabila anda memilih untuk menyandarkan, memulihkan, mengeksport atau berkongsi laporan, pemilih fail, skrin simpan, helaian kongsi atau dialog cetak telefon anda sendiri akan dibuka. Coinpath hanya membaca fail yang anda pilih atau menulis ke tempat yang anda tentukan, dan hanya apabila anda memintanya.';

  @override
  String get privacyS6Heading => 'Sandaran, eksport dan perkongsian';

  @override
  String get privacyS6P1 =>
      'Fail sandaran (JSON), hamparan (CSV) dan laporan PDF mengandungi maklumat kewangan anda dalam bentuk boleh dibaca dan tidak disulitkan oleh Coinpath. Apabila anda menyimpan atau berkongsinya dengan aplikasi atau perkhidmatan lain, ia keluar daripada kawalan Coinpath dan dasar privasi aplikasi atau perkhidmatan tersebut akan terpakai. Sila simpan fail ini di tempat yang selamat.';

  @override
  String get privacyS6P2 =>
      'Sistem operasi telefon anda juga mungkin menyandarkan data aplikasi (contohnya melalui sandaran peranti Google atau Apple) bergantung pada tetapan peranti anda. Perkara itu diuruskan oleh anda dan pembekal peranti anda, bukan oleh kami.';

  @override
  String get privacyS7Heading => 'Menyimpan dan memadam data anda';

  @override
  String get privacyS7P1 =>
      'Data anda kekal pada peranti anda sehingga anda memadamnya. Oleh kerana kami tidak pernah menerimanya, kami tiada salinan untuk diakses, dipulangkan atau dipadam di pihak kami.';

  @override
  String get privacyS7B1 =>
      'Tetapan > Set Semula Semua Data mengosongkan rekod anda. Untuk keselamatan, ia menyimpan satu salinan pada peranti anda supaya anda boleh membuat asal tetapan semula tersebut.';

  @override
  String get privacyS7B2 =>
      'Untuk membuang semuanya, termasuk salinan tersebut, nyahpasang Coinpath atau kosongkan storannya dalam tetapan peranti anda.';

  @override
  String get privacyS7B3 =>
      'Rekod individu boleh disunting atau dipadam di dalam aplikasi pada bila-bila masa.';

  @override
  String get privacyS8Heading => 'Pilihan anda';

  @override
  String privacyS8P1(String email) {
    return 'Anda boleh melihat dan membetulkan rekod anda dalam aplikasi, mengeksportnya (Sandar Data Saya, Eksport ke Hamparan, laporan kewangan), dan memadamnya seperti yang diterangkan di atas. Jika anda mempunyai soalan atau permintaan mengenai data anda, e-mel $email.';
  }

  @override
  String get privacyS9Heading => 'Keselamatan';

  @override
  String get privacyS9P1 =>
      'Data anda disimpan dalam storan peribadi aplikasi, dilindungi oleh sistem operasi peranti anda. Coinpath tidak menambah penyulitan atau kuncinya sendiri, jadi sila gunakan kunci skrin pada peranti anda dan lindungi sebarang fail sandaran yang anda cipta.';

  @override
  String get privacyS10Heading => 'Kanak-kanak';

  @override
  String get privacyS10P1 =>
      'Coinpath ditujukan kepada pengguna yang berumur sekurang-kurangnya 13 tahun (atau umur minimum yang diperlukan di negara anda), dan kami tidak mengumpul maklumat dengan sengaja daripada sesiapa pun. Aplikasi meminta anda mengesahkan perkara ini semasa persediaan. Pengesahan itu ialah akuan kendiri dan tidak disahkan, dan aplikasi hanya menyimpan jawapan ya itu, bukan umur atau tarikh lahir anda.';

  @override
  String get privacyS11Heading => 'Perubahan kepada dasar ini';

  @override
  String get privacyS11P1 =>
      'Jika Coinpath berubah dengan cara yang menjejaskan privasi anda (contohnya, menambah penyegerakan awan atau analitik), kami akan mengemas kini dasar ini terlebih dahulu dan meminta persetujuan anda semula apabila anda membuka aplikasi seterusnya. Nombor versi dan tarikh “Kemas kini terakhir” di atas menunjukkan teks yang terpakai.';

  @override
  String get privacyS12Heading => 'Hubungi kami';

  @override
  String privacyS12P1(String email) {
    return 'Soalan, permintaan privasi atau kebimbangan: $email.';
  }

  @override
  String get termsTitle => 'Terma Perkhidmatan';

  @override
  String get termsSummary =>
      'Terma ini ialah perjanjian antara anda dan pembangun Coinpath (“kami”) bagi penggunaan aplikasi ini. Ringkasnya: Coinpath ialah alat penyimpanan rekod, data anda adalah milik anda dan kekal pada peranti anda, dan anda bertanggungjawab untuk menyandarkannya.';

  @override
  String get termsS1Heading => 'Perjanjian';

  @override
  String get termsS1P1 =>
      'Dengan menandakan kotak persetujuan dalam aplikasi dan menggunakan Coinpath, anda bersetuju dengan Terma Perkhidmatan ini dan Dasar Privasi. Jika anda tidak bersetuju, sila jangan gunakan aplikasi ini.';

  @override
  String get termsS2Heading => 'Apakah Coinpath';

  @override
  String get termsS2P1 =>
      'Coinpath ialah penjejak kewangan peribadi untuk merekod akaun, pendapatan, perbelanjaan, belanjawan, matlamat, langganan, pinjaman, aset dan bil berkongsi. Ia bukan bank, tidak bersambung dengan bank anda, dan tidak memindahkan atau menyimpan wang.';

  @override
  String get termsS3Heading => 'Bukan nasihat kewangan';

  @override
  String get termsS3P1 =>
      'Jumlah, baki, belanjawan, analitik, nilai bersih dan laporan dikira daripada maklumat yang anda masukkan dan disediakan untuk maklumat sahaja. Ia bukan nasihat kewangan, cukai, pelaburan atau undang-undang. Sila semak angka penting dengan penyata rasmi anda sebelum bergantung padanya.';

  @override
  String get termsS4Heading => 'Data anda';

  @override
  String get termsS4P1 =>
      'Anda memiliki maklumat yang anda masukkan. Kami tidak menerimanya, mengaksesnya atau menuntut sebarang hak ke atasnya. Anda bertanggungjawab atas ketepatan apa yang anda rekodkan.';

  @override
  String get termsS5Heading => 'Sandaran dan kehilangan data';

  @override
  String get termsS5P1 =>
      'Data anda hanya disimpan pada peranti anda. Ia boleh hilang jika anda menyahpasang aplikasi, menetapkan semula data, kehilangan atau menggantikan peranti anda, atau jika storan peranti gagal. Gunakan Sandar Data Saya secara berkala dan simpan fail tersebut di tempat yang selamat.';

  @override
  String get termsS5P2 =>
      'Memulihkan sandaran akan menggantikan data yang ada dalam aplikasi pada masa ini. Coinpath menyimpan satu salinan pada peranti supaya pemulihan atau tetapan semula terkini boleh dibuat asal, tetapi itu hanyalah kemudahan, bukan sandaran yang dijamin.';

  @override
  String get termsS6Heading => 'Penggunaan yang dibenarkan';

  @override
  String get termsS6P1 =>
      'Gunakan Coinpath secara sah dan untuk tujuan yang dimaksudkan. Jangan cuba mengganggu aplikasi, merosakkannya, atau menyalin, mengubah suai atau kejuruteraan songsang kecuali apabila undang-undang membenarkannya walaupun terdapat sekatan ini. Jangan menyalahgambarkan laporan yang dieksport sebagai penyata kewangan rasmi.';

  @override
  String get termsS7Heading => 'Lesen dan pemilikan';

  @override
  String get termsS7P1 =>
      'Kami memberi anda lesen peribadi, tidak eksklusif, tidak boleh dipindah milik dan boleh dibatalkan untuk memasang dan menggunakan Coinpath pada peranti anda sendiri. Aplikasi, nama dan ikonnya adalah milik kami. Komponen sumber terbuka yang digunakan dalam aplikasi kekal di bawah lesen masing-masing, yang disenaraikan dalam aplikasi di bawah Tetapan > Perihal & Undang-Undang > Lesen sumber terbuka.';

  @override
  String get termsS8Heading => 'Aplikasi percuma';

  @override
  String get termsS8P1 =>
      'Coinpath pada masa ini adalah percuma, tanpa pembelian, langganan atau iklan. Jika itu berubah, kami akan mengemas kini terma ini terlebih dahulu.';

  @override
  String get termsS9Heading => 'Ketersediaan dan perubahan';

  @override
  String get termsS9P1 =>
      'Kami boleh mengemas kini, mengubah atau berhenti menyediakan aplikasi ini. Kami akan cuba mengelakkan perubahan yang membahayakan data simpanan anda, tetapi anda harus menyimpan sandaran anda sendiri.';

  @override
  String get termsS10Heading => 'Tiada waranti';

  @override
  String get termsS10P1 =>
      'Coinpath disediakan “sebagaimana adanya” dan “sebagaimana tersedia”, tanpa sebarang waranti, setakat sepenuhnya yang dibenarkan oleh undang-undang. Kami tidak berjanji bahawa ia bebas ralat, tidak terganggu atau pengiraannya tepat bagi setiap situasi.';

  @override
  String get termsS11Heading => 'Had liabiliti';

  @override
  String get termsS11P1 =>
      'Setakat sepenuhnya yang dibenarkan oleh undang-undang, kami tidak bertanggungjawab atas sebarang kerugian tidak langsung atau turutan, kehilangan data, kehilangan keuntungan, atau keputusan yang anda buat berdasarkan aplikasi. Tiada apa-apa dalam terma ini yang mengehadkan sebarang hak atau liabiliti yang tidak boleh dihadkan oleh undang-undang, termasuk hak pengguna yang terpakai di tempat tinggal anda.';

  @override
  String get termsS12Heading => 'Umur';

  @override
  String get termsS12P1 =>
      'Anda mestilah berumur sekurang-kurangnya 13 tahun (atau umur minimum yang diperlukan di negara anda) untuk menggunakan Coinpath. Aplikasi meminta anda mengesahkan perkara ini semasa anda mula-mula menerima terma ini. Pengesahan itu ialah akuan kendiri dan tidak disahkan, dan aplikasi hanya menyimpan jawapan ya anda, bukan umur atau tarikh lahir anda. Jika anda di bawah umur dewasa di tempat tinggal anda, sila gunakannya dengan kebenaran ibu bapa atau penjaga.';

  @override
  String get termsS13Heading => 'Menamatkan terma ini';

  @override
  String get termsS13P1 =>
      'Anda boleh berhenti pada bila-bila masa dengan menyahpasang aplikasi. Kami boleh menamatkan lesen anda jika anda melanggar terma ini secara serius. Bahagian yang mengikut sifatnya perlu berterusan (seperti penafian dan had liabiliti) akan terus berkuat kuasa selepas itu.';

  @override
  String get termsS14Heading => 'Undang-undang yang mentadbir';

  @override
  String get termsS14P2 =>
      'Terjemahan Terma ini dan Dasar Privasi disediakan untuk kemudahan. Jika terjemahan berbeza daripada versi bahasa Inggeris, versi bahasa Inggeris terpakai, melainkan undang-undang di tempat anda tinggal menetapkan sebaliknya.';

  @override
  String get termsS14P1 =>
      'Terma ini ditadbir oleh undang-undang Malaysia, kecuali apabila undang-undang perlindungan pengguna mandatori di negara anda sendiri mengatasi perkara ini dan memberi anda hak tambahan.';

  @override
  String get termsS15Heading => 'Perubahan kepada terma ini';

  @override
  String get termsS15P1 =>
      'Jika kami mengubah terma ini secara bermakna, kami akan mengemas kini nombor versi dan tarikh “Kemas kini terakhir” serta meminta anda bersetuju semula apabila anda membuka aplikasi seterusnya.';

  @override
  String get termsS16Heading => 'Hubungi kami';

  @override
  String termsS16P1(String email) {
    return 'Soalan tentang terma ini: $email.';
  }

  @override
  String get budgetStatusOverLimit => 'Melebihi had';

  @override
  String get budgetStatusNearLimit => 'Hampir had';

  @override
  String get txFormHasAttachmentSubtitle =>
      'Tanda peringatan sahaja. Tiada fail dilampirkan.';

  @override
  String txFormTitleOptionalHint(String fallback) {
    return 'Pilihan (lalai: $fallback)';
  }

  @override
  String txDefaultTransferTo(String account) {
    return 'Pindahan ke $account';
  }

  @override
  String get txFormTransferNeedTwoAccounts =>
      'Tambah akaun kedua untuk merekod pindahan antara akaun.';

  @override
  String get txTileHasReceipt => 'resit disimpan';

  @override
  String txTilePersonA11y(String person) {
    return 'dengan $person';
  }

  @override
  String txTilePlaceA11y(String place) {
    return 'di $place';
  }

  @override
  String get dateYesterday => 'Semalam';

  @override
  String txFormAllCategories(int count) {
    return 'Semua kategori ($count)';
  }
}
