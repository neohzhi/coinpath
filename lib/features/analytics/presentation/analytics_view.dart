import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/features/analytics/data/pdf_report_service.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

enum AnalyticsPeriod { thisMonth, last3Months, thisYear, allTime }

class AnalyticsView extends ConsumerStatefulWidget {
  const AnalyticsView({super.key});

  @override
  ConsumerState<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends ConsumerState<AnalyticsView> {
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.thisMonth;
  bool _exporting = false;

  List<TransactionItem> _filterTransactions(
    List<TransactionItem> all,
    DateTime now,
  ) {
    switch (_selectedPeriod) {
      case AnalyticsPeriod.thisMonth:
        return all
            .where(
              (tx) => tx.date.year == now.year && tx.date.month == now.month,
            )
            .toList();
      case AnalyticsPeriod.last3Months:
        final threeMonthsAgo = DateTime(now.year, now.month - 2, 1);
        final nextMonth = DateTime(now.year, now.month + 1, 1);
        return all
            .where(
              (tx) =>
                  !tx.date.isBefore(threeMonthsAgo) &&
                  tx.date.isBefore(nextMonth),
            )
            .toList();
      case AnalyticsPeriod.thisYear:
        return all.where((tx) => tx.date.year == now.year).toList();
      case AnalyticsPeriod.allTime:
        return all;
    }
  }

  Future<void> _exportPdfReport(
    WidgetRef ref,
    List<TransactionItem> filtered,
  ) async {
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final money = ref.read(moneyProvider);
    if (_exporting) return;
    final now = ref.read(todayProvider);
    DateTime? start;
    DateTime? end;
    switch (_selectedPeriod) {
      case AnalyticsPeriod.thisMonth:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0);
      case AnalyticsPeriod.last3Months:
        start = DateTime(now.year, now.month - 2, 1);
        end = DateTime(now.year, now.month + 1, 0);
      case AnalyticsPeriod.thisYear:
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year, 12, 31);
      case AnalyticsPeriod.allTime:
        start = null;
        end = null;
    }

    final l10n = context.l10n;
    final activeLocale = context.activeLocale;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    final Uint8List pdfBytes;
    try {
      pdfBytes = await PdfReportService.generateFinancialReport(
        transactions: filtered,
        accounts: accounts,
        categories: categories,
        currencySymbol: money.symbol,
        currencyCode: money.code,
        startDate: start,
        endDate: end,
        locale: activeLocale,
      );
    } catch (e, st) {
      debugPrint('PDF export failed: $e\n$st');
      showNotice(messenger, l10n.analyticsPdfFailed, kind: NoticeKind.error);
      return;
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
    if (!mounted) return;

    await FileShareService.exportFile(
      context,
      fileName: 'Coinpath_Report_${now.toIso8601String().substring(0, 10)}.pdf',
      bytes: pdfBytes,
      mimeType: 'application/pdf',
      title: l10n.analyticsExportPdfTitle,
    );
  }

  Widget _buildTrendChart(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    bool isDark,
  ) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final money = ref.watch(moneyProvider);
    final months = ref.watch(monthlyTotalsProvider);
    var maxValue = 0.0;
    for (final t in months) {
      if (t.income > maxValue) maxValue = t.income;
      if (t.expense > maxValue) maxValue = t.expense;
    }
    if (maxValue <= 0) return const SizedBox.shrink();

