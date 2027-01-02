import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/date_text.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/transactions/domain/transaction_filter.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/transactions/presentation/transaction_filter_sheet.dart';
import 'package:coinpath/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

sealed class _ActivityListEntry {
  const _ActivityListEntry();
}

final class _DateHeaderEntry extends _ActivityListEntry {
  const _DateHeaderEntry(this.day);
  final DateTime day;
}

final class _TxRowEntry extends _ActivityListEntry {
  const _TxRowEntry(
    this.tx, {
    required this.isFirst,
    required this.isLast,
    required this.groupedByDate,
  });

  final TransactionItem tx;
  final bool isFirst;
  final bool isLast;
  final bool groupedByDate;
}

class TransactionsView extends ConsumerStatefulWidget {
  const TransactionsView({
    super.key,
    this.initialTag,
    this.initialPerson,
    this.initialPlace,
    this.initialAccountId,
  });

  /// Optional pre-applied filters (used when opening a label/person/place).
  final String? initialTag;
  final String? initialPerson;
  final String? initialPlace;
  final String? initialAccountId;

  @override
  ConsumerState<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends ConsumerState<TransactionsView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _debouncedQuery = '';
  late TransactionFilter _filter;
  List<TransactionItem>? _cachedTxRef;
  DateTime? _cachedToday;
  List<dynamic>? _cachedAccountsRef;
  List<dynamic>? _cachedCategoriesRef;
  TransactionFilter? _cachedFilter;
  String? _cachedLanguageTag;
  List<TransactionItem> _cachedFiltered = const [];
  List<_ActivityListEntry> _cachedEntries = const [];
  double _cachedIncome = 0;
  double _cachedExpense = 0;
  Map<String, String> _cachedCategoryNames = const {};
  Map<String, String> _cachedAccountNames = const {};

