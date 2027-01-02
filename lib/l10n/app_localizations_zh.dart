// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Coinpath';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '删除';

  @override
  String get actionEdit => '编辑';

  @override
  String get actionDuplicate => '复制';

  @override
  String get actionSave => '保存';

  @override
  String get actionSaveChanges => '保存更改';

  @override
  String get actionOk => '确定';

  @override
  String get actionClose => '关闭';

  @override
  String get actionUndo => '撤销';

  @override
  String get actionFix => '修复';

  @override
  String get actionManage => '管理';

  @override
  String get actionExport => '导出';

  @override
  String get actionWorking => '处理中…';

  @override
  String get actionSaving => '正在保存';

  @override
  String get actionReset => '重置';

  @override
  String get actionClearAll => '全部清除';

  @override
  String get actionCopy => '复制';

  @override
  String get actionAdd => '添加';

  @override
  String get actionDiscard => '放弃';

  @override
  String get amountHidden => '金额已隐藏';

  @override
  String get fieldAmount => '金额';

  @override
  String get makePositive => '转为正数';

  @override
  String get makeNegative => '转为负数';

  @override
  String clearField(String label) {
    return '清除$label';
  }

  @override
  String colorSwatchLabel(int index, int total) {
    return '颜色 $index / $total';
  }

  @override
  String iconOptionLabel(int index, int total) {
    return '图标 $index / $total';
  }

  @override
  String get bootstrapErrorTitle => '无法打开本地数据库';

  @override
  String get bootstrapErrorBody => 'Coinpath 无法从此设备加载数据。请检查可用存储空间后重试。';

  @override
  String get bootstrapErrorBodyRetry => '仍无法打开本地存储。请检查可用存储空间后重试。';

  @override
  String get bootstrapRetry => '重试';

  @override
  String get bootstrapRetrying => '重试中…';

  @override
  String get navHome => '首页';

  @override
  String get navActivity => '明细';

  @override
  String get navBudgets => '预算';

  @override
  String get navAnalytics => '统计';

  @override
  String get navMore => '更多';

  @override
  String get newTransactionTooltip => '新建交易';

  @override
  String get widgetActionFailed => '无法完成该小组件操作。';

  @override
  String get saveFailedNotice => '上一次更改保存失败，当前显示设备已保存的数据。';

  @override
  String get languageSettingsTitle => '语言';

  @override
  String settingsLanguageRowSubtitleSystem(String language) {
    return '跟随系统（$language）';
  }

  @override
  String get languageSectionAutomatic => '自动';

  @override
  String get languageSectionLanguages => '语言';

  @override
  String get languageSystemDefault => '跟随系统';

  @override
  String languageSystemDefaultSubtitle(String language) {
    return '当前跟随设备：$language';
  }

  @override
  String get languagePreviewTitle => '实时预览';

  @override
  String get languagePreviewDateLabel => '示例日期';

  @override
  String get languagePreviewAmountLabel => '示例金额';

  @override
  String languageCurrencyIndependenceNote(String code, String symbol) {
    return '显示语言不会更改你所选的货币（$code · $symbol）。';
  }

  @override
  String languageSelectedA11y(String language) {
    return '$language，已选择';
  }

  @override
  String get languageNameEn => '英语';

  @override
  String get languageNameMs => '马来语';

  @override
  String get languageNameTa => '泰米尔语';

  @override
  String get languageNameZhHans => '简体中文';

  @override
  String get languageNameZhHant => '繁体中文';

  @override
  String get txTypeExpense => '支出';

  @override
  String get txTypeIncome => '收入';

  @override
  String get txTypeTransfer => '转账';

  @override
  String get accountTypeBank => '银行账户';

  @override
  String get accountTypeCash => '现金';

  @override
  String get accountTypeCreditCard => '信用卡';

  @override
  String get accountTypeWallet => '电子钱包';

  @override
  String get accountTypeSavings => '储蓄';

  @override
  String get accountTypeInvestment => '投资';

  @override
  String get accountDefaultCash => '现金';

  @override
  String get budgetPeriodDaily => '每日';

  @override
  String get budgetPeriodWeekly => '每周';

  @override
  String get budgetPeriodMonthly => '每月';

  @override
  String get budgetPeriodYearly => '每年';

  @override
  String get billingCycleMonthly => '每月';

  @override
  String get billingCycleYearly => '每年';

  @override
  String get loanTypeLent => '借出（应收）';

  @override
  String get loanTypeBorrowed => '借入（应付）';

  @override
  String get assetTypeStocks => '股票与 ETF';

  @override
  String get assetTypeCrypto => '加密货币';

  @override
  String get assetTypeRealEstate => '房产';

  @override
  String get assetTypeCashEquivalent => '定期存款 / 债券';

  @override
  String get assetTypeVehicle => '车辆';

  @override
  String get assetTypeGold => '黄金与大宗商品';

  @override
  String get assetTypeOther => '其他资产';

  @override
  String get catFood => '餐饮美食';

  @override
  String get catGroceries => '日用买菜';

  @override
  String get catTransport => '交通出行';

  @override
  String get catShopping => '购物消费';

  @override
  String get catEntertainment => '休闲娱乐';

  @override
  String get catUtilities => '水电账单';

  @override
  String get catHealth => '医疗健康';

  @override
  String get catOther => '其他';

  @override
  String get catSalary => '工资薪水';

  @override
  String get catFreelance => '自由职业与副业';

  @override
  String get catInvestment => '股息与利息';

  @override
  String get catOtherIncome => '其他收入';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '欧元';

  @override
  String get currencyGbp => '英镑';

  @override
  String get currencyInr => '印度卢比';

  @override
  String get currencyJpy => '日元';

  @override
  String get currencyCad => '加元';

  @override
  String get currencyAud => '澳元';

  @override
  String get currencySgd => '新加坡元';

  @override
  String get currencyMyr => '马来西亚林吉特';

  @override
  String get currencyIdr => '印尼盾';

  @override
  String get currencyBrl => '巴西雷亚尔';

  @override
  String get collectionAccounts => '账户';

  @override
  String get collectionCategories => '分类';

  @override
  String get collectionTransactions => '交易';

  @override
  String get collectionBudgets => '预算';

  @override
  String get collectionGoals => '目标';

  @override
  String get collectionSubscriptions => '订阅';

  @override
  String get collectionLoans => '借贷';

  @override
  String get collectionBillSplits => 'AA 账单';

  @override
  String get collectionAssets => '资产';

  @override
  String get collectionTemplates => '模板';

  @override
  String countAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个账户',
    );
    return '$_temp0';
  }

  @override
  String countCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
    );
    return '$_temp0';
  }

  @override
  String countTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String countBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算',
    );
    return '$_temp0';
  }

  @override
  String countGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个目标',
    );
    return '$_temp0';
  }

  @override
  String countSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项订阅',
    );
    return '$_temp0';
  }

  @override
  String countLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔借贷',
    );
    return '$_temp0';
  }

  @override
  String countBillSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 份AA账单',
    );
    return '$_temp0';
  }

  @override
  String countAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
    );
    return '$_temp0';
  }

  @override
  String countTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模板',
    );
    return '$_temp0';
  }

  @override
  String get homeDisablePrivacy => '关闭隐私模式';

  @override
  String get homeEnablePrivacy => '开启隐私模式';

  @override
  String get homeBudgetHealth => '预算概览';

  @override
  String get homeViewAll => '查看全部';

  @override
  String get homeRecentTransactions => '近期交易';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeNoTransactions => '暂无交易，记录你的第一笔支出或收入即可开始。';

  @override
  String get homeQuickTemplate => '模板';

  @override
  String homeLoggedTemplate(String name) {
    return '已记录“$name”';
  }

  @override
  String get homeTemplateLogError => '无法记录该模板。';

  @override
  String homeRolloverLabel(String amount) {
    return '结转：$amount';
  }

  @override
  String get homeRolloverHiddenA11y => '结转：金额已隐藏';

  @override
  String homeBudgetUsedA11y(String name) {
    return '$name预算使用进度';
  }

  @override
  String homeSpentLabel(String amount) {
    return '已支出：$amount';
  }

  @override
  String get homeSpentHiddenA11y => '已支出：金额已隐藏';

  @override
  String homeLimitLabel(String amount) {
    return '限额：$amount';
  }

  @override
  String get homeLimitHiddenA11y => '限额：金额已隐藏';

  @override
  String get homeEstimatedNetWorth => '估算净资产';

  @override
  String get homeNetWorthFormula => '资产 + 余额 - 负债';

  @override
  String get carouselTotalBalance => '总余额';

  @override
  String get carouselAllAccounts => '全部账户';

  @override
  String carouselCardOf(String title, int index, int count) {
    return '$title，第 $index / $count 张卡片';
  }

  @override
  String get carouselNextCard => '下一张卡片';

  @override
  String get carouselPrevCard => '上一张卡片';

  @override
  String carouselShowTitle(String title) {
    return '显示$title';
  }

  @override
  String carouselExcludedSuffix(int count) {
    return '（$count 个不计入）';
  }

  @override
  String get carouselMoneyIn => '流入';

  @override
  String get carouselMoneyOut => '流出';

  @override
  String get carouselNotInTotal => '不计入总计';

  @override
  String get carouselNotInTotalTooltip => '此账户不计入总余额';

  @override
  String carouselOpenAccountHint(String name) {
    return '打开$name的交易明细';
  }

  @override
  String get txTitle => '明细';

  @override
  String get txAddTooltip => '添加交易';

  @override
  String get txExportTooltip => '将筛选后的交易导出为表格';

  @override
  String get txExportEmpty => '没有可导出的交易';

  @override
  String get txExportTitle => '导出交易';

  @override
  String get txSearchLabel => '搜索交易';

  @override
  String get txSearchHint => '搜索标题、标签、人物、地点、分类…';

  @override
  String get txClearSearch => '清除搜索';

  @override
  String txRemoveFilterTooltip(String label) {
    return '移除筛选：$label';
  }

  @override
  String txResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条结果',
    );
    return '$_temp0';
  }

  @override
  String get txInPrefix => '收入：';

  @override
  String get txOutPrefix => '支出：';

  @override
  String get txNoMatchingTitle => '无匹配交易';

  @override
  String get txNoMatchingSubtitle => '没有符合当前搜索和筛选条件的记录。';

  @override
  String get txClearSearchAndFilters => '清除搜索和筛选';

  @override
  String get txEmptyTitle => '暂无交易';

  @override
  String get txEmptySubtitle => '你的收入、支出和转账记录将显示在这里。';

  @override
  String get txOpenFilters => '打开筛选';

  @override
  String txOpenFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '筛选，已应用 $count 项。打开筛选',
    );
    return '$_temp0';
  }

  @override
  String get txTileAccountFallback => '账户';

  @override
  String get txTileCategoryFallback => '分类';

  @override
  String get txTileTo => '转至';

  @override
  String get txTileRecurring => '定期';

  @override
  String get txTileOpenHint => '打开编辑交易';

  @override
  String get sortNewest => '最新优先';

  @override
  String get sortOldest => '最早优先';

  @override
  String get sortHighest => '金额从高到低';

  @override
  String get sortLowest => '金额从低到高';

  @override
  String get datePresetAllTime => '全部时间';

  @override
  String get datePresetToday => '今天';

  @override
  String get datePresetThisWeek => '本周';

  @override
  String get datePresetThisMonth => '本月';

  @override
  String get datePresetLastMonth => '上月';

  @override
  String get datePresetLast3Months => '近 3 个月';

  @override
  String get datePresetThisYear => '今年';

  @override
  String get datePresetCustom => '自定义日期';

  @override
  String get filterRecurringChip => '定期';

  @override
  String get filterAttachmentChip => '含附件';

  @override
  String get filterTitle => '筛选';

  @override
  String get filterCloseTooltip => '不应用并关闭';

  @override
  String get filterSortBy => '排序方式';

  @override
  String get filterType => '类型';

  @override
  String get filterTypeHint => '不选则显示全部类型。';

  @override
  String get filterDate => '日期';

  @override
  String get filterSelectDates => '选择日期';

  @override
  String get filterChangeDates => '更改日期';

  @override
  String get filterAmount => '金额';

  @override
  String get filterAmountHint => '留空表示不限制。';

  @override
  String get filterMinimum => '最小金额';

  @override
  String get filterMaximum => '最大金额';

  @override
  String get filterMinGtMaxError => '最小金额不能大于最大金额';

  @override
  String get filterAccounts => '账户';

  @override
  String get filterCategories => '分类';

  @override
  String get filterLabels => '标签';

  @override
  String get filterPeople => '人物';

  @override
  String get filterPlaces => '地点';

  @override
  String get filterMore => '更多';

  @override
  String get filterRecurringOnly => '仅定期交易';

  @override
  String get filterRecurringOnlySubtitle => '标记为定期重复的交易';

  @override
  String get filterAttachmentOnly => '仅含附件';

  @override
  String get filterNoMatches => '暂无符合条件的交易。';

  @override
  String filterShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '显示 $count 条结果',
    );
    return '$_temp0';
  }

  @override
  String get txFormNewTitle => '新建交易';

  @override
  String get txFormEditTitle => '编辑交易';

  @override
  String get txFormDeleteTooltip => '删除交易';

  @override
  String get txFormDeleteTitle => '删除交易？';

  @override
  String get txFormDeleteMessage => '这将删除此交易并更新账户余额。你可以短暂通过下方提示撤销此操作。';

  @override
  String get txFormDeleted => '交易已删除';

  @override
  String get txFormDiscardTitle => '放弃更改？';

  @override
  String get txFormDiscardMessage => '未保存的交易详情将会丢失。';

  @override
  String get txFormTitlePayee => '标题 / 商家';

  @override
  String get txFormTitlePayeeA11y => '标题或商家';

  @override
  String get txFormTitleHint => '例如：咖啡、工资、超市';

  @override
  String get txFormCategory => '分类';

  @override
  String get txFormAccount => '账户';

  @override
  String get txFormSourceAccount => '转出账户';

  @override
  String get txFormDestAccount => '转入账户';

  @override
  String txFormDateA11y(String date) {
    return '交易日期，$date';
  }

  @override
  String txFormTimeA11y(String time) {
    return '交易时间，$time';
  }

  @override
  String get txFormAdditionalDetails => '更多详情（人物、地点、标签、备注）';

  @override
  String get txFormNotes => '备注';

  @override
  String get txFormNotesHint => '添加说明或备注…';

  @override
  String get txFormPerson => '人物';

  @override
  String get txFormPersonHint => '人物（例如：小李）';

  @override
  String get txFormPlace => '地点';

  @override
  String get txFormPlaceHint => '地点（例如：机场）';

  @override
  String get txFormNewTag => '新标签';

  @override
  String get txFormAddTagHint => '添加标签（例如：工作、旅行）';

  @override
  String get txFormAddTagTooltip => '添加标签';

  @override
  String get txFormHasAttachment => '已保留收据';

  @override
  String get txFormRapidTitle => '连续记账模式';

  @override
  String get txFormRapidSubtitle => '保留日期、账户和分类，方便连续记录';

  @override
  String get txFormSaveAsTemplate => '存为模板';

  @override
  String get txFormTemplateSaved => '模板已保存';

  @override
  String get txFormSaveAndAdd => '保存并再记一笔';

  @override
  String get txFormSaveTransaction => '保存交易';

  @override
  String get txFormSavedNext => '已保存，可继续记录下一笔。';

  @override
  String txFormTypeA11y(String type) {
    return '$type交易类型';
  }

  @override
  String get txErrEnterTitle => '请输入标题或商家';

  @override
  String get txErrInvalidCalc => '计算式无效（请检查是否除以零）';

  @override
  String get txErrEnterAmount => '请输入大于 0 的金额';

  @override
  String get txErrSelectAccount => '请选择账户';

  @override
  String get txErrSelectDestAccount => '请选择转入账户';

  @override
  String get txErrSameAccount => '转出与转入账户不能相同';

  @override
  String get calcNextNumber => '下一个数字';

  @override
  String get calcRemoveLast => '撤销上一步';

  @override
  String get calcClearAmount => '清除金额';

  @override
  String get calcResultPrefix => '结果：';

  @override
  String get calcInvalid => '计算无效';

  @override
  String calcCalculationA11y(String expr) {
    return '计算式：$expr';
  }

  @override
  String calcThenOp(String op) {
    return '然后$op';
  }

  @override
  String get calcEqualsA11y => '计算结果';

  @override
  String calcAddAmountA11y(int value) {
    return '加 $value';
  }

  @override
  String get budgetsTitle => '预算';

  @override
  String get budgetsAddTooltip => '添加预算';

  @override
  String get budgetsNewTooltip => '新建预算';

  @override
  String get budgetsEmptyTitle => '暂无预算';

  @override
  String get budgetsEmptySubtitle => '创建预算以控制支出，并支持余额结转。';

  @override
  String get budgetsCreate => '创建预算';

  @override
  String get budgetsEditTitle => '编辑预算';

  @override
  String get budgetsDeleteTooltip => '删除预算';

  @override
  String get budgetsDeleteTitle => '删除预算？';

  @override
  String budgetsDeleteMessage(String name) {
    return '“$name”将被移除，不影响已有交易。';
  }

  @override
  String get budgetsDeleted => '预算已删除';

  @override
  String get budgetsOverBudget => '已超支';

  @override
  String get budgetsSpent => '已支出';

  @override
  String get budgetsRemaining => '剩余';

  @override
  String get budgetsEffectiveLimit => '有效限额';

  @override
  String budgetsCarriedOver(String amount) {
    return '上期结转：$amount';
  }

  @override
  String get budgetsCarriedOverHiddenA11y => '上期结转：金额已隐藏';

  @override
  String budgetsOverspentLast(String amount) {
    return '上期超支：$amount';
  }

  @override
  String get budgetsOverspentLastHiddenA11y => '上期超支：金额已隐藏';

  @override
  String get budgetsNameLabel => '预算名称';

  @override
  String get budgetsNameHint => '例如：餐饮、娱乐、买菜';

  @override
  String get budgetsLimitLabel => '支出限额';

  @override
  String get budgetsPeriodLabel => '预算周期';

  @override
  String get budgetsRolloverTitle => '启用余额结转';

  @override
  String get budgetsRolloverSubtitle => '将未使用金额结转至下期，或扣除超支金额';

  @override
  String get budgetsInitialRollover => '初始结转余额（可正可负）';

  @override
  String get budgetsIncludedCategories => '包含分类';

  @override
  String get budgetsAllCategoriesHint => '不选则默认包含全部支出分类';

  @override
  String budgetsOrphanCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已清除 $count 个失效的分类筛选，保存后生效。',
    );
    return '$_temp0';
  }

  @override
  String get budgetsErrName => '请输入预算名称';

  @override
  String get budgetsErrLimit => '请输入大于 0 的预算限额';

  @override
  String get analyticsTitle => '统计与报告';

  @override
  String get analyticsExportPdfTooltip => '导出 PDF 报表';

  @override
  String get analyticsCreatingPdf => '正在生成 PDF';

  @override
  String get analyticsPdfFailed => '无法生成 PDF，请重试。';

  @override
  String get analyticsExportPdfTitle => '导出 PDF 报表';

  @override
  String get analyticsPeriodThisMonth => '本月';

  @override
  String get analyticsPeriodLast3Months => '近 3 个月';

  @override
  String get analyticsPeriodThisYear => '今年';

  @override
  String get analyticsPeriodAllTime => '全部时间';

  @override
  String get analyticsTotalIncome => '总收入';

  @override
  String get analyticsTotalExpense => '总支出';

  @override
  String get analyticsNetCashFlow => '净现金流';

  @override
  String get analyticsTrendTitle => '收支对比';

  @override
  String get analyticsLegendIn => '收入';

  @override
  String get analyticsLegendOut => '支出';

  @override
  String analyticsTrendA11y(String summary) {
    return '近 6 个月收支对比。$summary';
  }

  @override
  String analyticsTrendMonthHidden(String month) {
    return '$month：收入已隐藏，支出已隐藏';
  }

  @override
  String analyticsTrendMonth(String month, String income, String expense) {
    return '$month：收入$income，支出$expense';
  }

  @override
  String get analyticsSpendingByCategory => '分类支出';

  @override
  String get analyticsNoExpenses => '该时间段内暂无支出记录。';

  @override
  String get analyticsPdfBannerTitle => '导出财务报表';

  @override
  String get analyticsPdfBannerSubtitle => '生成可打印的 PDF，含账户余额和交易明细。';

  @override
  String get moreTitle => '更多功能';

  @override
  String get moreAccounts => '账户';

  @override
  String moreAccountsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个银行、现金与信用卡',
    );
    return '$_temp0';
  }

  @override
  String get moreCategories => '分类';

  @override
  String moreCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
    );
    return '$_temp0';
  }

  @override
  String get moreGoals => '储蓄目标';

  @override
  String moreGoalsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个目标',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptions => '订阅与账单';

  @override
  String moreSubscriptionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项定期服务',
    );
    return '$_temp0';
  }

  @override
  String get moreTemplates => '模板';

  @override
  String get moreTemplatesEmptySub => '一键记录常买项目';

  @override
  String moreTemplatesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个快捷模板',
    );
    return '$_temp0';
  }

  @override
  String moreTemplatesAttentionSub(int total, int broken) {
    return '$total 个模板 • $broken 个待处理';
  }

  @override
  String get moreLoans => '借贷记录';

  @override
  String moreLoansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔未结清',
    );
    return '$_temp0';
  }

  @override
  String get moreBillSplitter => 'AA 分账';

  @override
  String moreBillSplitterSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 份多人账单',
    );
    return '$_temp0';
  }

  @override
  String get moreAssets => '资产与净资产';

  @override
  String moreAssetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
    );
    return '$_temp0';
  }

  @override
  String get moreTags => '标签、人物与地点';

  @override
  String moreTagsSub(int tags, int people) {
    return '$tags 个标签，$people 位联系人';
  }

  @override
  String get moreWidgets => '主屏幕小组件';

  @override
  String get moreSettings => '设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSectionAppearance => '外观';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsSectionPreferences => '偏好设置';

  @override
  String get settingsPrimaryCurrency => '主货币';

  @override
  String get settingsPrivacyMode => '隐私模式';

  @override
  String get settingsExpenseCapture => '自动记账提醒';

  @override
  String get settingsExpenseCaptureSub => '从支付通知中建议记录支出';

  @override
  String get settingsSectionBackup => '备份与恢复';

  @override
  String get settingsBackupData => '备份我的数据';

  @override
  String get settingsBackupDataSub => '完整备份（JSON），可用于恢复全部数据。';

  @override
  String get settingsRestoreData => '从备份恢复';

  @override
  String get settingsRestoreDataSub => 'JSON 备份将替换现有数据；CSV 文件将追加交易。';

  @override
  String get settingsExportCsv => '导出为电子表格';

  @override
  String get settingsExportCsvSub => '仅交易记录（CSV），非完整备份。';

  @override
  String get settingsUndoRestore => '撤销上次恢复 / 重置';

  @override
  String get settingsUndoRestoreTitle => '撤销上次恢复 / 重置？';

  @override
  String get settingsUndoRestoreMessage => '这将把当前数据恢复为操作前的状态。';

  @override
  String get settingsRestoringPrev => '正在恢复先前数据…';

  @override
  String get settingsPrevRestored => '已恢复先前数据。';

  @override
  String get settingsNothingToUndo => '没有可撤销的操作。';

  @override
  String get settingsSectionAbout => '关于';

  @override
  String get settingsAboutLegal => '关于与法律信息';

  @override
  String get settingsSectionDanger => '危险操作';

  @override
  String get settingsResetAll => '重置所有数据';

  @override
  String get settingsResetTitle => '确定重置所有数据？';

  @override
  String get settingsResetMessage =>
      '所有账户、交易、预算、目标及其他账本记录将被清空。清空后可立即撤销账本记录，但通知捕获队列和已批准应用会立即清除。';

  @override
  String get settingsResetConfirm => '全部重置';

  @override
  String get settingsResetting => '正在重置数据…';

  @override
  String get settingsResetFailed => '无法重置数据，未清空任何内容。';

  @override
  String get settingsResetDone => '所有数据已重置。';

  @override
  String get settingsPreparingBackup => '正在准备备份…';

  @override
  String get settingsBackupFailed => '无法准备备份文件，请重试。';

  @override
  String get settingsBackupShareTitle => '备份你的数据';

  @override
  String get settingsPreparingCsv => '正在准备电子表格…';

  @override
  String get settingsCsvFailed => '无法准备电子表格，请重试。';

  @override
  String get settingsCsvShareTitle => '导出为电子表格';

  @override
  String settingsAndMore(int count) {
    return '…以及其他 $count 项';
  }

  @override
  String get settingsFileTooLarge => '文件过大，无法导入（超过 30 MB）。';

  @override
  String get settingsInvalidFileExt => '请选择 .json 备份文件或 .csv 表格文件。';

  @override
  String get settingsReadingFile => '正在读取文件…';

  @override
  String get settingsCorruptUtf8 => '该备份文件已损坏或不是有效的 UTF-8 文本。';

  @override
  String get settingsImportFailed => '无法导入此文件，请重试。';

  @override
  String get settingsCheckingBackup => '正在检查备份…';

  @override
  String settingsRestoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String get settingsReplaceAllTitle => '替换所有数据？';

  @override
  String get settingsRestoreConfirm => '恢复';

  @override
  String get settingsRestoring => '正在恢复数据…';

  @override
  String get settingsRestoreSuccess => '备份恢复成功。';

  @override
  String get settingsRestoredWithNotes => '已恢复（含提示）';

  @override
  String get settingsReadingCsv => '正在读取 CSV…';

  @override
  String settingsCsvDupes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行已存在，已跳过。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行未识别账户名，已使用首个账户。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行未识别分类名，已使用默认分类。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行无日期，将记为今天。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvSignInferred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行无类型，已根据正负号判断收支。',
    );
    return '$_temp0';
  }

  @override
  String get settingsCsvSignUnavailable => '部分行无类型且金额符号相同，已作为支出导入。';

  @override
  String get settingsCsvNothingNew => '没有新数据可导入：这些行已存在。';

  @override
  String get settingsCsvEmpty => '没有可导入的交易。';

  @override
  String get settingsImportNotes => '导入说明';

  @override
  String get settingsImporting => '正在导入…';

  @override
  String get settingsImportSaveFailed => '无法保存导入的交易，未添加任何内容，请重试。';

  @override
  String settingsImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 笔交易。',
    );
    return '$_temp0';
  }

  @override
  String get restoreSummaryContains => '此备份包含：';

  @override
  String restoreSummaryContainsDate(String date) {
    return '此备份创建于 $date，包含：';
  }

  @override
  String get restoreSummaryReplace => '它将替换你当前的数据：';

  @override
  String restoreSummaryCarriedOver(String items) {
    return '此旧版备份不包含$items，因此将保留你现有的记录。';
  }

  @override
  String get restoreSummaryUndoNote => '当前数据会先被保存，之后可在设置中撤销。';

  @override
  String get restoreSummaryNothing => '无记录';

  @override
  String csvPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 笔交易？',
    );
    return '$_temp0';
  }

  @override
  String get csvTotalExpenses => '支出合计';

  @override
  String get csvTotalIncome => '收入合计';

  @override
  String get csvTotalTransfers => '转账合计';

  @override
  String get csvHideAmounts => '隐藏金额';

  @override
  String get csvShowAmounts => '显示金额';

  @override
  String csvPreviewHiddenA11y(String title) {
    return '$title，金额已隐藏';
  }

  @override
  String csvSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将跳过 $count 行。',
    );
    return '$_temp0';
  }

  @override
  String csvDupesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已略过 $count 条重复项。',
    );
    return '$_temp0';
  }

  @override
  String csvNoDateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行无日期，将记为今天。',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultAccNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行使用首个账户。',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultCatNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行使用默认分类。',
    );
    return '$_temp0';
  }

  @override
  String get csvNoTypeExpense => '无类型的行将作为支出添加。';

  @override
  String get csvUndoRightAfter => '导入后可立即撤销。';

  @override
  String csvImportButton(int count) {
    return '导入 $count 笔';
  }

  @override
  String get accountsTitle => '账户';

  @override
  String get accountsAddTooltip => '添加账户';

  @override
  String get accountsExcludedBadge => '不计入';

  @override
  String get accountsDeleteTitle => '删除账户？';

  @override
  String accountsDeleteMessage(String name) {
    return '“$name”将被移除。仍有关联交易的账户无法删除。';
  }

  @override
  String get accountsDeleted => '账户已删除';

  @override
  String get accountsEditTitle => '编辑账户';

  @override
  String get accountsNewTitle => '新建账户';

  @override
  String get accountsNameLabel => '账户名称';

  @override
  String get accountsNameHint => '例如：招商银行、现金钱包';

  @override
  String get accountsErrName => '请输入账户名称';

  @override
  String get accountsCurrentBalance => '当前余额';

  @override
  String get accountsInitialBalance => '初始余额';

  @override
  String get accountsTypeLabel => '账户类型';

  @override
  String get accountsColorAccent => '强调色';

  @override
  String get accountsExcludeSwitch => '不计入总余额';

  @override
  String get accountsUpdateButton => '更新账户';

  @override
  String get accountsMinOneRequired => '至少需要保留一个账户。';

  @override
  String accountsStillInUse(String usage) {
    return '此账户仍被 $usage 使用，请先转移或删除相关记录。';
  }

  @override
  String get categoriesTitle => '分类';

  @override
  String get categoriesAddTooltip => '添加分类';

  @override
  String get categoriesEditTitle => '编辑分类';

  @override
  String get categoriesNewTitle => '新建分类';

  @override
  String get categoriesNameLabel => '分类名称';

  @override
  String get categoriesNameHint => '例如：买菜、健身、工资';

  @override
  String get categoriesErrName => '请输入分类名称';

  @override
  String get categoriesErrDuplicate => '该分类名称已存在';

  @override
  String get categoriesSelectIcon => '选择图标';

  @override
  String get categoriesColorPalette => '颜色';

  @override
  String get categoriesUpdateButton => '更新分类';

  @override
  String get categoriesDeleteAction => '删除分类';

  @override
  String get categoriesDeleteTitle => '删除分类？';

  @override
  String categoriesDeleteMessage(String name, String fallback) {
    return '使用“$name”的交易、预算、订阅和模板将移至“$fallback”。';
  }

  @override
  String get categoriesCannotDeleteDefault => '这是默认兜底分类，无法删除。';

  @override
  String get goalsTitle => '储蓄目标';

  @override
  String get goalsNewTooltip => '新建目标';

  @override
  String get goalsEmptyTitle => '暂无储蓄目标';

  @override
  String get goalsEmptySubtitle => '为应急基金、旅行或大额消费设定目标吧！';

  @override
  String get goalsCreate => '创建目标';

  @override
  String get goalsEditTitle => '编辑目标';

  @override
  String get goalsNewTitle => '新建储蓄目标';

  @override
  String get goalsDeleteTooltip => '删除目标';

  @override
  String get goalsDeleteTitle => '删除目标？';

  @override
  String goalsDeleteMessage(String name) {
    return '删除“$name”？删除后可立即撤销。';
  }

  @override
  String goalsDeleted(String name) {
    return '已删除“$name”';
  }

  @override
  String goalsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 天',
      zero: '今日到期',
    );
    return '$_temp0';
  }

  @override
  String get goalsPastDue => '已过目标日期';

  @override
  String get goalsEditTooltip => '编辑目标';

  @override
  String goalsSavedA11y(String name) {
    return '$name已存进度';
  }

  @override
  String get goalsSavedLabel => '已存';

  @override
  String get goalsTargetLabel => '目标';

  @override
  String get goalsAddFunds => '存入资金';

  @override
  String goalsContributeTitle(String name) {
    return '存入“$name”';
  }

  @override
  String get goalsAmountToAdd => '存入金额';

  @override
  String get goalsNoteOptional => '备注（可选）';

  @override
  String goalsAddedFunds(String amount, String name) {
    return '已向 $name 存入 $amount。';
  }

  @override
  String get goalsNameLabel => '目标名称';

  @override
  String get goalsNameHint => '例如：应急基金、新电脑、旅行';

  @override
  String get goalsTargetAmount => '目标金额';

  @override
  String get goalsCurrentSaved => '当前已存';

  @override
  String get goalsStartingAmount => '初始金额';

  @override
  String get goalsTargetDate => '目标日期';

  @override
  String goalsTargetDateA11y(String date) {
    return '目标日期，$date';
  }

  @override
  String get goalsNotesHint => '备注或心愿…';

  @override
  String get goalsErrName => '请输入目标名称';

  @override
  String get goalsErrTarget => '目标金额必须大于 0';

  @override
  String get errAmountGtZero => '请输入大于 0 的金额';

  @override
  String get subsTitle => '订阅与账单';

  @override
  String get subsAddTooltip => '添加订阅';

  @override
  String get subsMonthlyBurnRate => '月均开销';

  @override
  String subsActiveCount(int count) {
    return '$count 项进行中';
  }

  @override
  String get subsPausedBadge => '已暂停';

  @override
  String get subsEmptyTitle => '暂无订阅';

  @override
  String get subsEmptySubtitle => '一站式追踪视频会员、健身卡及续费提醒。';

  @override
  String subsDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后到期',
      one: '明日到期',
      zero: '今日到期',
    );
    return '$_temp0';
  }

  @override
  String get subsPaidCycle => '本周期已付';

  @override
  String get subsNeedsAttention => '待处理：账户或支出分类已缺失，点击修复。';

  @override
  String subsActiveA11y(String name) {
    return '$name已启用';
  }

  @override
  String get subsPausedTooltip => '已暂停的订阅无法记账';

  @override
  String get subsFixFirstTooltip => '请先修复缺失的账户或分类';

  @override
  String get subsLogExpenseTooltip => '将本次扣款记为支出';

  @override
  String get subsLogAgainTitle => '再次记录？';

  @override
  String subsLogAgainMessage(String name) {
    return '“$name”本周期已记录过一次，是否再记一笔？';
  }

  @override
  String get subsLogAnyway => '仍然记录';

  @override
  String get subsLogFailed => '无法记录该订阅扣款。';

  @override
  String subsLoggedNotice(String name) {
    return '已将 $name 记为支出';
  }

  @override
  String get subsDeleteTitle => '删除订阅？';

  @override
  String subsDeleteMessage(String name) {
    return '将停止追踪“$name”。';
  }

  @override
  String get subsDeleted => '订阅已删除';

  @override
  String get subsEditTitle => '编辑订阅';

  @override
  String get subsNewTitle => '新建订阅';

  @override
  String get subsServiceName => '服务名称';

  @override
  String get subsServiceHint => '例如：Netflix、Spotify、健身卡、iCloud';

  @override
  String get subsErrName => '请输入服务名称';

  @override
  String get subsBillingCycle => '扣款周期';

  @override
  String subsBillingDay(int day) {
    return '每月扣款日：$day 日';
  }

  @override
  String subsBillingDayA11y(int day) {
    return '每月 $day 日扣款';
  }

  @override
  String get subsBillingMonth => '扣款月份';

  @override
  String get subsUpdateButton => '更新订阅';

  @override
  String get loansTitle => '借贷记录';

  @override
  String loansTabLent(int count) {
    return '借出（$count）';
  }

  @override
  String loansTabBorrowed(int count) {
    return '借入（$count）';
  }

  @override
  String get loansAddTooltip => '添加借贷';

  @override
  String get loansTheyOweMe => '对方欠我';

  @override
  String get loansIOweThem => '我欠对方';

  @override
  String get loansEmptyLentTitle => '暂无借出';

  @override
  String get loansEmptyBorrowedTitle => '暂无借入';

  @override
  String get loansEmptyLentSub => '记录借给朋友或同事的钱。';

  @override
  String get loansEmptyBorrowedSub => '记录你向他人借入的钱。';

  @override
  String get loansLogLent => '记录借出';

  @override
  String get loansLogBorrowed => '记录借入';

  @override
  String loansDueDatePrefix(String date) {
    return '到期 $date';
  }

  @override
  String get loansSettled => '已结清';

  @override
  String loansRemainingOf(String amount) {
    return '剩余（总计 $amount）';
  }

  @override
  String get loansRemainingHiddenA11y => '剩余金额已隐藏';

  @override
  String loansRepaymentA11y(String name) {
    return '与$name的还款进度';
  }

  @override
  String get loansDeleteTitle => '删除此笔借贷？';

  @override
  String loansDeleteMessage(String name) {
    return '与 $name 的借贷及其还款记录将被移除。';
  }

  @override
  String get loansDeleted => '借贷已删除';

  @override
  String get loansRecordPayment => '记录还款';

  @override
  String get loansNewTitle => '新建借贷';

  @override
  String get loansSegLent => '我借出（应收）';

  @override
  String get loansSegBorrowed => '我借入（应付）';

  @override
  String get loansContactName => '联系人';

  @override
  String get loansContactHint => '例如：小李、小王、妈妈';

  @override
  String get loansErrContact => '请输入联系人姓名';

  @override
  String get loansNotesReason => '备注 / 原因（可选）';

  @override
  String loansDueDateA11y(String date) {
    return '到期日，$date';
  }

  @override
  String get loansSelectDueDate => '选择到期日';

  @override
  String loansDueLabel(String date) {
    return '到期：$date';
  }

  @override
  String loansRecordTitle(String name) {
    return '记录还款（$name）';
  }

  @override
  String get loansPaymentAmount => '还款金额';

  @override
  String get loansPaymentNoteHint => '备注（例如：转账、现金）';

  @override
  String get loansConfirmPayment => '确认还款';

  @override
  String loansCappedNotice(String amount) {
    return '已记录剩余欠款 $amount。';
  }

  @override
  String get billsTitle => 'AA 分账';

  @override
  String get billsNewTooltip => '新建分账';

  @override
  String get billsEmptyTitle => '暂无 AA 账单';

  @override
  String get billsEmptySubtitle => '与朋友轻松分摊聚餐、旅行和采购费用。';

  @override
  String get billsSplitAction => '发起分账';

  @override
  String billsSummary(String total, String collected) {
    return '总计 $total，已收 $collected';
  }

  @override
  String get billsSummaryHiddenA11y => '总计：已隐藏，已收：已隐藏';

  @override
  String get billsDeleteTitle => '删除此账单？';

  @override
  String billsDeleteMessage(String title) {
    return '“$title”及其收款状态将被移除。';
  }

  @override
  String get billsDeleted => '账单已删除';

  @override
  String billsCollectedA11y(String title) {
    return '$title收款进度';
  }

  @override
  String get billsParticipantsLabel => '参与人：';

  @override
  String billsMarkUnpaid(String name) {
    return '将$name标记为未付';
  }

  @override
  String billsMarkPaid(String name) {
    return '将$name标记为已付';
  }

  @override
  String get billsNewSheetTitle => '发起新分账';

  @override
  String get billsTitleLabel => '账单标题';

  @override
  String get billsTitleHint => '例如：朋友聚餐、民宿、自驾游';

  @override
  String get billsTotalLabel => '账单总额';

  @override
  String get billsNamesLabel => '参与人（用逗号分隔）';

  @override
  String get billsNamesHint => '例如：小明、小红、我';

  @override
  String get billsErrTitle => '请输入账单标题';

  @override
  String get billsErrNames => '请至少输入一位参与人';

  @override
  String get billsCreateButton => '均摊并创建';

  @override
  String get assetsTitle => '资产与净资产';

  @override
  String get assetsAddTooltip => '添加资产';

  @override
  String get assetsTotalNetWorth => '总净资产';

  @override
  String get assetsBankAndCash => '银行与现金';

  @override
  String get assetsTrackedAssets => '已记录资产';

  @override
  String get assetsMoneyLent => '应收借出';

  @override
  String get assetsDebtsOwed => '应付负债';

  @override
  String get assetsEmptyTitle => '暂无资产记录';

  @override
  String get assetsEmptySubtitle => '与日常收支一起追踪投资、房产、黄金和加密资产。';

  @override
  String get assetsAddFirst => '添加第一项资产';

  @override
  String assetsUpdatedMeta(String type, String date) {
    return '$type，更新于 $date';
  }

  @override
  String get assetsEditTooltip => '编辑资产';

  @override
  String get assetsDeleteTooltip => '删除资产';

  @override
  String get assetsDeleteTitle => '删除资产？';

  @override
  String assetsDeleteMessage(String name) {
    return '“$name”将从净资产中移除。';
  }

  @override
  String get assetsDeleted => '资产已删除';

  @override
  String get assetsEditTitle => '编辑资产';

  @override
  String get assetsNewTitle => '新建资产';

  @override
  String get assetsNameLabel => '资产名称';

  @override
  String get assetsNameHint => '例如：指数基金、比特币、公寓';

  @override
  String get assetsErrName => '请输入资产名称';

  @override
  String get assetsErrValue => '请输入大于 0 的价值';

  @override
  String get assetsCurrentValue => '当前价值';

  @override
  String get assetsCategoryLabel => '资产类别';

  @override
  String get assetsUpdateButton => '更新资产';

  @override
  String get tagsTitle => '标签、人物与地点';

  @override
  String tagsTabLabels(int count) {
    return '标签（$count）';
  }

  @override
  String tagsTabPeople(int count) {
    return '人物（$count）';
  }

  @override
  String tagsTabPlaces(int count) {
    return '地点（$count）';
  }

  @override
  String get tagsEmpty => '暂无记录。在交易中添加标签、联系人或地点后，它们会显示在这里。';

  @override
  String tagsTxBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔',
    );
    return '$_temp0';
  }

  @override
  String get templatesTitle => '模板';

  @override
  String get templatesAddTooltip => '创建新模板';

  @override
  String get templatesEmptyTitle => '暂无模板';

  @override
  String get templatesEmptySubtitle => '保存常买项目（如咖啡、午餐），一键快速记账。';

  @override
  String get templatesCreate => '创建模板';

  @override
  String templatesAttentionBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模板需要处理，其关联账户或分类已被删除。',
    );
    return '$_temp0';
  }

  @override
  String get templatesNoAccount => '无账户';

  @override
  String get templatesNoCategory => '无分类';

  @override
  String templatesNeedsAttentionPrefix(String issue) {
    return '需要处理：$issue';
  }

  @override
  String templatesMoreActions(String name) {
    return '$name的更多操作';
  }

  @override
  String get templatesFixButton => '修复此模板';

  @override
  String templatesLogNow(String name) {
    return '立即记录“$name”';
  }

  @override
  String templatesDuplicated(String name) {
    return '已复制“$name”';
  }

  @override
  String get templatesDeleteTitle => '删除模板？';

  @override
  String templatesDeleteMessage(String name) {
    return '“$name”将被移除，不影响已记录的交易。';
  }

  @override
  String get templatesDeleted => '模板已删除';

  @override
  String get templatesEditTitle => '编辑模板';

  @override
  String get templatesNewTitle => '新建模板';

  @override
  String get templatesEditorHint => '模板可自动填入交易信息，一键即可完成记账。';

  @override
  String templatesIssueBanner(String issues) {
    return '使用前请先修复：$issues';
  }

  @override
  String get templatesNameLabel => '模板名称';

  @override
  String get templatesNameHint => '例如：晨间咖啡';

  @override
  String get templatesTypeA11y => '交易类型';

  @override
  String get templatesPayeeLabel => '商家或说明（可选）';

  @override
  String get templatesPayeeHelper => '显示在交易中，默认使用模板名称。';

  @override
  String get templatesNotesLabel => '备注（可选）';

  @override
  String get templatesSaveChanges => '保存更改';

  @override
  String get templatesSaveButton => '保存模板';

  @override
  String get templatesSelectorEmpty => '暂无保存的模板。';

  @override
  String get templatesSelectorBroken => '需要处理，请在管理中修复。';

  @override
  String templatesSelectorHiddenA11y(String title) {
    return '$title，金额已隐藏';
  }

  @override
  String get captureTitle => '自动记账提醒';

  @override
  String get captureDisclosureTitle => '允许读取支付通知？';

  @override
  String get captureDisclosureBody =>
      '为建议记录支出，Coinpath 会在本机读取新通知（包括应用关闭时）以识别付款信息。\n\n• 对于你启用的应用，仅保存金额、商家、应用名和时间供你审核。\n• 对于新检测到的支付应用，仅保留首笔付款供你审核并决定是否启用该应用。\n• 忽略聊天、短信和邮件应用。\n• 所有内容均保留在本机，通知原文绝不保存或上传。\n\n你可以随时关闭此功能。';

  @override
  String get captureNotNow => '暂不';

  @override
  String get captureAgree => '同意';

  @override
  String get captureNoAccessSettings => '此设备不支持通知访问权限。';

  @override
  String get captureNoAppInfo => '无法打开应用信息设置。';

  @override
  String get captureReconnected => '监听器已重新连接。';

  @override
  String get captureStillPaused => '仍处于暂停状态，请关闭后重新开启通知访问权限。';

  @override
  String get captureToggleTitle => '读取支付通知';

  @override
  String get captureToggleSubtitle => '仅建议记录支出供你审核，不会自动入账。';

  @override
  String get captureNeedAccessMsg => '请开启通知访问权限。如果开关为灰色，请在应用信息中点击 ⋮ 并允许受限设置。';

  @override
  String get captureOpenSettings => '打开设置';

  @override
  String get captureAppInfo => '应用信息';

  @override
  String get capturePausedMsg => 'Android 已暂停监听，请点击重新连接或在应用信息中设为无限制耗电。';

  @override
  String get captureReconnect => '重新连接';

  @override
  String captureToReviewHeader(int count) {
    return '待审核（$count）';
  }

  @override
  String get captureAppsHeader => '监听的应用';

  @override
  String get captureNoAppsTitle => '暂无应用';

  @override
  String get captureNoAppsSubtitle => '银行或电子钱包发送支付通知后，将在此列出。';

  @override
  String get captureMissingTitle => '遗漏了付款通知？';

  @override
  String get captureMissingSubtitle =>
      '部分手机会在后台停止应用。请在应用信息中将电池设为“无限制”。强行停止也会暂停识别，直到再次打开 Coinpath。';

  @override
  String captureSavedEnabled(String app) {
    return '已保存并启用 $app。';
  }

  @override
  String captureSavedStillOff(String app) {
    return '已保存。$app 仍未启用，可在捕获设置中开启。';
  }

  @override
  String get captureNewApp => '新应用';

  @override
  String get captureMaybeRecorded => '可能已记录';

  @override
  String get captureOtherCurrency => '其他货币：请手动输入金额';

  @override
  String captureDismissTooltip(String title) {
    return '忽略$title';
  }

  @override
  String captureReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔付款待审核',
    );
    return '$_temp0';
  }

  @override
  String get widgetQuickAdd => '快速记账';

  @override
  String get widgetOverview => '总览';

  @override
  String get widgetBudgets => '预算';

  @override
  String get widgetsTitle => '主屏幕小组件';

  @override
  String get widgetsPinFallback => '长按主屏幕空白处，然后选择“小组件”。';

  @override
  String get widgetsIosHint => '长按主屏幕空白处，点击 +，然后搜索 Coinpath。';

  @override
  String get widgetsAdded => '已添加';

  @override
  String widgetsAddedA11y(String title) {
    return '$title小组件已添加到主屏幕';
  }

  @override
  String widgetsConfirmingA11y(String title) {
    return '正在确认$title小组件';
  }

  @override
  String widgetsAddA11y(String title) {
    return '将$title小组件添加到主屏幕';
  }

  @override
  String get exportTitleDefault => '导出文件';

  @override
  String get exportSaveDevice => '保存到设备';

  @override
  String get exportShare => '分享';

  @override
  String exportSavedNotice(String fileName) {
    return '已保存 $fileName';
  }

  @override
  String get exportFailedNotice => '无法导出文件，请重试。';

  @override
  String get aboutLegalTitle => '关于与法律信息';

  @override
  String get aboutPrivacyPolicy => '隐私政策';

  @override
  String get aboutTermsOfService => '服务条款';

  @override
  String get aboutReplayIntro => '重看介绍';

  @override
  String legalMeta(String date, int version) {
    return '最近更新：$date  ·  版本 $version';
  }

  @override
  String get legalContactTitle => '问题咨询、隐私请求或数据删除';

  @override
  String get legalSendEmail => '发送邮件';

  @override
  String get legalCopyEmail => '复制邮箱地址';

  @override
  String legalNoEmailApp(String email) {
    return '未找到邮件应用，请发送邮件至 $email。';
  }

  @override
  String get legalEmailCopied => '已复制邮箱地址';

  @override
  String get reconsentTitle => '我们更新了条款';

  @override
  String get reconsentBody => '请查阅更新后的服务条款和隐私政策以继续使用 Coinpath。你设备上的记录不受影响。';

  @override
  String get reconsentReadTerms => '阅读服务条款';

  @override
  String get reconsentReadPrivacy => '阅读隐私政策';

  @override
  String get reconsentAccept => '同意并继续';

  @override
  String get reconsentSaveFailed => '无法保存你的选择，请重试。';

  @override
  String get onboardingSlide1Title => '财务状况，一目了然';

  @override
  String get onboardingSlide1Body => '在手机上的私人账本里追踪账户、支出、预算与储蓄目标。';

  @override
  String get onboardingSlide1PreviewLabel => '首页示例：收支余额卡片和近期交易';

  @override
  String get onboardingSlide2Title => '几秒完成记账';

  @override
  String get onboardingSlide2Body =>
      '使用内置计算器按钮累加金额，例如 12.50 + 3.20。将常买项目存为模板，一键记账。';

  @override
  String get onboardingSlide2PreviewLabel => '金额算式计算与模板快捷示例';

  @override
  String get onboardingSlide3Title => '隐私优先设计';

  @override
  String get onboardingSlide3Body => '数据保存在本设备上，手机自带的备份可能会保留副本。';

  @override
  String get onboardingSlide3Point1 => '无账号、无广告、无追踪。';

  @override
  String get onboardingSlide3Point2 =>
      '手动记账无需任何特殊权限。仅在你开启自动捕获支出时才需要可选的通知访问权限；Coinpath 绝不索取相机、通讯录或位置权限。';

  @override
  String get onboardingSlide3Point3 => '仅在你主动备份或导出时才会保存或分享文件。';

  @override
  String get onboardingSlide3Point4 => '随时可在设置中导出或重置数据。';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingDone => '完成';

  @override
  String get onboardingGetStarted => '开始使用';

  @override
  String get onboardingTickToContinue => '请确认条款和年龄要求以继续。';

  @override
  String onboardingPageOf(int index, int count) {
    return '第 $index / $count 页';
  }

  @override
  String get onboardingReplayAgreed => '你已同意当前条款。';

  @override
  String onboardingReplayAgreedOn(String date) {
    return '你已于 $date 同意当前条款。';
  }

  @override
  String get onboardingSampleBadge => '示例';

  @override
  String get onboardingSampleBreakfast => '早餐';

  @override
  String get onboardingSampleTrain => '地铁';

  @override
  String get onboardingSampleCoffee => '咖啡';

  @override
  String get onboardingSampleScreen => '示例界面';

  @override
  String get reorderMoveEarlier => '向前移动';

  @override
  String get reorderMoveLater => '向后移动';

  @override
  String get calcOpPlus => '加';

  @override
  String get calcOpMinus => '减';

  @override
  String get calcOpTimes => '乘';

  @override
  String get calcOpDividedBy => '除以';

  @override
  String get templateErrNameEmpty => '请输入模板名称';

  @override
  String templateErrNameTooLong(int max) {
    return '名称请控制在 $max 个字符以内';
  }

  @override
  String templateErrNameDuplicate(String name) {
    return '已存在名为“$name”的模板';
  }

  @override
  String get templateErrAmountTooLarge => '金额过大';

  @override
  String get templateErrNoTransfer => '转账不能存为模板';

  @override
  String get templateIssuePickAccount => '请选择账户';

  @override
  String get templateIssueAccountDeleted => '此模板关联的账户已被删除，请重新选择。';

  @override
  String get templateIssuePickCategory => '请选择分类';

  @override
  String get templateIssueCategoryDeleted => '此模板关联的分类已被删除，请重新选择。';

  @override
  String get templateIssuePickIncomeCategory => '请选择收入分类';

  @override
  String get templateIssuePickExpenseCategory => '请选择支出分类';

  @override
  String get subsErrAccountMissing => '此订阅关联的账户已不存在，请编辑并重新选择账户。';

  @override
  String get subsErrCategoryInvalid => '此订阅的分类已缺失或不是支出分类，请编辑并重新选择。';

  @override
  String get subsErrSaveFailed => '无法保存该订阅扣款，请重试。';

  @override
  String get templatesErrNotFound => '该模板已不存在。';

  @override
  String templatesErrNeedsAttention(String name, String issue) {
    return '“$name”需要处理：$issue';
  }

  @override
  String get templatesErrSaveFailed => '无法保存此笔交易，未记录任何内容。';

  @override
  String get restoreErrInconsistent => '此备份数据不一致，无法恢复。未做任何更改。';

  @override
  String get restoreErrSaveFailed => '无法将备份保存到此设备，未做任何更改。';

  @override
  String get csvWarnInvoiceList => '该文件看起来像发票或订单列表，而非交易记录。导入前请先核对下方内容。';

  @override
  String get csvWarnMissingColumns => '该文件缺少类型、账户或分类列，请确认这些是你的交易记录。';

  @override
  String get pdfReportTitle => 'Coinpath 财务报表';

  @override
  String get pdfAllTimeStatement => '全部期间财务报表';

  @override
  String pdfGeneratedOn(String date) {
    return '生成日期：$date';
  }

  @override
  String get pdfNetSavings => '净结余';

  @override
  String get pdfAccountBalances => '账户余额';

  @override
  String get pdfColAccountName => '账户名称';

  @override
  String get pdfColCurrentBalance => '当前余额';

  @override
  String pdfTransactionLedger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '交易明细（共 $count 笔）',
    );
    return '$_temp0';
  }

  @override
  String get pdfColDescription => '摘要';

  @override
  String consentAgreementText(String terms, String privacy) {
    return '我已阅读并同意《$terms》和《$privacy》。';
  }

  @override
  String get captureSettingsTitle => '捕获设置';

  @override
  String get captureDismiss => '忽略此笔';

  @override
  String captureSaveA11y(String title) {
    return '保存 $title';
  }

  @override
  String captureEditA11y(String title) {
    return '编辑 $title';
  }

  @override
  String get captureReviewAction => '核对';

  @override
  String captureReviewA11y(String title) {
    return '核对 $title';
  }

  @override
  String get captureEnterAmount => '输入金额';

  @override
  String get captureChooseCategory => '选择类别';

  @override
  String get captureChooseAccount => '选择账户';

  @override
  String captureSaveReady(int count) {
    return '保存 $count 笔待保存款项';
  }

  @override
  String captureSavedOne(String title) {
    return '已保存 $title';
  }

  @override
  String captureSavedMany(int count) {
    return '已保存 $count 笔付款';
  }

  @override
  String captureDismissed(String title) {
    return '已忽略 $title';
  }

  @override
  String captureDismissedNewApp(String app) {
    return '已忽略。$app 保持关闭，可在捕获设置中开启。';
  }

  @override
  String get captureAllCaughtUp => '全部处理完毕';

  @override
  String get captureAllCaughtUpBody => '新的付款通知会显示在这里。';

  @override
  String get captureLoadFailed => '无法加载捕获的付款。';

  @override
  String get captureRetry => '重试';

  @override
  String get captureTurnOn => '开启';

  @override
  String get captureTurnOff => '关闭';

  @override
  String get captureTurnOffTitle => '关闭支出捕获？';

  @override
  String get captureTurnOffBody => '待核对的付款和应用选择将被删除。';

  @override
  String get captureExpiresSoon => '若不核对，即将移除';

  @override
  String get captureQueueFull => '待核对列表已满，新付款将替换最早的记录。';

  @override
  String captureAllowFuture(String app) {
    return '捕获 $app 今后的付款';
  }

  @override
  String get csvImportedItem => '导入项';

  @override
  String get csvErrNotTextCsv => '这不是文本 CSV 文件。请导出为 CSV (UTF-8) 后重试。';

  @override
  String get csvErrUnclosedQuote => '引号未正确闭合，文件已损坏。未导入任何内容。';

  @override
  String csvErrTooManyRows(int rowCount, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: '此文件有 $rowCount 行；每次导入最多 $limit 行。请拆分后分批导入。',
    );
    return '$_temp0';
  }

  @override
  String csvErrTooManyRowsOverLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: '此文件超过 $limit 行；每次导入最多 $limit 行。请拆分后分批导入。',
    );
    return '$_temp0';
  }

  @override
  String csvErrMissingRequiredColumn(String column) {
    return '未找到 $column 列。第一行必须包含 Date、Title、Amount 等列名。';
  }

  @override
  String get csvErrNoAccounts => '没有可导入的账户，请先创建一个账户。';

  @override
  String csvErrRowExtraValues(int row) {
    return '第 $row 行：值的数量超过列数';
  }

  @override
  String csvErrRowTextTooLongOrTags(int row) {
    return '第 $row 行：文本过长或标签过多';
  }

  @override
  String csvErrRowInvalidAmount(int row) {
    return '第 $row 行：缺少金额或不是有效数字';
  }

  @override
  String csvErrRowAmountTooLarge(int row) {
    return '第 $row 行：金额过大';
  }

  @override
  String csvErrRowInvalidDate(int row, String value) {
    return '第 $row 行：无法识别或无效的日期“$value”';
  }

  @override
  String csvErrRowInvalidTransfer(int row) {
    return '第 $row 行：转账需要一个不同的有效目标账户';
  }

  @override
  String get backupErrUnexpected => '此文件包含意外或损坏的值，未导入任何内容。';

  @override
  String get backupErrInvalidJson => '此文件不是有效的 JSON。';

  @override
  String get backupErrNotJsonObject => '文件结构意外（应为 JSON 对象）。';

  @override
  String get backupErrDifferentApp => '此备份由其他应用生成。';

  @override
  String get backupErrInvalidVersion => '此文件的版本号无效。';

  @override
  String backupErrNewerSchema(int version) {
    return '此备份来自更新的应用版本（架构 $version）。请更新应用后重试。';
  }

  @override
  String get backupErrNoData => '此文件中未找到 Coinpath 数据。';

  @override
  String backupErrIncomplete(String collections) {
    return '此备份不完整（缺少 $collections）。可能已被截断或修改，未导入任何内容。';
  }

  @override
  String backupErrCollectionNotList(String collection) {
    return '“$collection”必须是一个列表。';
  }

  @override
  String backupErrTooManyRecords(int limit) {
    return '此备份记录过多（超过 $limit 条）；未导入任何内容。';
  }

  @override
  String backupErrDuplicateId(String collection, String id) {
    return '两条$collection共用了相同的 id（“$id”）；未导入任何内容。';
  }

  @override
  String backupErrInvalidRecord(int record, String collection, String reason) {
    return '“$collection”中的第 $record 条记录无效（$reason）；未导入任何内容。';
  }

  @override
  String backupErrDamagedRecord(int record, String collection) {
    return '“$collection”中的第 $record 条记录已损坏；未导入任何内容。';
  }

  @override
  String backupErrInvalidHeaderField(String field) {
    return '此备份中的 $field 无效。';
  }

  @override
  String get backupErrNoAccounts => '此备份不包含任何账户，恢复会清空所有数据。未导入任何内容。';

  @override
  String get backupErrInvalidCounts => '此文件中的记录计数无效。';

  @override
  String backupErrCountMismatch(int expected, String collection, int actual) {
    return '此文件列出 $expected 条$collection，但实际只有 $actual 条。可能已被截断或修改，未导入任何内容。';
  }

  @override
  String backupErrOrphanAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易引用了不在此备份中的账户，无法安全恢复。',
    );
    return '$_temp0';
  }

  @override
  String get backupReasonMissingId => '缺少 id';

  @override
  String get backupReasonNestedTooDeeply => '记录嵌套过深';

  @override
  String backupReasonOutOfRange(String field) {
    return '$field 超出范围';
  }

  @override
  String backupReasonTooLong(String field) {
    return '$field 过长';
  }

  @override
  String backupReasonInvalidDate(String field) {
    return '$field 不是有效日期';
  }

  @override
  String backupReasonMustBeStringList(String field) {
    return '$field 必须是字符串列表';
  }

  @override
  String backupReasonMissingOrOutOfRange(String field) {
    return '$field 缺失或超出范围';
  }

  @override
  String backupReasonMustBeGreaterThanZero(String field) {
    return '$field 必须大于零';
  }

  @override
  String backupReasonUnknownType(String field, String value) {
    return '未知的 $field 类型“$value”';
  }

  @override
  String backupReasonMustBeText(String field) {
    return '$field 必须是文本';
  }

  @override
  String get backupReasonCategoryNameMissing => '缺少分类名称';

  @override
  String get backupReasonTransferDestination => '转账需要一个不同的目标账户';

  @override
  String backupReasonUnknownBudgetPeriod(String value) {
    return '未知的预算周期“$value”';
  }

  @override
  String backupReasonMustBeList(String field) {
    return '$field 必须是列表';
  }

  @override
  String backupReasonMustBeObject(String field) {
    return '$field 必须是对象';
  }

  @override
  String get backupReasonContributionMissingId => '存入记录缺少 id';

  @override
  String backupReasonUnknownBillingCycle(String value) {
    return '未知的账单周期“$value”';
  }

  @override
  String get backupReasonBillingDayRange => 'billingDay 必须在 1 到 31 之间';

  @override
  String get backupReasonBillingMonthRange => 'billingMonth 必须在 1 到 12 之间';

  @override
  String backupReasonUnknownLoanType(String value) {
    return '未知的借贷类型“$value”';
  }

  @override
  String get backupReasonParticipantMissingId => '参与者缺少 id';

  @override
  String get backupReasonParticipantNameText => '参与者姓名必须是文本';

  @override
  String backupReasonUnknownAssetType(String value) {
    return '未知的资产类型“$value”';
  }

  @override
  String backupReasonInvalidTemplateType(String value) {
    return '无效的模板类型“$value”';
  }

  @override
  String backupWarnOrphanCategoryTx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易引用了不在此备份中的分类。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOrphanCategoryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算包含不在此备份中的分类。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnInvalidSubRef(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个订阅引用了不在此备份中的账户或分类。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnNegativeTxAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易金额为负数。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOddTxDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易日期早于 1990 年或晚于 2100 年。',
    );
    return '$_temp0';
  }

  @override
  String startupUnreadableRecordsSkipped(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已跳过 $count 条无法读取的记录（$collection）。',
    );
    return '$_temp0';
  }

  @override
  String get legalEmailBodyPrompt => '请在此描述您的问题或请求：';

  @override
  String widgetBudgetLeft(String amount) {
    return '剩余 $amount';
  }

  @override
  String widgetBudgetOver(String amount) {
    return '超支 $amount';
  }

  @override
  String get widgetExpense => '支出';

  @override
  String get widgetIncome => '收入';

  @override
  String get widgetTransfer => '转账';

  @override
  String get widgetTemplates => '模板';

  @override
  String get widgetTotalBalance => '总余额';

  @override
  String get widgetBudgetsTitle => '预算';

  @override
  String get widgetBudgetNear => '接近上限';

  @override
  String get widgetBudgetOverChip => '已超支';

  @override
  String get widgetNoBudgets => '暂无预算，点击创建。';

  @override
  String get widgetOpenToLoad => '打开 Coinpath 以加载数据';

  @override
  String get widgetNewMonth => '新月份 · 打开 Coinpath 刷新';

  @override
  String get widgetNewPeriod => '新周期 · 点击刷新';

  @override
  String widgetBudgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算',
    );
    return '$_temp0';
  }

  @override
  String widgetMoreBudgets(int count) {
    return '+$count 项';
  }

  @override
  String widgetIncomeMonth(String month) {
    return '收入 · $month';
  }

  @override
  String widgetSpentMonth(String month) {
    return '支出 · $month';
  }

  @override
  String widgetNetMonth(String month) {
    return '净额 · $month';
  }

  @override
  String widgetNextBillLine(String name, String when, String amount) {
    return '下笔账单 · $name · $when · $amount';
  }

  @override
  String get widgetRelativeToday => '今天';

  @override
  String get widgetRelativeTomorrow => '明天';

  @override
  String widgetRelativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后',
    );
    return '$_temp0';
  }

  @override
  String templateCopySuffix(String name) {
    return '$name 副本';
  }

  @override
  String templateCopySuffixNumbered(String name, int number) {
    return '$name 副本 $number';
  }

  @override
  String get billsSelfWord => '我';

  @override
  String get aboutOpenSourceLicenses => '开源许可';

  @override
  String get commonLoading => '加载中';

  @override
  String get licensesTitle => '开源许可';

  @override
  String get licensesLoadError => '无法加载开源许可。';

  @override
  String get licensesOtherGroup => '其他';

  @override
  String get consentAgeConfirm => '我确认我已年满 13 周岁（或达到所在国家/地区规定的最低年龄）。';

  @override
  String get privacyTitle => '隐私政策';

  @override
  String get privacySummary =>
      'Coinpath 是一款完全在您设备上运行的个人理财追踪应用，由一位常驻马来西亚的个人开发者（“我们”）开发和维护。我们不为其运行服务器，不收集您的数据，也没有账号、广告或分析功能。';

  @override
  String get privacyS1Heading => '关于我们';

  @override
  String privacyS1P1(String email) {
    return 'Coinpath 由一位常驻马来西亚的个人开发者（“我们”）开发和维护。您可以通过 $email 联系我们。';
  }

  @override
  String get privacyS2Heading => 'Coinpath 存储的内容';

  @override
  String get privacyS2P1 => '您输入的一切内容都保存在设备上本应用的私有存储数据库中，包括：';

  @override
  String get privacyS2B1 => '账户、余额、交易、分类、标签、关联到交易的人物与地点以及备注。';

  @override
  String get privacyS2B2 => '预算、储蓄目标、订阅与账单、借贷与债务、账单分摊、资产以及快速添加模板。';

  @override
  String get privacyS2B3 => '您的偏好设置：货币、主题和隐私模式。';

  @override
  String get privacyS2B4 =>
      '如您开启了通知记账，从通知中捕获的付款信息：金额、货币、商户、应用名称和时间，以及发送付款通知的应用名称。';

  @override
  String get privacyS2B5 =>
      '您接受这些文件的记录：版本、日期与时间、您确认满足最低年龄要求（仅记录“是”，绝不记录年龄或出生日期），以及已完成引导。';

  @override
  String get privacyS3Heading => '读取通知（可选，Android）';

  @override
  String get privacyS3P1 =>
      '消费捕获功能默认关闭，仅在您手动开启、同意屏幕上的说明并在手机设置中授予通知访问权限后才会运行。随后，Coinpath 会在您的设备上读取新通知（包括应用关闭时）以识别付款，并会忽略即时通讯、短信和电子邮件应用。';

  @override
  String get privacyS3P2 =>
      '对于您开启的应用，它会保留上述字段供您审核；对于新检测到的支付应用，它仅保留首笔付款供您审核并决定是否开启该应用。通知原文绝不会被保存，也不会有任何内容离开您的设备。捕获的条目不包含在设备备份中，会在您审核后或 30 天后清除，并在您关闭该功能时全部删除（功能开启期间，不含可读详情的编码去重记录可能会保留约一天）。您也可以在手机设置中撤销通知访问权限。';

  @override
  String get privacyS4Heading => '我们不收集的内容';

  @override
  String get privacyS4P1 =>
      '我们不会收到上述任何信息。Coinpath 没有账号系统、没有服务器、没有广告、没有分析，也没有崩溃报告。截至 1.0.0 版本，本应用完全不请求网络权限，因此无法自行将您的数据发送到任何地方。';

  @override
  String get privacyS4P2 => 'Coinpath 不会访问您的位置、通讯录、相机、麦克风、照片或广告标识符。';

  @override
  String get privacyS5Heading => '权限说明';

  @override
  String get privacyS5P1 =>
      'Coinpath 唯一可能请求的特殊权限是用于上述可选消费捕获的通知访问权限。当您选择备份、恢复、导出或分享报告时，系统会打开手机自带的文件选择器、保存界面、分享面板或打印对话框。Coinpath 仅在您主动操作时读取您选择的文件或写入您指定的位置。';

  @override
  String get privacyS6Heading => '备份、导出与分享';

  @override
  String get privacyS6P1 =>
      '备份（JSON）、电子表格（CSV）和 PDF 报告文件以可读形式包含您的财务信息，且未经 Coinpath 加密。当您将其保存或分享至其他应用或服务时，文件将离开 Coinpath 的控制范围，并适用该应用或服务的隐私政策。请妥善保管这些文件。';

  @override
  String get privacyS6P2 =>
      '根据您的设备设置，手机操作系统也可能会备份应用数据（例如通过 Google 或 Apple 设备备份）。该备份由您与设备提供商管理，不由我们控制。';

  @override
  String get privacyS7Heading => '保留与删除您的数据';

  @override
  String get privacyS7P1 =>
      '在您主动移除前，您的数据始终留在您的设备上。因为我们从不接收您的数据，所以我们在自身一侧没有任何副本可供访问、归还或删除。';

  @override
  String get privacyS7B1 => '“设置 > 重置所有数据”会清空您的记录。出于安全考虑，它会在设备上保留一份副本，以便您撤销重置。';

  @override
  String get privacyS7B2 => '如需移除包括该副本在内的全部内容，请卸载 Coinpath 或在设备设置中清除其存储空间。';

  @override
  String get privacyS7B3 => '您可以随时在应用内编辑或删除单条记录。';

  @override
  String get privacyS8Heading => '您的选择';

  @override
  String privacyS8P1(String email) {
    return '您可以在应用内查看和更正记录、导出数据（备份我的数据、导出为电子表格、财务报告），并按上述方式删除数据。如对您的数据有疑问或请求，请发送电子邮件至 $email。';
  }

  @override
  String get privacyS9Heading => '安全性';

  @override
  String get privacyS9P1 =>
      '您的数据保存在应用的私有存储空间中，受您设备操作系统的保护。Coinpath 不额外添加自身的加密或应用锁，请为您的设备启用锁屏并妥善保护您创建的备份文件。';

  @override
  String get privacyS10Heading => '儿童隐私';

  @override
  String get privacyS10P1 =>
      'Coinpath 面向年满 13 周岁（或达到所在国家/地区规定的最低年龄）的用户，我们不会刻意收集任何人的信息。本应用会在初始设置时请您确认此事。该确认属用户自行声明且不作核验，应用仅记录“是”，绝不保存您的年龄或出生日期。';

  @override
  String get privacyS11Heading => '本政策的变更';

  @override
  String get privacyS11P1 =>
      '如果 Coinpath 发生影响您隐私的变更（例如添加云同步或分析功能），我们会先更新本政策，并在您下次打开应用时重新征求您的同意。上方的版本号和“最后更新”日期标明了适用的文本。';

  @override
  String get privacyS12Heading => '联系方式';

  @override
  String privacyS12P1(String email) {
    return '如有疑问、隐私请求或关切，请联系：$email。';
  }

  @override
  String get termsTitle => '服务条款';

  @override
  String get termsSummary =>
      '本条款是您与 Coinpath 开发者（“我们”）之间关于使用本应用的协议。简而言之：Coinpath 是一款记录工具，您的数据归您所有并保存在您的设备上，由您负责备份。';

  @override
  String get termsS1Heading => '协议';

  @override
  String get termsS1P1 =>
      '在应用内勾选同意框并使用 Coinpath，即表示您同意本服务条款和隐私政策。如您不同意，请勿使用本应用。';

  @override
  String get termsS2Heading => 'Coinpath 是什么';

  @override
  String get termsS2P1 =>
      'Coinpath 是一款用于记录账户、收入、支出、预算、目标、订阅、借贷、资产和分摊账单的个人理财追踪工具。它不是银行，不会连接到您的银行，也不会转移或保管资金。';

  @override
  String get termsS3Heading => '非财务建议';

  @override
  String get termsS3P1 =>
      '总额、余额、预算、分析、净资产和报告均根据您输入的内容计算，仅供参考，不构成财务、税务、投资或法律建议。依赖重要数据前，请先与您的官方对账单核对。';

  @override
  String get termsS4Heading => '您的数据';

  @override
  String get termsS4P1 =>
      '您拥有自己输入的所有信息。我们不会接收、访问这些信息，也不对其主张任何权利。您须对自己记录内容的准确性负责。';

  @override
  String get termsS5Heading => '备份与数据丢失';

  @override
  String get termsS5P1 =>
      '您的数据仅保存在您的设备上。如果您卸载应用、重置数据、丢失或更换设备，或者设备存储故障，数据可能会丢失。请定期使用“备份我的数据”并将文件妥善保存。';

  @override
  String get termsS5P2 =>
      '恢复备份会替换应用当前的数据。Coinpath 会在设备上保留一份副本以便撤销最近的恢复或重置，但这仅作便利之用，并非有保障的备份。';

  @override
  String get termsS6Heading => '合理使用';

  @override
  String get termsS6P1 =>
      '请合法并按预期用途使用 Coinpath。除法律允许外，请勿篡改、干扰、复制、修改或逆向工程本应用，也不要将导出的报告虚假表述为官方财务报表。';

  @override
  String get termsS7Heading => '许可与所有权';

  @override
  String get termsS7P1 =>
      '我们授予您在您自己的设备上安装和使用 Coinpath 的个人、非排他、不可转让、可撤销的许可。本应用及其名称与图标归我们所有。应用中使用的开源组件仍受其各自许可约束，可在“设置 > 关于与法律 > 开源许可”中查看。';

  @override
  String get termsS8Heading => '免费应用';

  @override
  String get termsS8P1 => 'Coinpath 目前免费，不含内购、订阅或广告。如果未来发生变化，我们会先更新本条款。';

  @override
  String get termsS9Heading => '可用性与变更';

  @override
  String get termsS9P1 => '我们可能会更新、修改或停止提供本应用。我们会尽量避免危及您已存储数据的变更，但仍建议您自行保留备份。';

  @override
  String get termsS10Heading => '免责声明';

  @override
  String get termsS10P1 =>
      '在法律允许的最大范围内，Coinpath 按“现状”和“可用”基础提供，不附带任何形式的保证。我们不承诺其无错误、不中断，或计算结果在所有情况下都完全准确。';

  @override
  String get termsS11Heading => '责任限制';

  @override
  String get termsS11P1 =>
      '在法律允许的最大范围内，我们不对任何间接或后果性损失、数据丢失、利润损失或您基于本应用作出的决定承担责任。本条款中的任何内容均不限制依法不得限制的权利或责任，包括您所在地区的消费者权利。';

  @override
  String get termsS12Heading => '年龄要求';

  @override
  String get termsS12P1 =>
      '您必须年满 13 周岁（或达到所在国家/地区规定的最低年龄）方可使用 Coinpath。在您首次接受本条款时，应用会请您确认此事。该确认属用户自行声明且不作核验，应用仅保存“是”，不会记录您的年龄或出生日期。如果您在所在地区尚未成年，请在父母或监护人许可下使用。';

  @override
  String get termsS13Heading => '终止本条款';

  @override
  String get termsS13P1 =>
      '您可以随时通过卸载本应用停止使用。如果您严重违反本条款，我们可能会终止您的许可。按其性质应当继续有效的条款（如免责声明和责任限制）在终止后继续有效。';

  @override
  String get termsS14Heading => '适用法律';

  @override
  String get termsS14P2 =>
      '本条款及隐私政策的译文仅为方便阅读而提供。若译文与英文版本不一致，以英文版本为准，但您居住地法律另有规定的除外。';

  @override
  String get termsS14P1 =>
      '本条款受马来西亚法律管辖，但您所在国家/地区的强制性消费者保护法律优先适用并赋予您额外权利的情况除外。';

  @override
  String get termsS15Heading => '本条款的变更';

  @override
  String get termsS15P1 => '如果我们对本条款作出重大变更，我们将更新版本号和“最后更新”日期，并在您下次打开应用时请您重新同意。';

  @override
  String get termsS16Heading => '联系方式';

  @override
  String termsS16P1(String email) {
    return '有关本条款的疑问：$email。';
  }

  @override
  String get budgetStatusOverLimit => '超出预算';

  @override
  String get budgetStatusNearLimit => '接近预算';

  @override
  String get txFormHasAttachmentSubtitle => '仅作提醒标记，不会附加文件';

  @override
  String txFormTitleOptionalHint(String fallback) {
    return '选填（默认使用「$fallback」）';
  }

  @override
  String txDefaultTransferTo(String account) {
    return '转账至 $account';
  }

  @override
  String get txFormTransferNeedTwoAccounts => '请先添加第二个账户以记录账户间转账。';

  @override
  String get txTileHasReceipt => '已留收据';

  @override
  String txTilePersonA11y(String person) {
    return '相关人 $person';
  }

  @override
  String txTilePlaceA11y(String place) {
    return '地点 $place';
  }

  @override
  String get dateYesterday => '昨天';

  @override
  String txFormAllCategories(int count) {
    return '全部类别（$count）';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Coinpath';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionEdit => '編輯';

  @override
  String get actionDuplicate => '複製';

  @override
  String get actionSave => '儲存';

  @override
  String get actionSaveChanges => '儲存變更';

  @override
  String get actionOk => '確定';

  @override
  String get actionClose => '關閉';

  @override
  String get actionUndo => '復原';

  @override
  String get actionFix => '修復';

  @override
  String get actionManage => '管理';

  @override
  String get actionExport => '匯出';

  @override
  String get actionWorking => '處理中…';

  @override
  String get actionSaving => '正在儲存';

  @override
  String get actionReset => '重設';

  @override
  String get actionClearAll => '全部清除';

  @override
  String get actionCopy => '複製';

  @override
  String get actionAdd => '新增';

  @override
  String get actionDiscard => '捨棄';

  @override
  String get amountHidden => '金額已隱藏';

  @override
  String get fieldAmount => '金額';

  @override
  String get makePositive => '轉為正數';

  @override
  String get makeNegative => '轉為負數';

  @override
  String clearField(String label) {
    return '清除$label';
  }

  @override
  String colorSwatchLabel(int index, int total) {
    return '顏色 $index / $total';
  }

  @override
  String iconOptionLabel(int index, int total) {
    return '圖示 $index / $total';
  }

  @override
  String get bootstrapErrorTitle => '無法開啟本機資料庫';

  @override
  String get bootstrapErrorBody => 'Coinpath 無法從此裝置載入資料。請檢查可用儲存空間後再試一次。';

  @override
  String get bootstrapErrorBodyRetry => '仍無法開啟本機儲存空間。請檢查可用儲存空間後再試一次。';

  @override
  String get bootstrapRetry => '重試';

  @override
  String get bootstrapRetrying => '重試中…';

  @override
  String get navHome => '首頁';

  @override
  String get navActivity => '明細';

  @override
  String get navBudgets => '預算';

  @override
  String get navAnalytics => '統計';

  @override
  String get navMore => '更多';

  @override
  String get newTransactionTooltip => '新增交易';

  @override
  String get widgetActionFailed => '無法完成該小工具操作。';

  @override
  String get saveFailedNotice => '上一次變更儲存失敗，目前顯示裝置已儲存的資料。';

  @override
  String get languageSettingsTitle => '語言';

  @override
  String settingsLanguageRowSubtitleSystem(String language) {
    return '跟隨系統（$language）';
  }

  @override
  String get languageSectionAutomatic => '自動';

  @override
  String get languageSectionLanguages => '語言';

  @override
  String get languageSystemDefault => '跟隨系統';

  @override
  String languageSystemDefaultSubtitle(String language) {
    return '目前跟隨裝置：$language';
  }

  @override
  String get languagePreviewTitle => '即時預覽';

  @override
  String get languagePreviewDateLabel => '範例日期';

  @override
  String get languagePreviewAmountLabel => '範例金額';

  @override
  String languageCurrencyIndependenceNote(String code, String symbol) {
    return '顯示語言不會變更你所選的貨幣（$code · $symbol）。';
  }

  @override
  String languageSelectedA11y(String language) {
    return '$language，已選取';
  }

  @override
  String get languageNameEn => '英語';

  @override
  String get languageNameMs => '馬來語';

  @override
  String get languageNameTa => '坦米爾語';

  @override
  String get languageNameZhHans => '簡體中文';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get txTypeExpense => '支出';

  @override
  String get txTypeIncome => '收入';

  @override
  String get txTypeTransfer => '轉帳';

  @override
  String get accountTypeBank => '銀行帳戶';

  @override
  String get accountTypeCash => '現金';

  @override
  String get accountTypeCreditCard => '信用卡';

  @override
  String get accountTypeWallet => '電子錢包';

  @override
  String get accountTypeSavings => '儲蓄';

  @override
  String get accountTypeInvestment => '投資';

  @override
  String get accountDefaultCash => '現金';

  @override
  String get budgetPeriodDaily => '每日';

  @override
  String get budgetPeriodWeekly => '每週';

  @override
  String get budgetPeriodMonthly => '每月';

  @override
  String get budgetPeriodYearly => '每年';

  @override
  String get billingCycleMonthly => '每月';

  @override
  String get billingCycleYearly => '每年';

  @override
  String get loanTypeLent => '借出（應收）';

  @override
  String get loanTypeBorrowed => '借入（應付）';

  @override
  String get assetTypeStocks => '股票與 ETF';

  @override
  String get assetTypeCrypto => '加密貨幣';

  @override
  String get assetTypeRealEstate => '不動產';

  @override
  String get assetTypeCashEquivalent => '定期存款 / 債券';

  @override
  String get assetTypeVehicle => '車輛';

  @override
  String get assetTypeGold => '黃金與大宗商品';

  @override
  String get assetTypeOther => '其他資產';

  @override
  String get catFood => '餐飲美食';

  @override
  String get catGroceries => '日常採買';

  @override
  String get catTransport => '交通運輸';

  @override
  String get catShopping => '購物消費';

  @override
  String get catEntertainment => '休閒娛樂';

  @override
  String get catUtilities => '水電帳單';

  @override
  String get catHealth => '醫療健康';

  @override
  String get catOther => '其他';

  @override
  String get catSalary => '薪資收入';

  @override
  String get catFreelance => '自由接案與副業';

  @override
  String get catInvestment => '股息與利息';

  @override
  String get catOtherIncome => '其他收入';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '歐元';

  @override
  String get currencyGbp => '英鎊';

  @override
  String get currencyInr => '印度盧比';

  @override
  String get currencyJpy => '日圓';

  @override
  String get currencyCad => '加幣';

  @override
  String get currencyAud => '澳幣';

  @override
  String get currencySgd => '新加坡元';

  @override
  String get currencyMyr => '馬來西亞令吉';

  @override
  String get currencyIdr => '印尼盾';

  @override
  String get currencyBrl => '巴西雷亞爾';

  @override
  String get collectionAccounts => '帳戶';

  @override
  String get collectionCategories => '分類';

  @override
  String get collectionTransactions => '交易';

  @override
  String get collectionBudgets => '預算';

  @override
  String get collectionGoals => '目標';

  @override
  String get collectionSubscriptions => '訂閱';

  @override
  String get collectionLoans => '借貸';

  @override
  String get collectionBillSplits => '分帳帳單';

  @override
  String get collectionAssets => '資產';

  @override
  String get collectionTemplates => '範本';

  @override
  String countAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個帳戶',
    );
    return '$_temp0';
  }

  @override
  String countCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個分類',
    );
    return '$_temp0';
  }

  @override
  String countTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '$_temp0';
  }

  @override
  String countBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個預算',
    );
    return '$_temp0';
  }

  @override
  String countGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個目標',
    );
    return '$_temp0';
  }

  @override
  String countSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項訂閱',
    );
    return '$_temp0';
  }

  @override
  String countLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆借貸',
    );
    return '$_temp0';
  }

  @override
  String countBillSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 份分帳帳單',
    );
    return '$_temp0';
  }

  @override
  String countAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項資產',
    );
    return '$_temp0';
  }

  @override
  String countTemplates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個範本',
    );
    return '$_temp0';
  }

  @override
  String get homeDisablePrivacy => '關閉隱私模式';

  @override
  String get homeEnablePrivacy => '開啟隱私模式';

  @override
  String get homeBudgetHealth => '預算概覽';

  @override
  String get homeViewAll => '查看全部';

  @override
  String get homeRecentTransactions => '近期交易';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeNoTransactions => '尚無交易，記錄你的第一筆支出或收入即可開始。';

  @override
  String get homeQuickTemplate => '範本';

  @override
  String homeLoggedTemplate(String name) {
    return '已記錄「$name」';
  }

  @override
  String get homeTemplateLogError => '無法記錄此範本。';

  @override
  String homeRolloverLabel(String amount) {
    return '結轉：$amount';
  }

  @override
  String get homeRolloverHiddenA11y => '結轉：金額已隱藏';

  @override
  String homeBudgetUsedA11y(String name) {
    return '$name預算使用進度';
  }

  @override
  String homeSpentLabel(String amount) {
    return '已支出：$amount';
  }

  @override
  String get homeSpentHiddenA11y => '已支出：金額已隱藏';

  @override
  String homeLimitLabel(String amount) {
    return '限額：$amount';
  }

  @override
  String get homeLimitHiddenA11y => '限額：金額已隱藏';

  @override
  String get homeEstimatedNetWorth => '估算淨資產';

  @override
  String get homeNetWorthFormula => '資產 + 餘額 - 負債';

  @override
  String get carouselTotalBalance => '總餘額';

  @override
  String get carouselAllAccounts => '全部帳戶';

  @override
  String carouselCardOf(String title, int index, int count) {
    return '$title，第 $index / $count 張卡片';
  }

  @override
  String get carouselNextCard => '下一張卡片';

  @override
  String get carouselPrevCard => '上一張卡片';

  @override
  String carouselShowTitle(String title) {
    return '顯示$title';
  }

  @override
  String carouselExcludedSuffix(int count) {
    return '（$count 個不計入）';
  }

  @override
  String get carouselMoneyIn => '流入';

  @override
  String get carouselMoneyOut => '流出';

  @override
  String get carouselNotInTotal => '不計入總計';

  @override
  String get carouselNotInTotalTooltip => '此帳戶不計入總餘額';

  @override
  String carouselOpenAccountHint(String name) {
    return '開啟$name的交易明細';
  }

  @override
  String get txTitle => '明細';

  @override
  String get txAddTooltip => '新增交易';

  @override
  String get txExportTooltip => '將篩選後的交易匯出為試算表';

  @override
  String get txExportEmpty => '沒有可匯出的交易';

  @override
  String get txExportTitle => '匯出交易';

  @override
  String get txSearchLabel => '搜尋交易';

  @override
  String get txSearchHint => '搜尋標題、標籤、人物、地點、分類…';

  @override
  String get txClearSearch => '清除搜尋';

  @override
  String txRemoveFilterTooltip(String label) {
    return '移除篩選：$label';
  }

  @override
  String txResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆結果',
    );
    return '$_temp0';
  }

  @override
  String get txInPrefix => '收入：';

  @override
  String get txOutPrefix => '支出：';

  @override
  String get txNoMatchingTitle => '無符合條件的交易';

  @override
  String get txNoMatchingSubtitle => '沒有符合目前搜尋與篩選條件的記錄。';

  @override
  String get txClearSearchAndFilters => '清除搜尋與篩選';

  @override
  String get txEmptyTitle => '尚無交易';

  @override
  String get txEmptySubtitle => '你的收入、支出和轉帳記錄將顯示在這裡。';

  @override
  String get txOpenFilters => '開啟篩選';

  @override
  String txOpenFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '篩選，已套用 $count 項。開啟篩選',
    );
    return '$_temp0';
  }

  @override
  String get txTileAccountFallback => '帳戶';

  @override
  String get txTileCategoryFallback => '分類';

  @override
  String get txTileTo => '轉至';

  @override
  String get txTileRecurring => '定期';

  @override
  String get txTileOpenHint => '開啟編輯交易';

  @override
  String get sortNewest => '最新優先';

  @override
  String get sortOldest => '最舊優先';

  @override
  String get sortHighest => '金額由高到低';

  @override
  String get sortLowest => '金額由低到高';

  @override
  String get datePresetAllTime => '全部時間';

  @override
  String get datePresetToday => '今天';

  @override
  String get datePresetThisWeek => '本週';

  @override
  String get datePresetThisMonth => '本月';

  @override
  String get datePresetLastMonth => '上月';

  @override
  String get datePresetLast3Months => '近 3 個月';

  @override
  String get datePresetThisYear => '今年';

  @override
  String get datePresetCustom => '自訂日期';

  @override
  String get filterRecurringChip => '定期';

  @override
  String get filterAttachmentChip => '含附件';

  @override
  String get filterTitle => '篩選';

  @override
  String get filterCloseTooltip => '不套用並關閉';

  @override
  String get filterSortBy => '排序方式';

  @override
  String get filterType => '類型';

  @override
  String get filterTypeHint => '不選則顯示全部類型。';

  @override
  String get filterDate => '日期';

  @override
  String get filterSelectDates => '選擇日期';

  @override
  String get filterChangeDates => '變更日期';

  @override
  String get filterAmount => '金額';

  @override
  String get filterAmountHint => '留空表示不限制。';

  @override
  String get filterMinimum => '最小金額';

  @override
  String get filterMaximum => '最大金額';

  @override
  String get filterMinGtMaxError => '最小金額不可大於最大金額';

  @override
  String get filterAccounts => '帳戶';

  @override
  String get filterCategories => '分類';

  @override
  String get filterLabels => '標籤';

  @override
  String get filterPeople => '人物';

  @override
  String get filterPlaces => '地點';

  @override
  String get filterMore => '更多';

  @override
  String get filterRecurringOnly => '僅定期交易';

  @override
  String get filterRecurringOnlySubtitle => '標記為定期重複的交易';

  @override
  String get filterAttachmentOnly => '僅含附件';

  @override
  String get filterNoMatches => '尚無符合條件的交易。';

  @override
  String filterShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '顯示 $count 筆結果',
    );
    return '$_temp0';
  }

  @override
  String get txFormNewTitle => '新增交易';

  @override
  String get txFormEditTitle => '編輯交易';

  @override
  String get txFormDeleteTooltip => '刪除交易';

  @override
  String get txFormDeleteTitle => '刪除交易？';

  @override
  String get txFormDeleteMessage => '這將刪除此交易並更新帳戶餘額。你可以短暫透過下方提示復原此操作。';

  @override
  String get txFormDeleted => '交易已刪除';

  @override
  String get txFormDiscardTitle => '捨棄變更？';

  @override
  String get txFormDiscardMessage => '未儲存的交易明細將會遺失。';

  @override
  String get txFormTitlePayee => '標題 / 商家';

  @override
  String get txFormTitlePayeeA11y => '標題或商家';

  @override
  String get txFormTitleHint => '例如：咖啡、薪資、超市';

  @override
  String get txFormCategory => '分類';

  @override
  String get txFormAccount => '帳戶';

  @override
  String get txFormSourceAccount => '轉出帳戶';

  @override
  String get txFormDestAccount => '轉入帳戶';

  @override
  String txFormDateA11y(String date) {
    return '交易日期，$date';
  }

  @override
  String txFormTimeA11y(String time) {
    return '交易時間，$time';
  }

  @override
  String get txFormAdditionalDetails => '更多詳情（人物、地點、標籤、備註）';

  @override
  String get txFormNotes => '備註';

  @override
  String get txFormNotesHint => '新增說明或備註…';

  @override
  String get txFormPerson => '人物';

  @override
  String get txFormPersonHint => '人物（例如：小陳）';

  @override
  String get txFormPlace => '地點';

  @override
  String get txFormPlaceHint => '地點（例如：機場）';

  @override
  String get txFormNewTag => '新標籤';

  @override
  String get txFormAddTagHint => '新增標籤（例如：工作、旅行）';

  @override
  String get txFormAddTagTooltip => '新增標籤';

  @override
  String get txFormHasAttachment => '已保留收據';

  @override
  String get txFormRapidTitle => '連續記帳模式';

  @override
  String get txFormRapidSubtitle => '保留日期、帳戶和分類，方便連續記錄';

  @override
  String get txFormSaveAsTemplate => '存為範本';

  @override
  String get txFormTemplateSaved => '範本已儲存';

  @override
  String get txFormSaveAndAdd => '儲存並再記一筆';

  @override
  String get txFormSaveTransaction => '儲存交易';

  @override
  String get txFormSavedNext => '已儲存，可繼續記錄下一筆。';

  @override
  String txFormTypeA11y(String type) {
    return '$type交易類型';
  }

  @override
  String get txErrEnterTitle => '請輸入標題或商家';

  @override
  String get txErrInvalidCalc => '計算式無效（請檢查是否除以零）';

  @override
  String get txErrEnterAmount => '請輸入大於 0 的金額';

  @override
  String get txErrSelectAccount => '請選擇帳戶';

  @override
  String get txErrSelectDestAccount => '請選擇轉入帳戶';

  @override
  String get txErrSameAccount => '轉出與轉入帳戶不可相同';

  @override
  String get calcNextNumber => '下一個數字';

  @override
  String get calcRemoveLast => '復原上一步';

  @override
  String get calcClearAmount => '清除金額';

  @override
  String get calcResultPrefix => '結果：';

  @override
  String get calcInvalid => '計算無效';

  @override
  String calcCalculationA11y(String expr) {
    return '計算式：$expr';
  }

  @override
  String calcThenOp(String op) {
    return '然後$op';
  }

  @override
  String get calcEqualsA11y => '計算結果';

  @override
  String calcAddAmountA11y(int value) {
    return '加 $value';
  }

  @override
  String get budgetsTitle => '預算';

  @override
  String get budgetsAddTooltip => '新增預算';

  @override
  String get budgetsNewTooltip => '新建預算';

  @override
  String get budgetsEmptyTitle => '尚無預算';

  @override
  String get budgetsEmptySubtitle => '建立預算以掌握支出，並支援餘額結轉。';

  @override
  String get budgetsCreate => '建立預算';

  @override
  String get budgetsEditTitle => '編輯預算';

  @override
  String get budgetsDeleteTooltip => '刪除預算';

  @override
  String get budgetsDeleteTitle => '刪除預算？';

  @override
  String budgetsDeleteMessage(String name) {
    return '「$name」將被移除，不影響現有交易。';
  }

  @override
  String get budgetsDeleted => '預算已刪除';

  @override
  String get budgetsOverBudget => '已超支';

  @override
  String get budgetsSpent => '已支出';

  @override
  String get budgetsRemaining => '剩餘';

  @override
  String get budgetsEffectiveLimit => '有效限額';

  @override
  String budgetsCarriedOver(String amount) {
    return '上期結轉：$amount';
  }

  @override
  String get budgetsCarriedOverHiddenA11y => '上期結轉：金額已隱藏';

  @override
  String budgetsOverspentLast(String amount) {
    return '上期超支：$amount';
  }

  @override
  String get budgetsOverspentLastHiddenA11y => '上期超支：金額已隱藏';

  @override
  String get budgetsNameLabel => '預算名稱';

  @override
  String get budgetsNameHint => '例如：餐飲、娛樂、採買';

  @override
  String get budgetsLimitLabel => '支出限額';

  @override
  String get budgetsPeriodLabel => '預算週期';

  @override
  String get budgetsRolloverTitle => '啟用餘額結轉';

  @override
  String get budgetsRolloverSubtitle => '將未使用金額結轉至下期，或扣除超支金額';

  @override
  String get budgetsInitialRollover => '初始結轉餘額（可正可負）';

  @override
  String get budgetsIncludedCategories => '包含分類';

  @override
  String get budgetsAllCategoriesHint => '不選則預設包含全部支出分類';

  @override
  String budgetsOrphanCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已清除 $count 個失效的分類篩選，儲存後生效。',
    );
    return '$_temp0';
  }

  @override
  String get budgetsErrName => '請輸入預算名稱';

  @override
  String get budgetsErrLimit => '請輸入大於 0 的預算限額';

  @override
  String get analyticsTitle => '統計與報表';

  @override
  String get analyticsExportPdfTooltip => '匯出 PDF 報表';

  @override
  String get analyticsCreatingPdf => '正在產生 PDF';

  @override
  String get analyticsPdfFailed => '無法產生 PDF，請重試。';

  @override
  String get analyticsExportPdfTitle => '匯出 PDF 報表';

  @override
  String get analyticsPeriodThisMonth => '本月';

  @override
  String get analyticsPeriodLast3Months => '近 3 個月';

  @override
  String get analyticsPeriodThisYear => '今年';

  @override
  String get analyticsPeriodAllTime => '全部時間';

  @override
  String get analyticsTotalIncome => '總收入';

  @override
  String get analyticsTotalExpense => '總支出';

  @override
  String get analyticsNetCashFlow => '淨現金流';

  @override
  String get analyticsTrendTitle => '收支對比';

  @override
  String get analyticsLegendIn => '收入';

  @override
  String get analyticsLegendOut => '支出';

  @override
  String analyticsTrendA11y(String summary) {
    return '近 6 個月收支對比。$summary';
  }

  @override
  String analyticsTrendMonthHidden(String month) {
    return '$month：收入已隱藏，支出已隱藏';
  }

  @override
  String analyticsTrendMonth(String month, String income, String expense) {
    return '$month：收入$income，支出$expense';
  }

  @override
  String get analyticsSpendingByCategory => '分類支出';

  @override
  String get analyticsNoExpenses => '此期間尚無支出記錄。';

  @override
  String get analyticsPdfBannerTitle => '匯出財務報表';

  @override
  String get analyticsPdfBannerSubtitle => '產生可列印的 PDF，含帳戶餘額與交易明細。';

  @override
  String get moreTitle => '更多功能';

  @override
  String get moreAccounts => '帳戶';

  @override
  String moreAccountsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個銀行、現金與信用卡',
    );
    return '$_temp0';
  }

  @override
  String get moreCategories => '分類';

  @override
  String moreCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個分類',
    );
    return '$_temp0';
  }

  @override
  String get moreGoals => '儲蓄目標';

  @override
  String moreGoalsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個目標',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptions => '訂閱與帳單';

  @override
  String moreSubscriptionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項定期服務',
    );
    return '$_temp0';
  }

  @override
  String get moreTemplates => '範本';

  @override
  String get moreTemplatesEmptySub => '一鍵記錄常買項目';

  @override
  String moreTemplatesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個快捷範本',
    );
    return '$_temp0';
  }

  @override
  String moreTemplatesAttentionSub(int total, int broken) {
    return '$total 個範本 • $broken 個待處理';
  }

  @override
  String get moreLoans => '借貸記錄';

  @override
  String moreLoansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆未結清',
    );
    return '$_temp0';
  }

  @override
  String get moreBillSplitter => '分帳工具';

  @override
  String moreBillSplitterSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 份多人帳單',
    );
    return '$_temp0';
  }

  @override
  String get moreAssets => '資產與淨資產';

  @override
  String moreAssetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項資產',
    );
    return '$_temp0';
  }

  @override
  String get moreTags => '標籤、人物與地點';

  @override
  String moreTagsSub(int tags, int people) {
    return '$tags 個標籤，$people 位聯絡人';
  }

  @override
  String get moreWidgets => '主畫面小工具';

  @override
  String get moreSettings => '設定';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionAppearance => '外觀';

  @override
  String get settingsThemeSystem => '跟隨系統';

  @override
  String get settingsThemeLight => '淺色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsSectionPreferences => '偏好設定';

  @override
  String get settingsPrimaryCurrency => '主要貨幣';

  @override
  String get settingsPrivacyMode => '隱私模式';

  @override
  String get settingsExpenseCapture => '自動記帳提醒';

  @override
  String get settingsExpenseCaptureSub => '從付款通知中建議記錄支出';

  @override
  String get settingsSectionBackup => '備份與還原';

  @override
  String get settingsBackupData => '備份我的資料';

  @override
  String get settingsBackupDataSub => '完整備份（JSON），可用於還原全部資料。';

  @override
  String get settingsRestoreData => '從備份還原';

  @override
  String get settingsRestoreDataSub => 'JSON 備份將取代現有資料；CSV 檔案將追加交易。';

  @override
  String get settingsExportCsv => '匯出為試算表';

  @override
  String get settingsExportCsvSub => '僅交易記錄（CSV），非完整備份。';

  @override
  String get settingsUndoRestore => '復原上次還原 / 重設';

  @override
  String get settingsUndoRestoreTitle => '復原上次還原 / 重設？';

  @override
  String get settingsUndoRestoreMessage => '這將把目前資料還原為操作前的狀態。';

  @override
  String get settingsRestoringPrev => '正在還原先前資料…';

  @override
  String get settingsPrevRestored => '已還原先前資料。';

  @override
  String get settingsNothingToUndo => '沒有可復原的操作。';

  @override
  String get settingsSectionAbout => '關於';

  @override
  String get settingsAboutLegal => '關於與法律資訊';

  @override
  String get settingsSectionDanger => '危險操作';

  @override
  String get settingsResetAll => '重設所有資料';

  @override
  String get settingsResetTitle => '確定重設所有資料？';

  @override
  String get settingsResetMessage =>
      '所有帳戶、交易、預算、目標及其他帳本記錄將被清空。清空後可立即復原帳本記錄，但通知擷取佇列和已核准應用程式會立即清除。';

  @override
  String get settingsResetConfirm => '全部重設';

  @override
  String get settingsResetting => '正在重設資料…';

  @override
  String get settingsResetFailed => '無法重設資料，未清空任何內容。';

  @override
  String get settingsResetDone => '所有資料已重設。';

  @override
  String get settingsPreparingBackup => '正在準備備份…';

  @override
  String get settingsBackupFailed => '無法準備備份檔案，請重試。';

  @override
  String get settingsBackupShareTitle => '備份你的資料';

  @override
  String get settingsPreparingCsv => '正在準備試算表…';

  @override
  String get settingsCsvFailed => '無法準備試算表，請重試。';

  @override
  String get settingsCsvShareTitle => '匯出為試算表';

  @override
  String settingsAndMore(int count) {
    return '…以及其他 $count 項';
  }

  @override
  String get settingsFileTooLarge => '檔案過大，無法匯入（超過 30 MB）。';

  @override
  String get settingsInvalidFileExt => '請選擇 .json 備份檔或 .csv 試算表檔。';

  @override
  String get settingsReadingFile => '正在讀取檔案…';

  @override
  String get settingsCorruptUtf8 => '該備份檔案已損壞或不是有效的 UTF-8 文字。';

  @override
  String get settingsImportFailed => '無法匯入此檔案，請重試。';

  @override
  String get settingsCheckingBackup => '正在檢查備份…';

  @override
  String settingsRestoreFailed(String error) {
    return '還原失敗：$error';
  }

  @override
  String get settingsReplaceAllTitle => '取代所有資料？';

  @override
  String get settingsRestoreConfirm => '還原';

  @override
  String get settingsRestoring => '正在還原資料…';

  @override
  String get settingsRestoreSuccess => '備份還原成功。';

  @override
  String get settingsRestoredWithNotes => '已還原（含提示）';

  @override
  String get settingsReadingCsv => '正在讀取 CSV…';

  @override
  String settingsCsvDupes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列已存在，已略過。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列未辨識帳戶名稱，已使用首個帳戶。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列未辨識分類名稱，已使用預設分類。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvDefaultDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列無日期，將記為今天。',
    );
    return '$_temp0';
  }

  @override
  String settingsCsvSignInferred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列無類型，已依正負號判斷收支。',
    );
    return '$_temp0';
  }

  @override
  String get settingsCsvSignUnavailable => '部分列無類型且金額符號相同，已作為支出匯入。';

  @override
  String get settingsCsvNothingNew => '沒有新資料可匯入：這些列已存在。';

  @override
  String get settingsCsvEmpty => '沒有可匯入的交易。';

  @override
  String get settingsImportNotes => '匯入說明';

  @override
  String get settingsImporting => '正在匯入…';

  @override
  String get settingsImportSaveFailed => '無法儲存匯入的交易，未新增任何內容，請重試。';

  @override
  String settingsImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯入 $count 筆交易。',
    );
    return '$_temp0';
  }

  @override
  String get restoreSummaryContains => '此備份包含：';

  @override
  String restoreSummaryContainsDate(String date) {
    return '此備份建立於 $date，包含：';
  }

  @override
  String get restoreSummaryReplace => '它將取代你目前的資料：';

  @override
  String restoreSummaryCarriedOver(String items) {
    return '此舊版備份不包含$items，因此將保留你現有的記錄。';
  }

  @override
  String get restoreSummaryUndoNote => '目前資料會先被儲存，之後可在設定中復原。';

  @override
  String get restoreSummaryNothing => '無記錄';

  @override
  String csvPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 筆交易？',
    );
    return '$_temp0';
  }

  @override
  String get csvTotalExpenses => '支出合計';

  @override
  String get csvTotalIncome => '收入合計';

  @override
  String get csvTotalTransfers => '轉帳合計';

  @override
  String get csvHideAmounts => '隱藏金額';

  @override
  String get csvShowAmounts => '顯示金額';

  @override
  String csvPreviewHiddenA11y(String title) {
    return '$title，金額已隱藏';
  }

  @override
  String csvSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將略過 $count 列。',
    );
    return '$_temp0';
  }

  @override
  String csvDupesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已略過 $count 筆重複項。',
    );
    return '$_temp0';
  }

  @override
  String csvNoDateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列無日期，將記為今天。',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultAccNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列使用首個帳戶。',
    );
    return '$_temp0';
  }

  @override
  String csvDefaultCatNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列使用預設分類。',
    );
    return '$_temp0';
  }

  @override
  String get csvNoTypeExpense => '無類型的列將作為支出新增。';

  @override
  String get csvUndoRightAfter => '匯入後可立即復原。';

  @override
  String csvImportButton(int count) {
    return '匯入 $count 筆';
  }

  @override
  String get accountsTitle => '帳戶';

  @override
  String get accountsAddTooltip => '新增帳戶';

  @override
  String get accountsExcludedBadge => '不計入';

  @override
  String get accountsDeleteTitle => '刪除帳戶？';

  @override
  String accountsDeleteMessage(String name) {
    return '「$name」將被移除。仍有關聯交易的帳戶無法刪除。';
  }

  @override
  String get accountsDeleted => '帳戶已刪除';

  @override
  String get accountsEditTitle => '編輯帳戶';

  @override
  String get accountsNewTitle => '新建帳戶';

  @override
  String get accountsNameLabel => '帳戶名稱';

  @override
  String get accountsNameHint => '例如：常用銀行、現金錢包';

  @override
  String get accountsErrName => '請輸入帳戶名稱';

  @override
  String get accountsCurrentBalance => '目前餘額';

  @override
  String get accountsInitialBalance => '初始餘額';

  @override
  String get accountsTypeLabel => '帳戶類型';

  @override
  String get accountsColorAccent => '強調色';

  @override
  String get accountsExcludeSwitch => '不計入總餘額';

  @override
  String get accountsUpdateButton => '更新帳戶';

  @override
  String get accountsMinOneRequired => '至少需要保留一個帳戶。';

  @override
  String accountsStillInUse(String usage) {
    return '此帳戶仍被 $usage 使用，請先轉移或刪除相關記錄。';
  }

  @override
  String get categoriesTitle => '分類';

  @override
  String get categoriesAddTooltip => '新增分類';

  @override
  String get categoriesEditTitle => '編輯分類';

  @override
  String get categoriesNewTitle => '新建分類';

  @override
  String get categoriesNameLabel => '分類名稱';

  @override
  String get categoriesNameHint => '例如：採買、健身、薪資';

  @override
  String get categoriesErrName => '請輸入分類名稱';

  @override
  String get categoriesErrDuplicate => '該分類名稱已存在';

  @override
  String get categoriesSelectIcon => '選擇圖示';

  @override
  String get categoriesColorPalette => '顏色';

  @override
  String get categoriesUpdateButton => '更新分類';

  @override
  String get categoriesDeleteAction => '刪除分類';

  @override
  String get categoriesDeleteTitle => '刪除分類？';

  @override
  String categoriesDeleteMessage(String name, String fallback) {
    return '使用「$name」的交易、預算、訂閱和範本將移至「$fallback」。';
  }

  @override
  String get categoriesCannotDeleteDefault => '這是預設分類，無法刪除。';

  @override
  String get goalsTitle => '儲蓄目標';

  @override
  String get goalsNewTooltip => '新建目標';

  @override
  String get goalsEmptyTitle => '尚無儲蓄目標';

  @override
  String get goalsEmptySubtitle => '為緊急預備金、旅行或大額消費設定目標吧！';

  @override
  String get goalsCreate => '建立目標';

  @override
  String get goalsEditTitle => '編輯目標';

  @override
  String get goalsNewTitle => '新建儲蓄目標';

  @override
  String get goalsDeleteTooltip => '刪除目標';

  @override
  String get goalsDeleteTitle => '刪除目標？';

  @override
  String goalsDeleteMessage(String name) {
    return '刪除「$name」？刪除後可立即復原。';
  }

  @override
  String goalsDeleted(String name) {
    return '已刪除「$name」';
  }

  @override
  String goalsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩餘 $count 天',
      zero: '今日到期',
    );
    return '$_temp0';
  }

  @override
  String get goalsPastDue => '已過目標日期';

  @override
  String get goalsEditTooltip => '編輯目標';

  @override
  String goalsSavedA11y(String name) {
    return '$name已存進度';
  }

  @override
  String get goalsSavedLabel => '已存';

  @override
  String get goalsTargetLabel => '目標';

  @override
  String get goalsAddFunds => '存入資金';

  @override
  String goalsContributeTitle(String name) {
    return '存入「$name」';
  }

  @override
  String get goalsAmountToAdd => '存入金額';

  @override
  String get goalsNoteOptional => '備註（選填）';

  @override
  String goalsAddedFunds(String amount, String name) {
    return '已向 $name 存入 $amount。';
  }

  @override
  String get goalsNameLabel => '目標名稱';

  @override
  String get goalsNameHint => '例如：緊急預備金、新電腦、旅行';

  @override
  String get goalsTargetAmount => '目標金額';

  @override
  String get goalsCurrentSaved => '目前已存';

  @override
  String get goalsStartingAmount => '初始金額';

  @override
  String get goalsTargetDate => '目標日期';

  @override
  String goalsTargetDateA11y(String date) {
    return '目標日期，$date';
  }

  @override
  String get goalsNotesHint => '備註或心願…';

  @override
  String get goalsErrName => '請輸入目標名稱';

  @override
  String get goalsErrTarget => '目標金額必須大於 0';

  @override
  String get errAmountGtZero => '請輸入大於 0 的金額';

  @override
  String get subsTitle => '訂閱與帳單';

  @override
  String get subsAddTooltip => '新增訂閱';

  @override
  String get subsMonthlyBurnRate => '月均開銷';

  @override
  String subsActiveCount(int count) {
    return '$count 項進行中';
  }

  @override
  String get subsPausedBadge => '已暫停';

  @override
  String get subsEmptyTitle => '尚無訂閱';

  @override
  String get subsEmptySubtitle => '一站式追蹤影音會員、健身房及續訂提醒。';

  @override
  String subsDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天後到期',
      one: '明日到期',
      zero: '今日到期',
    );
    return '$_temp0';
  }

  @override
  String get subsPaidCycle => '本週期已付';

  @override
  String get subsNeedsAttention => '待處理：帳戶或支出分類已缺失，點擊修復。';

  @override
  String subsActiveA11y(String name) {
    return '$name已啟用';
  }

  @override
  String get subsPausedTooltip => '已暫停的訂閱無法記帳';

  @override
  String get subsFixFirstTooltip => '請先修復缺失的帳戶或分類';

  @override
  String get subsLogExpenseTooltip => '將本次扣款記為支出';

  @override
  String get subsLogAgainTitle => '再次記錄？';

  @override
  String subsLogAgainMessage(String name) {
    return '「$name」本週期已記錄過一次，是否再記一筆？';
  }

  @override
  String get subsLogAnyway => '仍然記錄';

  @override
  String get subsLogFailed => '無法記錄該訂閱扣款。';

  @override
  String subsLoggedNotice(String name) {
    return '已將 $name 記為支出';
  }

  @override
  String get subsDeleteTitle => '刪除訂閱？';

  @override
  String subsDeleteMessage(String name) {
    return '將停止追蹤「$name」。';
  }

  @override
  String get subsDeleted => '訂閱已刪除';

  @override
  String get subsEditTitle => '編輯訂閱';

  @override
  String get subsNewTitle => '新建訂閱';

  @override
  String get subsServiceName => '服務名稱';

  @override
  String get subsServiceHint => '例如：Netflix、Spotify、健身房、iCloud';

  @override
  String get subsErrName => '請輸入服務名稱';

  @override
  String get subsBillingCycle => '扣款週期';

  @override
  String subsBillingDay(int day) {
    return '每月扣款日：$day 日';
  }

  @override
  String subsBillingDayA11y(int day) {
    return '每月 $day 日扣款';
  }

  @override
  String get subsBillingMonth => '扣款月份';

  @override
  String get subsUpdateButton => '更新訂閱';

  @override
  String get loansTitle => '借貸記錄';

  @override
  String loansTabLent(int count) {
    return '借出（$count）';
  }

  @override
  String loansTabBorrowed(int count) {
    return '借入（$count）';
  }

  @override
  String get loansAddTooltip => '新增借貸';

  @override
  String get loansTheyOweMe => '對方欠我';

  @override
  String get loansIOweThem => '我欠對方';

  @override
  String get loansEmptyLentTitle => '尚無借出';

  @override
  String get loansEmptyBorrowedTitle => '尚無借入';

  @override
  String get loansEmptyLentSub => '記錄借給朋友或同事的錢。';

  @override
  String get loansEmptyBorrowedSub => '記錄你向他人借入的錢。';

  @override
  String get loansLogLent => '記錄借出';

  @override
  String get loansLogBorrowed => '記錄借入';

  @override
  String loansDueDatePrefix(String date) {
    return '到期 $date';
  }

  @override
  String get loansSettled => '已結清';

  @override
  String loansRemainingOf(String amount) {
    return '剩餘（總計 $amount）';
  }

  @override
  String get loansRemainingHiddenA11y => '剩餘金額已隱藏';

  @override
  String loansRepaymentA11y(String name) {
    return '與$name的還款進度';
  }

  @override
  String get loansDeleteTitle => '刪除此筆借貸？';

  @override
  String loansDeleteMessage(String name) {
    return '與 $name 的借貸及其還款記錄將被移除。';
  }

  @override
  String get loansDeleted => '借貸已刪除';

  @override
  String get loansRecordPayment => '記錄還款';

  @override
  String get loansNewTitle => '新建借貸';

  @override
  String get loansSegLent => '我借出（應收）';

  @override
  String get loansSegBorrowed => '我借入（應付）';

  @override
  String get loansContactName => '聯絡人';

  @override
  String get loansContactHint => '例如：王小明、陳小華';

  @override
  String get loansErrContact => '請輸入聯絡人姓名';

  @override
  String get loansNotesReason => '備註 / 原因（選填）';

  @override
  String loansDueDateA11y(String date) {
    return '到期日，$date';
  }

  @override
  String get loansSelectDueDate => '選擇到期日';

  @override
  String loansDueLabel(String date) {
    return '到期：$date';
  }

  @override
  String loansRecordTitle(String name) {
    return '記錄還款（$name）';
  }

  @override
  String get loansPaymentAmount => '還款金額';

  @override
  String get loansPaymentNoteHint => '備註（例如：轉帳、現金）';

  @override
  String get loansConfirmPayment => '確認還款';

  @override
  String loansCappedNotice(String amount) {
    return '已記錄剩餘欠款 $amount。';
  }

  @override
  String get billsTitle => '分帳工具';

  @override
  String get billsNewTooltip => '新建分帳';

  @override
  String get billsEmptyTitle => '尚無分帳帳單';

  @override
  String get billsEmptySubtitle => '與朋友輕鬆分攤聚餐、旅行和採買費用。';

  @override
  String get billsSplitAction => '發起分帳';

  @override
  String billsSummary(String total, String collected) {
    return '總計 $total，已收 $collected';
  }

  @override
  String get billsSummaryHiddenA11y => '總計：已隱藏，已收：已隱藏';

  @override
  String get billsDeleteTitle => '刪除此帳單？';

  @override
  String billsDeleteMessage(String title) {
    return '「$title」及其收款狀態將被移除。';
  }

  @override
  String get billsDeleted => '帳單已刪除';

  @override
  String billsCollectedA11y(String title) {
    return '$title收款進度';
  }

  @override
  String get billsParticipantsLabel => '參與人：';

  @override
  String billsMarkUnpaid(String name) {
    return '將$name標記為未付';
  }

  @override
  String billsMarkPaid(String name) {
    return '將$name標記為已付';
  }

  @override
  String get billsNewSheetTitle => '發起新分帳';

  @override
  String get billsTitleLabel => '帳單標題';

  @override
  String get billsTitleHint => '例如：朋友聚餐、民宿、自駕遊';

  @override
  String get billsTotalLabel => '帳單總額';

  @override
  String get billsNamesLabel => '參與人（以逗號分隔）';

  @override
  String get billsNamesHint => '例如：小明、小華、我';

  @override
  String get billsErrTitle => '請輸入帳單標題';

  @override
  String get billsErrNames => '請至少輸入一位參與人';

  @override
  String get billsCreateButton => '均攤並建立';

  @override
  String get assetsTitle => '資產與淨資產';

  @override
  String get assetsAddTooltip => '新增資產';

  @override
  String get assetsTotalNetWorth => '總淨資產';

  @override
  String get assetsBankAndCash => '銀行與現金';

  @override
  String get assetsTrackedAssets => '已記錄資產';

  @override
  String get assetsMoneyLent => '應收借出';

  @override
  String get assetsDebtsOwed => '應付負債';

  @override
  String get assetsEmptyTitle => '尚無資產記錄';

  @override
  String get assetsEmptySubtitle => '與日常收支一起追蹤投資、不動產、黃金和加密資產。';

  @override
  String get assetsAddFirst => '新增第一項資產';

  @override
  String assetsUpdatedMeta(String type, String date) {
    return '$type，更新於 $date';
  }

  @override
  String get assetsEditTooltip => '編輯資產';

  @override
  String get assetsDeleteTooltip => '刪除資產';

  @override
  String get assetsDeleteTitle => '刪除資產？';

  @override
  String assetsDeleteMessage(String name) {
    return '「$name」將從淨資產中移除。';
  }

  @override
  String get assetsDeleted => '資產已刪除';

  @override
  String get assetsEditTitle => '編輯資產';

  @override
  String get assetsNewTitle => '新建資產';

  @override
  String get assetsNameLabel => '資產名稱';

  @override
  String get assetsNameHint => '例如：指數基金、比特幣、公寓';

  @override
  String get assetsErrName => '請輸入資產名稱';

  @override
  String get assetsErrValue => '請輸入大於 0 的價值';

  @override
  String get assetsCurrentValue => '目前價值';

  @override
  String get assetsCategoryLabel => '資產類別';

  @override
  String get assetsUpdateButton => '更新資產';

  @override
  String get tagsTitle => '標籤、人物與地點';

  @override
  String tagsTabLabels(int count) {
    return '標籤（$count）';
  }

  @override
  String tagsTabPeople(int count) {
    return '人物（$count）';
  }

  @override
  String tagsTabPlaces(int count) {
    return '地點（$count）';
  }

  @override
  String get tagsEmpty => '尚無記錄。在交易中新增標籤、聯絡人或地點後，它們會顯示在這裡。';

  @override
  String tagsTxBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆',
    );
    return '$_temp0';
  }

  @override
  String get templatesTitle => '範本';

  @override
  String get templatesAddTooltip => '建立新範本';

  @override
  String get templatesEmptyTitle => '尚無範本';

  @override
  String get templatesEmptySubtitle => '儲存常買項目（如咖啡、午餐），一鍵快速記帳。';

  @override
  String get templatesCreate => '建立範本';

  @override
  String templatesAttentionBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個範本需要處理，其關聯帳戶或分類已被刪除。',
    );
    return '$_temp0';
  }

  @override
  String get templatesNoAccount => '無帳戶';

  @override
  String get templatesNoCategory => '無分類';

  @override
  String templatesNeedsAttentionPrefix(String issue) {
    return '需要處理：$issue';
  }

  @override
  String templatesMoreActions(String name) {
    return '$name的更多操作';
  }

  @override
  String get templatesFixButton => '修復此範本';

  @override
  String templatesLogNow(String name) {
    return '立即記錄「$name」';
  }

  @override
  String templatesDuplicated(String name) {
    return '已複製「$name」';
  }

  @override
  String get templatesDeleteTitle => '刪除範本？';

  @override
  String templatesDeleteMessage(String name) {
    return '「$name」將被移除，不影響已記錄的交易。';
  }

  @override
  String get templatesDeleted => '範本已刪除';

  @override
  String get templatesEditTitle => '編輯範本';

  @override
  String get templatesNewTitle => '新建範本';

  @override
  String get templatesEditorHint => '範本可自動填入交易資訊，一鍵即可完成記帳。';

  @override
  String templatesIssueBanner(String issues) {
    return '使用前請先修復：$issues';
  }

  @override
  String get templatesNameLabel => '範本名稱';

  @override
  String get templatesNameHint => '例如：晨間咖啡';

  @override
  String get templatesTypeA11y => '交易類型';

  @override
  String get templatesPayeeLabel => '商家或說明（選填）';

  @override
  String get templatesPayeeHelper => '顯示在交易中，預設使用範本名稱。';

  @override
  String get templatesNotesLabel => '備註（選填）';

  @override
  String get templatesSaveChanges => '儲存變更';

  @override
  String get templatesSaveButton => '儲存範本';

  @override
  String get templatesSelectorEmpty => '尚無儲存的範本。';

  @override
  String get templatesSelectorBroken => '需要處理，請在管理中修復。';

  @override
  String templatesSelectorHiddenA11y(String title) {
    return '$title，金額已隱藏';
  }

  @override
  String get captureTitle => '自動記帳提醒';

  @override
  String get captureDisclosureTitle => '允許讀取付款通知？';

  @override
  String get captureDisclosureBody =>
      '為建議記錄支出，Coinpath 會在本機讀取新通知（包括應用程式關閉時）以識別付款資訊。\n\n• 對於你啟用的應用程式，僅儲存金額、商家、名稱與時間供你審核。\n• 對於新偵測到的付款應用程式，僅保留首筆付款供你審核並決定是否啟用。\n• 忽略聊天、簡訊和電子郵件應用程式。\n• 所有內容均保留在本機，通知原文絕不儲存或上傳。\n\n你可以隨時關閉此功能。';

  @override
  String get captureNotNow => '暫不';

  @override
  String get captureAgree => '同意';

  @override
  String get captureNoAccessSettings => '此裝置不支援通知存取權限。';

  @override
  String get captureNoAppInfo => '無法開啟應用程式資訊設定。';

  @override
  String get captureReconnected => '監聽器已重新連線。';

  @override
  String get captureStillPaused => '仍處於暫停狀態，請關閉後重新開啟通知存取權限。';

  @override
  String get captureToggleTitle => '讀取付款通知';

  @override
  String get captureToggleSubtitle => '僅建議記錄支出供你審核，不會自動入帳。';

  @override
  String get captureNeedAccessMsg => '請開啟通知存取權限。若開關為灰色，請在應用程式資訊中點擊 ⋮ 並允許受限設定。';

  @override
  String get captureOpenSettings => '開啟設定';

  @override
  String get captureAppInfo => '應用程式資訊';

  @override
  String get capturePausedMsg => 'Android 已暫停監聽，請點擊重新連線或在應用程式資訊中設為無限制。';

  @override
  String get captureReconnect => '重新連線';

  @override
  String captureToReviewHeader(int count) {
    return '待審核（$count）';
  }

  @override
  String get captureAppsHeader => '監聽的應用程式';

  @override
  String get captureNoAppsTitle => '尚無應用程式';

  @override
  String get captureNoAppsSubtitle => '銀行或電子錢包發送付款通知後，將在此列出。';

  @override
  String get captureMissingTitle => '遺漏了付款通知？';

  @override
  String get captureMissingSubtitle =>
      '部分手機會在背景停止應用程式。請在應用程式資訊中將電池設為「無限制」。強制停止也會暫停識別，直到再次開啟 Coinpath。';

  @override
  String captureSavedEnabled(String app) {
    return '已儲存並啟用 $app。';
  }

  @override
  String captureSavedStillOff(String app) {
    return '已儲存。$app 仍未啟用，可在擷取設定中開啟。';
  }

  @override
  String get captureNewApp => '新應用程式';

  @override
  String get captureMaybeRecorded => '可能已記錄';

  @override
  String get captureOtherCurrency => '其他貨幣：請手動輸入金額';

  @override
  String captureDismissTooltip(String title) {
    return '忽略$title';
  }

  @override
  String captureReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆付款待審核',
    );
    return '$_temp0';
  }

  @override
  String get widgetQuickAdd => '快速記帳';

  @override
  String get widgetOverview => '總覽';

  @override
  String get widgetBudgets => '預算';

  @override
  String get widgetsTitle => '主畫面小工具';

  @override
  String get widgetsPinFallback => '長按主畫面空白處，然後選擇「小工具」。';

  @override
  String get widgetsIosHint => '長按主畫面空白處，點擊 +，然後搜尋 Coinpath。';

  @override
  String get widgetsAdded => '已新增';

  @override
  String widgetsAddedA11y(String title) {
    return '$title小工具已新增至主畫面';
  }

  @override
  String widgetsConfirmingA11y(String title) {
    return '正在確認$title小工具';
  }

  @override
  String widgetsAddA11y(String title) {
    return '將$title小工具新增至主畫面';
  }

  @override
  String get exportTitleDefault => '匯出檔案';

  @override
  String get exportSaveDevice => '儲存至裝置';

  @override
  String get exportShare => '分享';

  @override
  String exportSavedNotice(String fileName) {
    return '已儲存 $fileName';
  }

  @override
  String get exportFailedNotice => '無法匯出檔案，請重試。';

  @override
  String get aboutLegalTitle => '關於與法律資訊';

  @override
  String get aboutPrivacyPolicy => '隱私權政策';

  @override
  String get aboutTermsOfService => '服務條款';

  @override
  String get aboutReplayIntro => '重看介紹';

  @override
  String legalMeta(String date, int version) {
    return '最近更新：$date  ·  版本 $version';
  }

  @override
  String get legalContactTitle => '問題諮詢、隱私請求或資料刪除';

  @override
  String get legalSendEmail => '傳送郵件';

  @override
  String get legalCopyEmail => '複製電子郵件地址';

  @override
  String legalNoEmailApp(String email) {
    return '找不到郵件應用程式，請寄信至 $email。';
  }

  @override
  String get legalEmailCopied => '已複製電子郵件地址';

  @override
  String get reconsentTitle => '我們更新了條款';

  @override
  String get reconsentBody => '請查閱更新後的服務條款與隱私權政策以繼續使用 Coinpath。你裝置上的記錄不受影響。';

  @override
  String get reconsentReadTerms => '閱讀服務條款';

  @override
  String get reconsentReadPrivacy => '閱讀隱私權政策';

  @override
  String get reconsentAccept => '同意並繼續';

  @override
  String get reconsentSaveFailed => '無法儲存你的選擇，請重試。';

  @override
  String get onboardingSlide1Title => '財務狀況，一目了然';

  @override
  String get onboardingSlide1Body => '在手機上的私人帳本裡追蹤帳戶、支出、預算與儲蓄目標。';

  @override
  String get onboardingSlide1PreviewLabel => '首頁範例：收支餘額卡片與近期交易';

  @override
  String get onboardingSlide2Title => '幾秒完成記帳';

  @override
  String get onboardingSlide2Body =>
      '使用內建計算機按鈕累加金額，例如 12.50 + 3.20。將常買項目存為範本，一鍵記帳。';

  @override
  String get onboardingSlide2PreviewLabel => '金額算式計算與範本快捷範例';

  @override
  String get onboardingSlide3Title => '隱私優先設計';

  @override
  String get onboardingSlide3Body => '資料儲存在本裝置上，手機內建的備份可能會保留副本。';

  @override
  String get onboardingSlide3Point1 => '無帳號、無廣告、無追蹤。';

  @override
  String get onboardingSlide3Point2 =>
      '手動記帳無需任何特殊權限。僅在你開啟自動擷取支出時才需要選用的通知存取權限；Coinpath 絕不要求相機、聯絡人或位置權限。';

  @override
  String get onboardingSlide3Point3 => '僅在你主動備份或匯出時才會儲存或分享檔案。';

  @override
  String get onboardingSlide3Point4 => '隨時可在設定中匯出或重設資料。';

  @override
  String get onboardingSkip => '略過';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingDone => '完成';

  @override
  String get onboardingGetStarted => '開始使用';

  @override
  String get onboardingTickToContinue => '請確認條款和年齡要求以繼續。';

  @override
  String onboardingPageOf(int index, int count) {
    return '第 $index / $count 頁';
  }

  @override
  String get onboardingReplayAgreed => '你已同意目前條款。';

  @override
  String onboardingReplayAgreedOn(String date) {
    return '你已於 $date 同意目前條款。';
  }

  @override
  String get onboardingSampleBadge => '範例';

  @override
  String get onboardingSampleBreakfast => '早餐';

  @override
  String get onboardingSampleTrain => '捷運';

  @override
  String get onboardingSampleCoffee => '咖啡';

  @override
  String get onboardingSampleScreen => '範例畫面';

  @override
  String get reorderMoveEarlier => '向前移動';

  @override
  String get reorderMoveLater => '向後移動';

  @override
  String get calcOpPlus => '加';

  @override
  String get calcOpMinus => '減';

  @override
  String get calcOpTimes => '乘';

  @override
  String get calcOpDividedBy => '除以';

  @override
  String get templateErrNameEmpty => '請輸入範本名稱';

  @override
  String templateErrNameTooLong(int max) {
    return '名稱請控制在 $max 個字元以內';
  }

  @override
  String templateErrNameDuplicate(String name) {
    return '已存在名為「$name」的範本';
  }

  @override
  String get templateErrAmountTooLarge => '金額過大';

  @override
  String get templateErrNoTransfer => '轉帳無法存為範本';

  @override
  String get templateIssuePickAccount => '請選擇帳戶';

  @override
  String get templateIssueAccountDeleted => '此範本關聯的帳戶已被刪除，請重新選擇。';

  @override
  String get templateIssuePickCategory => '請選擇分類';

  @override
  String get templateIssueCategoryDeleted => '此範本關聯的分類已被刪除，請重新選擇。';

  @override
  String get templateIssuePickIncomeCategory => '請選擇收入分類';

  @override
  String get templateIssuePickExpenseCategory => '請選擇支出分類';

  @override
  String get subsErrAccountMissing => '此訂閱關聯的帳戶已不存在，請編輯並重新選擇帳戶。';

  @override
  String get subsErrCategoryInvalid => '此訂閱的分類已缺失或不是支出分類，請編輯並重新選擇。';

  @override
  String get subsErrSaveFailed => '無法儲存該訂閱扣款，請重試。';

  @override
  String get templatesErrNotFound => '該範本已不存在。';

  @override
  String templatesErrNeedsAttention(String name, String issue) {
    return '「$name」需要處理：$issue';
  }

  @override
  String get templatesErrSaveFailed => '無法儲存此筆交易，未記錄任何內容。';

  @override
  String get restoreErrInconsistent => '此備份資料不一致，無法還原。未做任何變更。';

  @override
  String get restoreErrSaveFailed => '無法將備份儲存至此裝置，未做任何變更。';

  @override
  String get csvWarnInvoiceList => '此檔案看起來像發票或訂單清單，而非交易記錄。匯入前請先核對下方內容。';

  @override
  String get csvWarnMissingColumns => '此檔案缺少類型、帳戶或分類欄，請確認這些是你的交易記錄。';

  @override
  String get pdfReportTitle => 'Coinpath 財務報表';

  @override
  String get pdfAllTimeStatement => '全部期間財務報表';

  @override
  String pdfGeneratedOn(String date) {
    return '產生日期：$date';
  }

  @override
  String get pdfNetSavings => '淨結餘';

  @override
  String get pdfAccountBalances => '帳戶餘額';

  @override
  String get pdfColAccountName => '帳戶名稱';

  @override
  String get pdfColCurrentBalance => '目前餘額';

  @override
  String pdfTransactionLedger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '交易明細（共 $count 筆）',
    );
    return '$_temp0';
  }

  @override
  String get pdfColDescription => '摘要';

  @override
  String consentAgreementText(String terms, String privacy) {
    return '我已閱讀並同意《$terms》與《$privacy》。';
  }

  @override
  String get captureSettingsTitle => '擷取設定';

  @override
  String get captureDismiss => '略過';

  @override
  String captureSaveA11y(String title) {
    return '儲存 $title';
  }

  @override
  String captureEditA11y(String title) {
    return '編輯 $title';
  }

  @override
  String get captureReviewAction => '核對';

  @override
  String captureReviewA11y(String title) {
    return '核對 $title';
  }

  @override
  String get captureEnterAmount => '輸入金額';

  @override
  String get captureChooseCategory => '選擇類別';

  @override
  String get captureChooseAccount => '選擇帳戶';

  @override
  String captureSaveReady(int count) {
    return '儲存 $count 筆就緒款項';
  }

  @override
  String captureSavedOne(String title) {
    return '已儲存 $title';
  }

  @override
  String captureSavedMany(int count) {
    return '已儲存 $count 筆付款';
  }

  @override
  String captureDismissed(String title) {
    return '已略過 $title';
  }

  @override
  String captureDismissedNewApp(String app) {
    return '已略過。$app 保持關閉，可在擷取設定中開啟。';
  }

  @override
  String get captureAllCaughtUp => '全部處理完畢';

  @override
  String get captureAllCaughtUpBody => '新的付款通知會顯示在這裡。';

  @override
  String get captureLoadFailed => '無法載入擷取的付款。';

  @override
  String get captureRetry => '重試';

  @override
  String get captureTurnOn => '開啟';

  @override
  String get captureTurnOff => '關閉';

  @override
  String get captureTurnOffTitle => '關閉支出擷取？';

  @override
  String get captureTurnOffBody => '待核對的付款和應用程式選擇將被刪除。';

  @override
  String get captureExpiresSoon => '若不核對，即將移除';

  @override
  String get captureQueueFull => '待核對清單已滿，新付款將取代最早的紀錄。';

  @override
  String captureAllowFuture(String app) {
    return '擷取 $app 日後的付款';
  }

  @override
  String get csvImportedItem => '匯入項目';

  @override
  String get csvErrNotTextCsv => '這不是文字 CSV 檔案。請匯出為 CSV (UTF-8) 後重試。';

  @override
  String get csvErrUnclosedQuote => '引號未正確閉合，檔案已損毀。未匯入任何內容。';

  @override
  String csvErrTooManyRows(int rowCount, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: '此檔案有 $rowCount 列；每次匯入最多 $limit 列。請拆分後分批匯入。',
    );
    return '$_temp0';
  }

  @override
  String csvErrTooManyRowsOverLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: '此檔案超過 $limit 列；每次匯入最多 $limit 列。請拆分後分批匯入。',
    );
    return '$_temp0';
  }

  @override
  String csvErrMissingRequiredColumn(String column) {
    return '找不到 $column 欄。第一列必須包含 Date、Title、Amount 等欄名。';
  }

  @override
  String get csvErrNoAccounts => '沒有可匯入的帳戶，請先建立一個帳戶。';

  @override
  String csvErrRowExtraValues(int row) {
    return '第 $row 列：值的數量超過欄數';
  }

  @override
  String csvErrRowTextTooLongOrTags(int row) {
    return '第 $row 列：文字過長或標籤過多';
  }

  @override
  String csvErrRowInvalidAmount(int row) {
    return '第 $row 列：缺少金額或不是有效數字';
  }

  @override
  String csvErrRowAmountTooLarge(int row) {
    return '第 $row 列：金額過大';
  }

  @override
  String csvErrRowInvalidDate(int row, String value) {
    return '第 $row 列：無法辨識或無效的日期「$value」';
  }

  @override
  String csvErrRowInvalidTransfer(int row) {
    return '第 $row 列：轉帳需要一個不同的有效目標帳戶';
  }

  @override
  String get backupErrUnexpected => '此檔案包含非預期或損毀的值，未匯入任何內容。';

  @override
  String get backupErrInvalidJson => '此檔案不是有效的 JSON。';

  @override
  String get backupErrNotJsonObject => '檔案結構非預期（應為 JSON 物件）。';

  @override
  String get backupErrDifferentApp => '此備份由其他應用程式產生。';

  @override
  String get backupErrInvalidVersion => '此檔案的版本號無效。';

  @override
  String backupErrNewerSchema(int version) {
    return '此備份來自更新的應用程式版本（結構 $version）。請更新應用程式後重試。';
  }

  @override
  String get backupErrNoData => '此檔案中未找到 Coinpath 資料。';

  @override
  String backupErrIncomplete(String collections) {
    return '此備份不完整（缺少 $collections）。可能已被截斷或修改，未匯入任何內容。';
  }

  @override
  String backupErrCollectionNotList(String collection) {
    return '「$collection」必須是一個清單。';
  }

  @override
  String backupErrTooManyRecords(int limit) {
    return '此備份記錄過多（超過 $limit 筆）；未匯入任何內容。';
  }

  @override
  String backupErrDuplicateId(String collection, String id) {
    return '兩筆$collection共用了相同的 id（「$id」）；未匯入任何內容。';
  }

  @override
  String backupErrInvalidRecord(int record, String collection, String reason) {
    return '「$collection」中的第 $record 筆記錄無效（$reason）；未匯入任何內容。';
  }

  @override
  String backupErrDamagedRecord(int record, String collection) {
    return '「$collection」中的第 $record 筆記錄已損毀；未匯入任何內容。';
  }

  @override
  String backupErrInvalidHeaderField(String field) {
    return '此備份中的 $field 無效。';
  }

  @override
  String get backupErrNoAccounts => '此備份不包含任何帳戶，還原會清空所有資料。未匯入任何內容。';

  @override
  String get backupErrInvalidCounts => '此檔案中的記錄計數無效。';

  @override
  String backupErrCountMismatch(int expected, String collection, int actual) {
    return '此檔案列出 $expected 筆$collection，但實際只有 $actual 筆。可能已被截斷或修改，未匯入任何內容。';
  }

  @override
  String backupErrOrphanAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易參照了不在此備份中的帳戶，無法安全還原。',
    );
    return '$_temp0';
  }

  @override
  String get backupReasonMissingId => '缺少 id';

  @override
  String get backupReasonNestedTooDeeply => '記錄巢狀過深';

  @override
  String backupReasonOutOfRange(String field) {
    return '$field 超出範圍';
  }

  @override
  String backupReasonTooLong(String field) {
    return '$field 過長';
  }

  @override
  String backupReasonInvalidDate(String field) {
    return '$field 不是有效日期';
  }

  @override
  String backupReasonMustBeStringList(String field) {
    return '$field 必須是字串清單';
  }

  @override
  String backupReasonMissingOrOutOfRange(String field) {
    return '$field 缺失或超出範圍';
  }

  @override
  String backupReasonMustBeGreaterThanZero(String field) {
    return '$field 必須大於零';
  }

  @override
  String backupReasonUnknownType(String field, String value) {
    return '未知的 $field 類型「$value」';
  }

  @override
  String backupReasonMustBeText(String field) {
    return '$field 必須是文字';
  }

  @override
  String get backupReasonCategoryNameMissing => '缺少分類名稱';

  @override
  String get backupReasonTransferDestination => '轉帳需要一個不同的目標帳戶';

  @override
  String backupReasonUnknownBudgetPeriod(String value) {
    return '未知的預算週期「$value」';
  }

  @override
  String backupReasonMustBeList(String field) {
    return '$field 必須是清單';
  }

  @override
  String backupReasonMustBeObject(String field) {
    return '$field 必須是物件';
  }

  @override
  String get backupReasonContributionMissingId => '存入記錄缺少 id';

  @override
  String backupReasonUnknownBillingCycle(String value) {
    return '未知的帳單週期「$value」';
  }

  @override
  String get backupReasonBillingDayRange => 'billingDay 必須在 1 到 31 之間';

  @override
  String get backupReasonBillingMonthRange => 'billingMonth 必須在 1 到 12 之間';

  @override
  String backupReasonUnknownLoanType(String value) {
    return '未知的借貸類型「$value」';
  }

  @override
  String get backupReasonParticipantMissingId => '參與者缺少 id';

  @override
  String get backupReasonParticipantNameText => '參與者姓名必須是文字';

  @override
  String backupReasonUnknownAssetType(String value) {
    return '未知的資產類型「$value」';
  }

  @override
  String backupReasonInvalidTemplateType(String value) {
    return '無效的範本類型「$value」';
  }

  @override
  String backupWarnOrphanCategoryTx(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易參照了不在此備份中的分類。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOrphanCategoryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個預算包含不在此備份中的分類。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnInvalidSubRef(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個訂閱參照了不在此備份中的帳戶或分類。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnNegativeTxAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易金額為負數。',
    );
    return '$_temp0';
  }

  @override
  String backupWarnOddTxDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易日期早於 1990 年或晚於 2100 年。',
    );
    return '$_temp0';
  }

  @override
  String startupUnreadableRecordsSkipped(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已略過 $count 筆無法讀取的記錄（$collection）。',
    );
    return '$_temp0';
  }

  @override
  String get legalEmailBodyPrompt => '請在此描述您的問題或請求：';

  @override
  String widgetBudgetLeft(String amount) {
    return '剩餘 $amount';
  }

  @override
  String widgetBudgetOver(String amount) {
    return '超支 $amount';
  }

  @override
  String get widgetExpense => '支出';

  @override
  String get widgetIncome => '收入';

  @override
  String get widgetTransfer => '轉帳';

  @override
  String get widgetTemplates => '範本';

  @override
  String get widgetTotalBalance => '總餘額';

  @override
  String get widgetBudgetsTitle => '預算';

  @override
  String get widgetBudgetNear => '接近上限';

  @override
  String get widgetBudgetOverChip => '已超支';

  @override
  String get widgetNoBudgets => '尚無預算，點擊建立。';

  @override
  String get widgetOpenToLoad => '開啟 Coinpath 以載入資料';

  @override
  String get widgetNewMonth => '新月份 · 開啟 Coinpath 重新整理';

  @override
  String get widgetNewPeriod => '新週期 · 點擊重新整理';

  @override
  String widgetBudgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個預算',
    );
    return '$_temp0';
  }

  @override
  String widgetMoreBudgets(int count) {
    return '+$count 項';
  }

  @override
  String widgetIncomeMonth(String month) {
    return '收入 · $month';
  }

  @override
  String widgetSpentMonth(String month) {
    return '支出 · $month';
  }

  @override
  String widgetNetMonth(String month) {
    return '淨額 · $month';
  }

  @override
  String widgetNextBillLine(String name, String when, String amount) {
    return '下筆帳單 · $name · $when · $amount';
  }

  @override
  String get widgetRelativeToday => '今天';

  @override
  String get widgetRelativeTomorrow => '明天';

  @override
  String widgetRelativeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天後',
    );
    return '$_temp0';
  }

  @override
  String templateCopySuffix(String name) {
    return '$name 副本';
  }

  @override
  String templateCopySuffixNumbered(String name, int number) {
    return '$name 副本 $number';
  }

  @override
  String get billsSelfWord => '我';

  @override
  String get aboutOpenSourceLicenses => '開源授權';

  @override
  String get commonLoading => '載入中';

  @override
  String get licensesTitle => '開源授權';

  @override
  String get licensesLoadError => '無法載入開源授權。';

  @override
  String get licensesOtherGroup => '其他';

  @override
  String get consentAgeConfirm => '我確認我已年滿 13 歲（或達到所在國家/地區規定的最低年齡）。';

  @override
  String get privacyTitle => '隱私權政策';

  @override
  String get privacySummary =>
      'Coinpath 是一款完全在您裝置上執行的個人理財追蹤應用程式，由一位常駐馬來西亞的個人開發者（「我們」）開發與維護。我們不為其運作伺服器，不收集您的資料，也沒有帳號、廣告或分析功能。';

  @override
  String get privacyS1Heading => '關於我們';

  @override
  String privacyS1P1(String email) {
    return 'Coinpath 由一位常駐馬來西亞的個人開發者（「我們」）開發與維護。您可以透過 $email 聯絡我們。';
  }

  @override
  String get privacyS2Heading => 'Coinpath 儲存的內容';

  @override
  String get privacyS2P1 => '您輸入的一切內容都儲存在裝置上本應用程式的私有儲存資料庫中，包括：';

  @override
  String get privacyS2B1 => '帳戶、餘額、交易、分類、標籤、關聯到交易的人物與地點以及備註。';

  @override
  String get privacyS2B2 => '預算、儲蓄目標、訂閱與帳單、借貸與債務、帳單分攤、資產以及快速新增範本。';

  @override
  String get privacyS2B3 => '您的偏好設定：貨幣、主題與隱私模式。';

  @override
  String get privacyS2B4 =>
      '如您開啟了通知記帳，從通知中擷取的付款資訊：金額、貨幣、商戶、應用程式名稱與時間，以及傳送付款通知的應用程式名稱。';

  @override
  String get privacyS2B5 =>
      '您接受這些文件的紀錄：版本、日期與時間、您確認符合最低年齡要求（僅記錄「是」，絕不記錄年齡或出生日期），以及已完成引導。';

  @override
  String get privacyS3Heading => '讀取通知（選用，Android）';

  @override
  String get privacyS3P1 =>
      '消費擷取功能預設關閉，僅在您手動開啟、同意畫面上的說明並在手機設定中授予通知存取權限後才會執行。隨後，Coinpath 會在您的裝置上讀取新通知（包括應用程式關閉時）以識別付款，並會忽略即時通訊、簡訊與電子郵件應用程式。';

  @override
  String get privacyS3P2 =>
      '對於您開啟的應用程式，它會保留上述欄位供您審核；對於新偵測到的支付應用程式，它僅保留首筆付款供您審核並決定是否開啟該應用程式。通知原文絕不會被儲存，也不會有任何內容離開您的裝置。擷取的項目不包含在裝置備份中，會在您審核後或 30 天後清除，並在您關閉該功能時全部刪除（功能開啟期間，不含可讀詳情的編碼去重紀錄可能會保留約一天）。您也可以在手機設定中撤銷通知存取權限。';

  @override
  String get privacyS4Heading => '我們不收集的內容';

  @override
  String get privacyS4P1 =>
      '我們不會收到上述任何資訊。Coinpath 沒有帳號系統、沒有伺服器、沒有廣告、沒有分析，也沒有當機報告。截至 1.0.0 版本，本應用程式完全不請求網路權限，因此無法自行將您的資料傳送到任何地方。';

  @override
  String get privacyS4P2 => 'Coinpath 不會存取您的位置、通訊錄、相機、麥克風、相片或廣告識別碼。';

  @override
  String get privacyS5Heading => '權限說明';

  @override
  String get privacyS5P1 =>
      'Coinpath 唯一可能請求的特殊權限是用於上述選用消費擷取的通知存取權限。當您選擇備份、還原、匯出或分享報表時，系統會開啟手機內建的檔案選取器、儲存畫面、分享面板或列印對話方塊。Coinpath 僅在您主動操作時讀取您選取的檔案或寫入您指定的位置。';

  @override
  String get privacyS6Heading => '備份、匯出與分享';

  @override
  String get privacyS6P1 =>
      '備份（JSON）、試算表（CSV）與 PDF 報表檔案以可讀形式包含您的財務資訊，且未經 Coinpath 加密。當您將其儲存或分享至其他應用程式或服務時，檔案將離開 Coinpath 的控制範圍，並適用該應用程式或服務的隱私權政策。請妥善保管這些檔案。';

  @override
  String get privacyS6P2 =>
      '根據您的裝置設定，手機作業系統也可能會備份應用程式資料（例如透過 Google 或 Apple 裝置備份）。該備份由您與裝置提供商管理，不由我們控制。';

  @override
  String get privacyS7Heading => '保留與刪除您的資料';

  @override
  String get privacyS7P1 =>
      '在您主動移除前，您的資料始終留在您的裝置上。因為我們從不接收您的資料，所以我們在自身一側沒有任何副本可供存取、歸還或刪除。';

  @override
  String get privacyS7B1 => '「設定 > 重設所有資料」會清空您的紀錄。出於安全考量，它會在裝置上保留一份副本，以便您復原重設。';

  @override
  String get privacyS7B2 => '如需移除包括該副本在內的全部內容，請解除安裝 Coinpath 或在裝置設定中清除其儲存空間。';

  @override
  String get privacyS7B3 => '您可以隨時在應用程式內編輯或刪除單筆紀錄。';

  @override
  String get privacyS8Heading => '您的選擇';

  @override
  String privacyS8P1(String email) {
    return '您可以在應用程式內檢視與更正紀錄、匯出資料（備份我的資料、匯出為試算表、財務報表），並按上述方式刪除資料。如對您的資料有疑問或請求，請寄送電子郵件至 $email。';
  }

  @override
  String get privacyS9Heading => '安全性';

  @override
  String get privacyS9P1 =>
      '您的資料儲存在應用程式的私有儲存空間中，受您裝置作業系統的保護。Coinpath 不額外加入自身的加密或應用程式鎖，請為您的裝置啟用螢幕鎖定並妥善保護您建立的備份檔案。';

  @override
  String get privacyS10Heading => '兒童隱私';

  @override
  String get privacyS10P1 =>
      'Coinpath 面向年滿 13 歲（或達到所在國家/地區規定的最低年齡）的使用者，我們不會刻意收集任何人的資訊。本應用程式會在初始設定時請您確認此事。該確認屬使用者自行聲明且不作核驗，應用程式僅記錄「是」，絕不儲存您的年齡或出生日期。';

  @override
  String get privacyS11Heading => '本政策的變更';

  @override
  String get privacyS11P1 =>
      '如果 Coinpath 發生影響您隱私權的變更（例如新增雲端同步或分析功能），我們會先更新本政策，並在您下次開啟應用程式時重新徵求您的同意。上方的版本號與「最後更新」日期標明了適用的文字。';

  @override
  String get privacyS12Heading => '聯絡方式';

  @override
  String privacyS12P1(String email) {
    return '如有疑問、隱私權請求或關切，請聯絡：$email。';
  }

  @override
  String get termsTitle => '服務條款';

  @override
  String get termsSummary =>
      '本條款是您與 Coinpath 開發者（「我們」）之間關於使用本應用程式的協議。簡而言之：Coinpath 是一款紀錄工具，您的資料歸您所有並儲存在您的裝置上，由您負責備份。';

  @override
  String get termsS1Heading => '協議';

  @override
  String get termsS1P1 =>
      '在應用程式內勾選同意框並使用 Coinpath，即表示您同意本服務條款與隱私權政策。如您不同意，請勿使用本應用程式。';

  @override
  String get termsS2Heading => 'Coinpath 是什麼';

  @override
  String get termsS2P1 =>
      'Coinpath 是一款用於記錄帳戶、收入、支出、預算、目標、訂閱、借貸、資產與分攤帳單的個人理財追蹤工具。它不是銀行，不會連接到您的銀行，也不會轉移或保管資金。';

  @override
  String get termsS3Heading => '非財務建議';

  @override
  String get termsS3P1 =>
      '總額、餘額、預算、分析、淨資產與報表均根據您輸入的內容計算，僅供參考，不構成財務、稅務、投資或法律建議。依賴重要數據前，請先與您的官方對帳單核對。';

  @override
  String get termsS4Heading => '您的資料';

  @override
  String get termsS4P1 =>
      '您擁有自己輸入的所有資訊。我們不會接收、存取這些資訊，也不對其主張任何權利。您須對自己記錄內容的準確性負責。';

  @override
  String get termsS5Heading => '備份與資料遺失';

  @override
  String get termsS5P1 =>
      '您的資料僅儲存在您的裝置上。如果您解除安裝應用程式、重設資料、遺失或更換裝置，或者裝置儲存故障，資料可能會遺失。請定期使用「備份我的資料」並將檔案妥善保存。';

  @override
  String get termsS5P2 =>
      '還原備份會取代應用程式目前的資料。Coinpath 會在裝置上保留一份副本以便復原最近的還原或重設，但這僅作便利之用，並非有保障的備份。';

  @override
  String get termsS6Heading => '合理使用';

  @override
  String get termsS6P1 =>
      '請合法並按預期用途使用 Coinpath。除法律允許外，請勿竄改、干擾、複製、修改或逆向工程本應用程式，也不要將匯出的報表虛假表述為官方財務報表。';

  @override
  String get termsS7Heading => '授權與所有權';

  @override
  String get termsS7P1 =>
      '我們授予您在您自己的裝置上安裝與使用 Coinpath 的個人、非排他、不可轉讓、可撤銷的授權。本應用程式及其名稱與圖示歸我們所有。應用程式中使用的開源元件仍受其各自授權約束，可在「設定 > 關於與法律 > 開源授權」中檢視。';

  @override
  String get termsS8Heading => '免費應用程式';

  @override
  String get termsS8P1 => 'Coinpath 目前免費，不含內購、訂閱或廣告。如果未來發生變化，我們會先更新本條款。';

  @override
  String get termsS9Heading => '可用性與變更';

  @override
  String get termsS9P1 =>
      '我們可能會更新、修改或停止提供本應用程式。我們會盡量避免危及您已儲存資料的變更，但仍建議您自行保留備份。';

  @override
  String get termsS10Heading => '免責聲明';

  @override
  String get termsS10P1 =>
      '在法律允許的最大範圍內，Coinpath 按「現狀」與「可用」基礎提供，不附帶任何形式的保證。我們不承諾其無錯誤、不中斷，或計算結果在所有情況下都完全準確。';

  @override
  String get termsS11Heading => '責任限制';

  @override
  String get termsS11P1 =>
      '在法律允許的最大範圍內，我們不對任何間接或後果性損失、資料遺失、利潤損失或您基於本應用程式作出的決定承擔責任。本條款中的任何內容均不限制依法不得限制的權利或責任，包括您所在地區的消費者權利。';

  @override
  String get termsS12Heading => '年齡要求';

  @override
  String get termsS12P1 =>
      '您必須年滿 13 歲（或達到所在國家/地區規定的最低年齡）方可使用 Coinpath。在您首次接受本條款時，應用程式會請您確認此事。該確認屬使用者自行聲明且不作核驗，應用程式僅儲存「是」，不會記錄您的年齡或出生日期。如果您在所在地區尚未成年，請在父母或監護人許可下使用。';

  @override
  String get termsS13Heading => '終止本條款';

  @override
  String get termsS13P1 =>
      '您可以隨時透過解除安裝本應用程式停止使用。如果您嚴重違反本條款，我們可能會終止您的授權。按其性質應當繼續有效的條款（如免責聲明與責任限制）在終止後繼續有效。';

  @override
  String get termsS14Heading => '準據法';

  @override
  String get termsS14P2 =>
      '本條款及隱私權政策的譯文僅為方便閱讀而提供。若譯文與英文版本不一致，以英文版本為準，但您居住地法律另有規定者除外。';

  @override
  String get termsS14P1 =>
      '本條款受馬來西亞法律管轄，但您所在國家/地區的強制性消費者保護法律優先適用並賦予您額外權利的情況除外。';

  @override
  String get termsS15Heading => '本條款的變更';

  @override
  String get termsS15P1 =>
      '如果我們對本條款作出重大變更，我們將更新版本號與「最後更新」日期，並在您下次開啟應用程式時請您重新同意。';

  @override
  String get termsS16Heading => '聯絡方式';

  @override
  String termsS16P1(String email) {
    return '有關本條款的疑問：$email。';
  }

  @override
  String get budgetStatusOverLimit => '超出預算';

  @override
  String get budgetStatusNearLimit => '接近預算';

  @override
  String get txFormHasAttachmentSubtitle => '僅作提醒標記，不會附加檔案';

  @override
  String txFormTitleOptionalHint(String fallback) {
    return '選填（預設使用「$fallback」）';
  }

  @override
  String txDefaultTransferTo(String account) {
    return '轉帳至 $account';
  }

  @override
  String get txFormTransferNeedTwoAccounts => '請先新增第二個帳戶以記錄帳戶間轉帳。';

  @override
  String get txTileHasReceipt => '已留收據';

  @override
  String txTilePersonA11y(String person) {
    return '相關人 $person';
  }

  @override
  String txTilePlaceA11y(String place) {
    return '地點 $place';
  }

  @override
  String get dateYesterday => '昨天';

  @override
  String txFormAllCategories(int count) {
    return '全部類別（$count）';
  }
}
