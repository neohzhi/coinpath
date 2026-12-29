import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/date_text.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/theme/app_colors.dart';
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
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
    }
    final categoryNames = _cachedCategoryNames;
    final accountNames = _cachedAccountNames;
    final filtered = _cachedFiltered;
    final filteredIncome = _cachedIncome;
    final filteredExpense = _cachedExpense;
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.txTitle),
        actions: [
          IconButton(
            tooltip: l10n.txAddTooltip,
            icon: const Icon(Icons.add),
            onPressed: _addTransaction,
          ),
          IconButton(
            tooltip: l10n.txExportTooltip,
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => _exportFilteredCsv(ref, filtered),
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
              borderRadius: BorderRadius.circular(14),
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.txInPrefix,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: CurrencyText(
                              amount: filteredIncome,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: context.incomeColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.txOutPrefix,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: CurrencyText(
                              amount: filteredExpense,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: context.expenseColor,
                              ),
                            ),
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
                        ))
                : ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: context.scrollPadding(
                      top: 8,
                      bottom: 8,
                      fab: true,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        TransactionTile(transaction: filtered[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: activeCount > 0
            ? l10n.txOpenFiltersApplied(activeCount)
            : l10n.txOpenFilters,
        onPressed: _openFilters,
        child: Badge(
          isLabelVisible: activeCount > 0,
          label: Text('$activeCount'),
          child: const Icon(Icons.filter_alt_outlined),
        ),
      ),
    );
  }
}