    final labels = months
        .map((m) => DateText.monthShort(m.month, locale: tag))
        .toList();
    final summary = [
      for (var i = 0; i < months.length; i++)
        money.hidden
            ? l10n.analyticsTrendMonthHidden(labels[i])
            : l10n.analyticsTrendMonth(
                labels[i],
                money.format(months[i].income),
                money.format(months[i].expense),
              ),
    ].join('; ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: AppCard(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Text(
                  l10n.analyticsTrendTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.incomeFor(isDark),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.analyticsLegendIn,
                      style: const TextStyle(fontSize: 11),
                    ),
                    const SizedBox(width: 10),
                    ExcludeSemantics(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.expenseFor(isDark),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.analyticsLegendOut,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              label: l10n.analyticsTrendA11y(summary),
              child: SizedBox(
                height: 170,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxValue * 1.15,
                    barTouchData: const BarTouchData(enabled: false),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize:
                              MediaQuery.textScalerOf(context).scale(14) + 16,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  i >= 0 && i < labels.length ? labels[i] : '',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < months.length; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: months[i].income,
                              color: AppColors.incomeFor(isDark),
                              width: 9,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            BarChartRodData(
                              toY: months[i].expense,
                              color: AppColors.expenseFor(isDark),
                              width: 9,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categoriesById = ref.watch(categoriesByIdProvider);
    final transactions = ref.watch(transactionsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filtered = _filterTransactions(
      transactions,
      ref.watch(todayProvider),
    );

    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> categoryExpenses = {};

    for (var tx in filtered) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        totalExpense += tx.amount;
        categoryExpenses[tx.categoryId] =
            (categoryExpenses[tx.categoryId] ?? 0) + tx.amount;
      }
    }
    totalIncome = Money.round2(totalIncome);
    totalExpense = Money.round2(totalExpense);
    final netCashFlow = Money.round2(totalIncome - totalExpense);

    final sortedCategories = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final positiveCategories = sortedCategories
        .where((e) => e.value > 0)
        .toList();
    final positiveExpenseTotal = positiveCategories.fold<double>(
      0.0,
      (s, e) => s + e.value,
    );
    final hasSpending =
        positiveExpenseTotal > 0 && positiveCategories.isNotEmpty;
    final borderColor = AppColors.cardBorder(isDark);
    final borderSide = BorderSide(color: borderColor);
    final scrollPad = context.scrollPadding().resolve(
      Directionality.of(context),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analyticsTitle),
        actions: [
          IconButton(
            tooltip: l10n.analyticsExportPdfTooltip,
            icon: _exporting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: l10n.analyticsCreatingPdf,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exporting
                ? null
                : () => _exportPdfReport(ref, filtered),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              scrollPad.left,
              scrollPad.top,
              scrollPad.right,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildPeriodChip(
                          l10n.analyticsPeriodThisMonth,
                          AnalyticsPeriod.thisMonth,
                        ),
                        const SizedBox(width: 8),
                        _buildPeriodChip(
                          l10n.analyticsPeriodLast3Months,
                          AnalyticsPeriod.last3Months,
                        ),
                        const SizedBox(width: 8),
                        _buildPeriodChip(
                          l10n.analyticsPeriodThisYear,
                          AnalyticsPeriod.thisYear,
                        ),
                        const SizedBox(width: 8),
                        _buildPeriodChip(
                          l10n.analyticsPeriodAllTime,
                          AnalyticsPeriod.allTime,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildFlowItem(
                              l10n.analyticsTotalIncome,
                              totalIncome,
                              context.incomeColor,
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: theme.dividerColor.withAlpha(50),
                            ),
                            _buildFlowItem(
                              l10n.analyticsTotalExpense,
                              totalExpense,
                              context.expenseColor,
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: theme.dividerColor.withAlpha(50),
                            ),
                            _buildFlowItem(
                              l10n.analyticsNetCashFlow,
                              netCashFlow,
                              netCashFlow >= 0
                                  ? Theme.of(context).colorScheme.primary
                                  : context.expenseColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildTrendChart(context, ref, theme, isDark),

                  Semantics(
                    header: true,
                    child: Text(
                      l10n.analyticsSpendingByCategory,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!hasSpending)
                    AppCard(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        height: 140,
                        child: Center(
                          child: Text(
                            l10n.analyticsNoExpenses,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadii.md),
                        ),
                        border: Border(
                          top: borderSide,
                          left: borderSide,
                          right: borderSide,
                        ),
                      ),
                      child: _SpendingPieChart(
                        sortedCategories: positiveCategories,
                        categoriesById: categoriesById,
                        totalExpense: positiveExpenseTotal,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (hasSpending)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                scrollPad.left,
                0,
                scrollPad.right,
                0,
              ),
              sliver: SliverList.builder(
                itemCount: positiveCategories.length,
                itemBuilder: (context, index) {
                  final entry = positiveCategories[index];
                  final cat = categoriesById[entry.key];
                  final catColor = cat != null
                      ? Color(cat.colorValue)
                      : theme.colorScheme.primary;
                  final pct = (entry.value / positiveExpenseTotal) * 100;
                  final isLast = index == positiveCategories.length - 1;

                  return Container(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, isLast ? 20 : 0),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: isLast
                          ? const BorderRadius.vertical(
                              bottom: Radius.circular(AppRadii.md),
                            )
                          : BorderRadius.zero,
                      border: Border(
                        left: borderSide,
                        right: borderSide,
                        bottom: isLast ? borderSide : BorderSide.none,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (index > 0) const Divider(height: 16),
                        Row(
                          children: [
                            ExcludeSemantics(
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: catColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                cat == null
                                    ? l10n.txTileCategoryFallback
                                    : localizedCategoryName(cat, l10n),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 120),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: CurrencyText(
                                      amount: entry.value,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${pct.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textTheme.bodySmall?.color,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              scrollPad.left,
              24,
              scrollPad.right,
              scrollPad.bottom + 32,
            ),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppRadii.mdBorder,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.picture_as_pdf,
                              color: Colors.white,
                              size: 36,
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.analyticsPdfBannerTitle,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.analyticsPdfBannerSubtitle,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        onPressed: _exporting
                            ? null
                            : () => _exportPdfReport(ref, filtered),
                        child: Text(
                          _exporting ? l10n.actionWorking : l10n.actionExport,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String label, AnalyticsPeriod period) {
    final isSelected = _selectedPeriod == period;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedPeriod = period);
      },
    );
  }

  Widget _buildFlowItem(String title, double amount, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CurrencyText(
              amount: amount,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingPieChart extends StatefulWidget {
  const _SpendingPieChart({
    required this.sortedCategories,
    required this.categoriesById,
    required this.totalExpense,
  });

  final List<MapEntry<String, double>> sortedCategories;
  final Map<String, Category> categoriesById;
  final double totalExpense;

  @override
  State<_SpendingPieChart> createState() => _SpendingPieChartState();
}

class _SpendingPieChartState extends State<_SpendingPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ExcludeSemantics(
        // decorative: the category list below reads the same figures
        child: PieChart(
          PieChartData(
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                final next =
                    (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null)
                    ? -1
                    : pieTouchResponse.touchedSection!.touchedSectionIndex;
                if (next != _touchedIndex) {
                  setState(() => _touchedIndex = next);
                }
              },
            ),
            sectionsSpace: 3,
            centerSpaceRadius: 50,
            sections: List.generate(widget.sortedCategories.length, (i) {
              final entry = widget.sortedCategories[i];
              final cat = widget.categoriesById[entry.key];
              final isTouched = i == _touchedIndex;
              final radius = isTouched ? 45.0 : 38.0;
              final color = cat != null
                  ? Color(cat.colorValue)
                  : Theme.of(context).colorScheme.primary;
              final pct = (entry.value / widget.totalExpense) * 100;

              return PieChartSectionData(
                color: color,
                value: entry.value,
                title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
                radius: radius,
                titleStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onColor(color),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
