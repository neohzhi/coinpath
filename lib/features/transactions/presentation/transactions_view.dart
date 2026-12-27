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
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    if (filtered.isEmpty) {
      showNotice(
        ScaffoldMessenger.of(context),
        'No transactions to export',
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
      title: 'Export transactions',
      fileName: 'Coinpath_Transactions.csv',
      content: csvData,
      mimeType: 'text/csv',
    );
  }

  @override
  Widget build(BuildContext context) {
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
        _cachedFilter != f) {
      _cachedTxRef = transactions;
      _cachedToday = today;
      _cachedAccountsRef = accounts;
      _cachedCategoriesRef = categories;
      _cachedFilter = f;
      _cachedCategoryNames = {for (final c in categories) c.id: c.name};
      _cachedAccountNames = {for (final a in accounts) a.id: a.name};
      _cachedFiltered = f.apply(
        transactions,
        now: today,
        categoryNames: _cachedCategoryNames,
        accountNames: _cachedAccountNames,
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
      formatDay: DateText.date,
    );
    final activeCount = f.activeCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Add transaction',
            icon: const Icon(Icons.add),
            onPressed: _addTransaction,
          ),
          IconButton(
            tooltip: 'Export filtered transactions to a spreadsheet',
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => _exportFilteredCsv(ref, filtered),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Semantics(
              label: 'Search transactions',
              textField: true,
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                // Tapping ANY other widget (not just empty space) drops focus.
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                onSubmitted: (v) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  _searchDebounce?.cancel();
                  setState(() => _debouncedQuery = v);
                },
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search title, tag, person, place, category...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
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

          // Active filters: always visible, each one removable.
          if (chips.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final chip in chips)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Center(
                        child: InputChip(
                          label: Text(chip.label),
                          deleteButtonTooltipMessage:
                              'Remove filter: ${chip.label}',
                          onDeleted: () =>
                              setState(() => _filter = chip.removed),
                          onPressed: _openFilters,
                        ),
                      ),
                    ),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _filter = _filter.reset),
                      child: const Text('Clear all'),
                    ),
                  ),
                ],
              ),
            ),

          // Results summary
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                  filtered.length == 1
                      ? '1 Result'
                      : '${filtered.length} Results',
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
                          'In: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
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
                          'Out: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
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

          // Transaction List
          Expanded(
            child: filtered.isEmpty
                ? (activeCount > 0 || f.query.trim().isNotEmpty
                      ? EmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          title: 'No matching transactions',
                          subtitle:
                              'Nothing fits the current search and filters.',
                          buttonText: 'Clear search and filters',
                          onButtonPressed: () => setState(() {
                            _searchDebounce?.cancel();
                            _searchController.clear();
                            _debouncedQuery = '';
                            _filter = _filter.reset;
                          }),
                        )
                      : const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No transactions yet',
                          subtitle: 'Add your first transaction with the + button above.',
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
      // Icon-only: the tooltip is also the screen-reader label, and the badge shows how many are applied.
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: activeCount > 0
            ? 'Filters, $activeCount applied. Open filters'
            : 'Open filters',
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