  @override
  void initState() {
    super.initState();
    _filter = TransactionFilter(
      tags: {if (widget.initialTag != null) widget.initialTag!},
      people: {if (widget.initialPerson != null) widget.initialPerson!},
      places: {if (widget.initialPlace != null) widget.initialPlace!},
      accountIds: {
        if (widget.initialAccountId != null) widget.initialAccountId!,
      },
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _debouncedQuery = value);
    });
  }

  void _flushSearch() {
    _searchDebounce?.cancel();
    final next = _searchController.text;
    if (next != _debouncedQuery) {
      if (mounted) {
        setState(() => _debouncedQuery = next);
      } else {
        _debouncedQuery = next;
      }
    }
  }

  /// The search box lives in its own controller; it is merged into the filter
  /// whenever the list is computed.
  TransactionFilter get _effective => _filter.copyWith(query: _debouncedQuery);

  Future<void> _openFilters() async {
    _flushSearch();
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showTransactionFilterSheet(
      context,
      initial: _effective,
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  void _addTransaction() {
    context.pushPage<void>(const AddEditTransactionView());
  }

  void _exportFilteredCsv(WidgetRef ref, List<TransactionItem> filtered) {
    final l10n = context.l10n;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    if (filtered.isEmpty) {
      showNotice(
        ScaffoldMessenger.of(context),
        l10n.txExportEmpty,
        kind: NoticeKind.info,
      );
      return;
    }
    final csvData = TransactionCsv.exportTransactionsToCsv(
      transactions: filtered,
      accounts: accounts,
      categories: categories,
    );
    FileShareService.exportTextFile(
      context,
      title: l10n.txExportTitle,
      fileName: 'Coinpath_Transactions.csv',
      content: csvData,
      mimeType: 'text/csv',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider);
    final money = ref.watch(moneyProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);

    final f = _effective;
    if (!identical(_cachedTxRef, transactions) ||
        _cachedToday != today ||
        !identical(_cachedAccountsRef, accounts) ||
        !identical(_cachedCategoriesRef, categories) ||
        _cachedFilter != f ||
        _cachedLanguageTag != tag) {
      _cachedTxRef = transactions;
      _cachedToday = today;
      _cachedAccountsRef = accounts;
      _cachedCategoriesRef = categories;
      _cachedFilter = f;
      _cachedLanguageTag = tag;
      _cachedCategoryNames = {
        for (final c in categories) c.id: localizedCategoryName(c, l10n),
      };
      _cachedAccountNames = {
        for (final a in accounts) a.id: localizedAccountName(a, l10n),
      };
      _cachedFiltered = f.apply(
        transactions,
        now: today,
        categoryNames: _cachedCategoryNames,
        accountNames: _cachedAccountNames,
        emptyTitleFallback: l10n.csvImportedItem,
      );
      double inc = 0;
      double exp = 0;
      for (final tx in _cachedFiltered) {
        if (tx.type == TransactionType.income) inc += tx.amount;
        if (tx.type == TransactionType.expense) exp += tx.amount;
      }
      _cachedIncome = inc;
      _cachedExpense = exp;
      _cachedEntries = _buildEntries(_cachedFiltered, f.sort);
    }
    final categoryNames = _cachedCategoryNames;
    final accountNames = _cachedAccountNames;
    final filtered = _cachedFiltered;
    final entries = _cachedEntries;
    final filteredIncome = _cachedIncome;
    final filteredExpense = _cachedExpense;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = AppColors.cardBorder(isDark);
    final borderSide = BorderSide(color: borderColor);
    final chips = f.describe(
      categoryNames: categoryNames,
      accountNames: accountNames,
      formatAmount: (v) => money.format(v, hideInPrivacy: false),
      formatDay: (d) => DateText.date(d, locale: tag),
      typeLabel: (t) => t.localized(l10n),
      datePresetLabel: (p) => p.localized(l10n),
      sortLabel: (s) => s.localized(l10n),
      recurringLabel: l10n.filterRecurringChip,
      attachmentLabel: l10n.filterAttachmentChip,
      accountFallback: l10n.txTileAccountFallback,
      categoryFallback: l10n.txTileCategoryFallback,
    );
    final activeCount = f.activeCount;

    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.txTitle),
        actions: [
          IconButton(
            tooltip: l10n.txExportTooltip,
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => _exportFilteredCsv(ref, filtered),
          ),
          if (isCupertino)
            IconButton(
              tooltip: l10n.txAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: _addTransaction,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Semantics(
                    label: l10n.txSearchLabel,
                    textField: true,
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onTapOutside: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      onSubmitted: (v) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        _searchDebounce?.cancel();
                        setState(() => _debouncedQuery = v);
                      },
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: l10n.txSearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                tooltip: l10n.txClearSearch,
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchDebounce?.cancel();
                                  _searchController.clear();
                                  setState(() => _debouncedQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: activeCount > 0
                      ? l10n.txOpenFiltersApplied(activeCount)
                      : l10n.txOpenFilters,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.mdBorder,
                    ),
                  ),
                  onPressed: _openFilters,
                  icon: Badge(
                    isLabelVisible: activeCount > 0,
                    label: Text('$activeCount'),
                    child: const Icon(Icons.filter_alt_outlined),
                  ),
                ),
              ],
            ),
          ),

          if (chips.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
                children: [
                  for (final chip in chips)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Center(
                        child: InputChip(
                          label: Text(chip.label),
                          deleteButtonTooltipMessage: l10n
                              .txRemoveFilterTooltip(chip.label),
                          onDeleted: () =>
                              setState(() => _filter = chip.removed),
                          onPressed: _openFilters,
                        ),
                      ),
                    ),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _filter = _filter.reset),
                      child: Text(l10n.actionClearAll),
                    ),
                  ),
                ],
              ),
            ),

          Container(
            width: double.infinity,
            margin: const EdgeInsetsDirectional.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
              borderRadius: AppRadii.mdBorder,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Text(
                  l10n.txResultCount(filtered.length),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 2,
                      children: [
                        Text(
                          l10n.txInPrefix,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        CurrencyText(
                          amount: filteredIncome,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: context.incomeColor,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 2,
                      children: [
                        Text(
                          l10n.txOutPrefix,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        CurrencyText(
                          amount: filteredExpense,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: context.expenseColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? (activeCount > 0 || f.query.trim().isNotEmpty
                      ? EmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          title: l10n.txNoMatchingTitle,
                          subtitle: l10n.txNoMatchingSubtitle,
                          buttonText: l10n.txClearSearchAndFilters,
                          onButtonPressed: () => setState(() {
                            _searchDebounce?.cancel();
                            _searchController.clear();
                            _debouncedQuery = '';
                            _filter = _filter.reset;
                          }),
                        )
                      : EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: l10n.txEmptyTitle,
                          subtitle: l10n.txEmptySubtitle,
                          buttonText: l10n.txAddTooltip,
                          onButtonPressed: _addTransaction,
                        ))
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: context.scrollPadding(
                      top: 8,
                      bottom: 8,
                      fab: !isCupertino,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      if (entry is _DateHeaderEntry) {
                        final label = _formatDateHeader(
                          entry.day,
                          today,
                          tag,
                          l10n,
                        );
                        return Semantics(
                          header: true,
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 4 : 16,
                              bottom: 8,
                              left: 4,
                              right: 4,
                            ),
                            child: Text(
                              label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ),
                        );
                      }
                      final row = entry as _TxRowEntry;
                      final radius = BorderRadius.vertical(
                        top: row.isFirst
                            ? const Radius.circular(AppRadii.md)
                            : Radius.zero,
                        bottom: row.isLast
                            ? const Radius.circular(AppRadii.md)
                            : Radius.zero,
                      );
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          border: Border(
                            top: row.isFirst ? borderSide : BorderSide.none,
                            bottom: row.isLast ? borderSide : BorderSide.none,
                            left: borderSide,
                            right: borderSide,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: radius,
                          child: Material(
                            color: theme.cardTheme.color,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!row.isFirst)
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    indent: 66,
                                    endIndent: 14,
                                    color: borderColor,
                                  ),
                                TransactionTile(
                                  transaction: row.tx,
                                  inCard: false,
                                  showTimeOnly: row.groupedByDate,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.txAddTooltip,
              onPressed: _addTransaction,
              child: const Icon(Icons.add),
            ),
    );
  }

  List<_ActivityListEntry> _buildEntries(
    List<TransactionItem> items,
    TransactionSort sort,
  ) {
    if (items.isEmpty) return const [];
    final groupByDate =
        sort == TransactionSort.newest || sort == TransactionSort.oldest;
    if (!groupByDate) {
      return [
        for (var i = 0; i < items.length; i++)
          _TxRowEntry(
            items[i],
            isFirst: i == 0,
            isLast: i == items.length - 1,
            groupedByDate: false,
          ),
      ];
    }

    final entries = <_ActivityListEntry>[];
    var i = 0;
    while (i < items.length) {
      final first = items[i];
      final day = DateTime(first.date.year, first.date.month, first.date.day);
      var j = i + 1;
      while (j < items.length) {
        final d = items[j].date;
        if (d.year == day.year && d.month == day.month && d.day == day.day) {
          j++;
        } else {
          break;
        }
      }
      entries.add(_DateHeaderEntry(day));
      for (var k = i; k < j; k++) {
        entries.add(
          _TxRowEntry(
            items[k],
            isFirst: k == i,
            isLast: k == j - 1,
            groupedByDate: true,
          ),
        );
      }
      i = j;
    }
    return entries;
  }

  String _formatDateHeader(
    DateTime day,
    DateTime today,
    String tag,
    AppLocalizations l10n,
  ) {
    final todayDay = DateTime(today.year, today.month, today.day);
    final yesterdayDay = DateTime(today.year, today.month, today.day - 1);
    if (day == todayDay) return l10n.datePresetToday;
    if (day == yesterdayDay) return l10n.dateYesterday;
    return DateText.date(day, locale: tag);
  }
}
