import 'package:material_ui/material_ui.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:printing/printing.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/features/analytics/data/pdf_report_service.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';

enum AnalyticsPeriod { thisMonth, last3Months, thisYear, allTime }

class AnalyticsView extends ConsumerStatefulWidget {
  const AnalyticsView({super.key});

  @override
  ConsumerState<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends ConsumerState<AnalyticsView> {
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.thisMonth;
  int _touchedPieIndex = -1;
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
        return all
            .where((tx) => !tx.date.isBefore(threeMonthsAgo))
            .toList(); // inclusive of the 1st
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
    final now = DateTime.now();
    DateTime? start;
    switch (_selectedPeriod) {
      case AnalyticsPeriod.thisMonth:
        start = DateTime(now.year, now.month, 1);
      case AnalyticsPeriod.last3Months:
        // Previously only two periods set a range, so "Last 3 Months" was
        // labelled "All-Time Financial Statement".
        start = DateTime(now.year, now.month - 2, 1);
      case AnalyticsPeriod.thisYear:
        start = DateTime(now.year, 1, 1);
      case AnalyticsPeriod.allTime:
        start = null;
    }

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final pdfBytes = await PdfReportService.generateFinancialReport(
        transactions: filtered,
        accounts: accounts,
        categories: categories,
        currencySymbol: money.symbol,
        currencyCode: money.code,
        startDate: start,
        endDate: start == null ? null : now,
      );
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'Coinpath_Financial_Report.pdf',
      );
    } catch (e) {
      showNotice(
        messenger,
        'Could not create the PDF: $e',
        kind: NoticeKind.error,
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Widget _buildTrendChart(WidgetRef ref, ThemeData theme, bool isDark) {
    final transactions = ref.watch(transactionsProvider);
    final money = ref.watch(moneyProvider);
    final months = transactions.monthlyTotals(now: ref.watch(todayProvider));
    var maxValue = 0.0;
    for (final t in months) {
      if (t.income > maxValue) maxValue = t.income;
      if (t.expense > maxValue) maxValue = t.expense;
    }
    if (maxValue <= 0) return const SizedBox.shrink();

    final labels = months.map((m) => DateText.monthShort(m.month)).toList();
    final summary = [
      for (var i = 0; i < months.length; i++)
        '${labels[i]}: income ${money.format(months[i].income)}, expense ${money.format(months[i].expense)}',
    ].join('; ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Income vs Expense',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.circle,
                  size: 10,
                  color: AppColors.incomeFor(isDark),
                ),
                const SizedBox(width: 4),
                const Text('In', style: TextStyle(fontSize: 11)),
                const SizedBox(width: 10),
                Icon(
                  Icons.circle,
                  size: 10,
                  color: AppColors.expenseFor(isDark),
                ),
                const SizedBox(width: 4),
                const Text('Out', style: TextStyle(fontSize: 11)),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              label: 'Income versus expense, last 6 months. $summary',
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
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                i >= 0 && i < labels.length ? labels[i] : '',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textTheme.bodySmall?.color,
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
    final categories = ref.watch(categoriesProvider);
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

    final sortedCategories = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        actions: [
          IconButton(
            tooltip: 'Export PDF Statement',
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: 'Creating PDF',
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exporting
                ? null
                : () => _exportPdfReport(ref, filtered),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: context.scrollPadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPeriodChip('This Month', AnalyticsPeriod.thisMonth),
                  const SizedBox(width: 8),
                  _buildPeriodChip(
                    'Last 3 Months',
                    AnalyticsPeriod.last3Months,
                  ),
                  const SizedBox(width: 8),
                  _buildPeriodChip('This Year', AnalyticsPeriod.thisYear),
                  const SizedBox(width: 8),
                  _buildPeriodChip('All Time', AnalyticsPeriod.allTime),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cashflow Overview Card
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFlowItem(
                        'Total Income',
                        totalIncome,
                        context.incomeColor,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: theme.dividerColor.withAlpha(50),
                      ),
                      _buildFlowItem(
                        'Total Expense',
                        totalExpense,
                        context.expenseColor,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: theme.dividerColor.withAlpha(50),
                      ),
                      _buildFlowItem(
                        'Net Cash Flow',
                        totalIncome - totalExpense,
                        (totalIncome - totalExpense) >= 0
                            ? Theme.of(context).colorScheme.primary
                            : context.expenseColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 6-month trend
            _buildTrendChart(ref, theme, isDark),

            // Category Breakdown Chart (Donut Chart)
            Text(
              'Spending by Category',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (totalExpense <= 0 || sortedCategories.isEmpty)
              const AppCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 180,
                  child: Center(
                    child: Text('No expenses recorded for this period.'),
                  ),
                ),
              )
            else
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: ExcludeSemantics(
                        // decorative: the category list below reads the same figures
                        child: PieChart(
                          PieChartData(
                            pieTouchData: PieTouchData(
                              touchCallback:
                                  (FlTouchEvent event, pieTouchResponse) {
                                    setState(() {
                                      if (!event.isInterestedForInteractions ||
                                          pieTouchResponse == null ||
                                          pieTouchResponse.touchedSection ==
                                              null) {
                                        _touchedPieIndex = -1;
                                        return;
                                      }
                                      _touchedPieIndex = pieTouchResponse
                                          .touchedSection!
                                          .touchedSectionIndex;
                                    });
                                  },
                            ),
                            sectionsSpace: 3,
                            centerSpaceRadius: 50,
                            sections: List.generate(sortedCategories.length, (
                              i,
                            ) {
                              final entry = sortedCategories[i];
                              final cat = categories.byId(entry.key);
                              final isTouched = i == _touchedPieIndex;
                              final radius = isTouched ? 45.0 : 38.0;
                              final color = cat != null
                                  ? Color(cat.colorValue)
                                  : AppColors.primary;
                              final pct = (entry.value / totalExpense) * 100;

                              return PieChartSectionData(
                                color: color,
                                value: entry.value,
                                title: isTouched
                                    ? '${pct.toStringAsFixed(1)}%'
                                    : '',
                                radius: radius,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Legend / Breakdown List
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sortedCategories.length,
                      separatorBuilder: (_, _) => const Divider(height: 16),
                      itemBuilder: (context, index) {
                        final entry = sortedCategories[index];
                        final cat = categories.byId(entry.key);
                        final catColor = cat != null
                            ? Color(cat.colorValue)
                            : AppColors.primary;
                        final pct = totalExpense > 0
                            ? (entry.value / totalExpense) * 100
                            : 0.0;

                        return Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: catColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                cat?.name ?? 'Category',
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
                                    alignment: Alignment.centerRight,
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
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // PDF Report Action Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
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
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.picture_as_pdf,
                            color: Colors.white,
                            size: 36,
                          ),
                          SizedBox(width: 16),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Export Financial Statement',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Generate printable PDF with account balances & transactions ledger.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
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
                      child: Text(_exporting ? 'Working…' : 'Export'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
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
            maxLines: 1,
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
