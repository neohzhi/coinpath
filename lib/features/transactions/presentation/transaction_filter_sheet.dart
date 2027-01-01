import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_filter.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Opens the filter sheet. Completes with the new filter when the user taps
/// "Show N results", or `null` if they dismiss it (changes are discarded).
Future<TransactionFilter?> showTransactionFilterSheet(
  BuildContext context, {
  required TransactionFilter initial,
}) {
  return showModalBottomSheet<TransactionFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.94,
      child: TransactionFilterSheet(initial: initial),
    ),
  );
}

class TransactionFilterSheet extends ConsumerStatefulWidget {
  const TransactionFilterSheet({super.key, required this.initial});
  final TransactionFilter initial;

  @override
  ConsumerState<TransactionFilterSheet> createState() =>
      _TransactionFilterSheetState();
}

class _TransactionFilterSheetState
    extends ConsumerState<TransactionFilterSheet> {
  late TransactionFilter _draft = widget.initial;
  // Optional: an empty box means "no limit" (shown as a grey 0.00).
  late final MoneyEditingController _min = MoneyEditingController(
    amount: widget.initial.minAmount,
    decimals: ref.read(moneyProvider).decimals,
    optional: true,
  );
  late final MoneyEditingController _max = MoneyEditingController(
    amount: widget.initial.maxAmount,
    decimals: ref.read(moneyProvider).decimals,
    optional: true,
  );
  String? _amountError;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Set<T> _toggled<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  void _update(TransactionFilter next) => setState(() => _draft = next);

  /// Writes both amount boxes into the draft. Digits can't be invalid any more;
  /// the only problem left is a minimum above the maximum.
  void _amountsChanged() {
    final lo = _min.amount;
    final hi = _max.amount;
    final error = (lo != null && hi != null && lo > hi)
        ? context.l10n.filterMinGtMaxError
        : null;
    setState(() {
      _amountError = error;
      if (error == null) {
        _draft = _draft.copyWith(
          minAmount: lo,
          maxAmount: hi,
          clearMinAmount: lo == null,
          clearMaxAmount: hi == null,
        );
      }
    });
  }

  Future<void> _pickCustomRange() async {
    final now = ref.read(todayProvider);
    final initial =
        _draft.datePreset == DatePreset.custom &&
            _draft.customStart != null &&
            _draft.customEnd != null
        ? DateTimeRange(start: _draft.customStart!, end: _draft.customEnd!)
        : DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: initial,
      helpText: context.l10n.filterSelectDates,
    );
    if (picked == null || !mounted) {
      return;
    }
    _update(
      _draft.copyWith(
        datePreset: DatePreset.custom,
        customStart: picked.start,
        customEnd: picked.end,
      ),
    );
  }

  // ----------------------------------------------------------------- pieces

  Widget _section(String title, Widget child, {String? hint}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(hint, style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  /// A selectable pill. No checkmark: the selected state is the tinted fill, the
  /// outline and bold text (also announced as "selected" to screen readers).
  Widget _pill(
    String label,
    bool selected,
    VoidCallback onTap, {
    Color? color,
    Widget? avatar,
  }) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    return FilterChip(
      showCheckmark: false,
      avatar: avatar,
      label: Text(label),
      selected: selected,
      selectedColor: c.withAlpha(40),
      side: BorderSide(color: selected ? c : theme.colorScheme.outlineVariant),
      labelStyle: TextStyle(
        color: selected ? c : null,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _wrap(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider);
    final labels = ref.watch(labelStatsProvider);
    final today = ref.watch(todayProvider);
    final categoryNames = {
      for (final c in categories) c.id: localizedCategoryName(c, l10n),
    };
    final accountNames = {
      for (final a in accounts) a.id: localizedAccountName(a, l10n),
    };
    final count = _draft.count(
      transactions,
      now: today,
      categoryNames: categoryNames,
      accountNames: accountNames,
    );

    final expenseCats = categories.where((c) => !c.isIncome).toList();
    final incomeCats = categories.where((c) => c.isIncome).toList();
    final tags = labels.tags.keys.toList();
    final people = labels.people.keys.toList();
    final places = labels.places.keys.toList();

    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final canReset =
        _draft.isFiltering ||
        _draft.sort != TransactionSort.newest ||
        _amountError != null;

    Widget categoryGroup(String title, List<Category> categories) {
      if (categories.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _wrap([
              for (final c in categories)
                _pill(
                  localizedCategoryName(c, l10n),
                  _draft.categoryIds.contains(c.id),
                  () => _update(
                    _draft.copyWith(
                      categoryIds: _toggled(_draft.categoryIds, c.id),
                    ),
                  ),
                  avatar: Icon(
                    AppIcons.resolve(c.iconCode),
                    size: 16,
                    color: AppColors.iconOnTint(
                      Color(c.colorValue),
                      isDark: theme.brightness == Brightness.dark,
                      tintAlpha: 0,
                      surface: _draft.categoryIds.contains(c.id)
                          ? Color.alphaBlend(
                              theme.colorScheme.primary.withAlpha(40),
                              theme.colorScheme.surface,
                            )
                          : theme.colorScheme.surface,
                    ),
                  ),
                ),
            ]),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.filterTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: canReset
                      ? () => setState(() {
                          _draft = _draft.reset;
                          _min.setAmount(null);
                          _max.setAmount(null);
                          _amountError = null;
                        })
                      : null,
                  child: Text(l10n.actionReset),
                ),
                IconButton(
                  tooltip: l10n.filterCloseTooltip,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _section(
                    l10n.filterSortBy,
                    _wrap([
                      for (final s in TransactionSort.values)
                        _pill(
                          s.localized(l10n),
                          _draft.sort == s,
                          () => _update(_draft.copyWith(sort: s)),
                        ),
                    ]),
                  ),
                  _section(
                    l10n.filterType,
                    _wrap([
                      _pill(
                        l10n.txTypeExpense,
                        _draft.types.contains(TransactionType.expense),
                        () => _update(
                          _draft.copyWith(
                            types: _toggled(
                              _draft.types,
                              TransactionType.expense,
                            ),
                          ),
                        ),
                        color: context.expenseColor,
                      ),
                      _pill(
                        l10n.txTypeIncome,
                        _draft.types.contains(TransactionType.income),
                        () => _update(
                          _draft.copyWith(
                            types: _toggled(
                              _draft.types,
                              TransactionType.income,
                            ),
                          ),
                        ),
                        color: context.incomeColor,
                      ),
                      _pill(
                        l10n.txTypeTransfer,
                        _draft.types.contains(TransactionType.transfer),
                        () => _update(
                          _draft.copyWith(
                            types: _toggled(
                              _draft.types,
                              TransactionType.transfer,
                            ),
                          ),
                        ),
                        color: context.transferColor,
                      ),
                    ]),
                    hint: l10n.filterTypeHint,
                  ),
                  _section(
                    l10n.filterDate,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _wrap([
                          for (final p in DatePreset.values)
                            _pill(
                              p.localized(l10n),
                              _draft.datePreset == p,
                              () => p == DatePreset.custom
                                  ? _pickCustomRange()
                                  : _update(_draft.copyWith(datePreset: p)),
                              avatar: p == DatePreset.custom
                                  ? const Icon(Icons.calendar_month, size: 16)
                                  : null,
                            ),
                        ]),
                        if (_draft.datePreset == DatePreset.custom &&
                            _draft.hasDate) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${DateText.date(_draft.customStart!, locale: tag)} – ${DateText.date(_draft.customEnd!, locale: tag)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _pickCustomRange,
                                child: Text(l10n.filterChangeDates),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  _section(
                    l10n.filterAmount,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _amountField(_min, l10n.filterMinimum),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _amountField(_max, l10n.filterMaximum),
                            ),
                          ],
                        ),
                        if (_amountError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _amountError!,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    hint: l10n.filterAmountHint,
                  ),
                  if (accounts.length > 1)
                    _section(
                      l10n.filterAccounts,
                      _wrap([
                        for (final a in accounts)
                          _pill(
                            localizedAccountName(a, l10n),
                            _draft.accountIds.contains(a.id),
                            () => _update(
                              _draft.copyWith(
                                accountIds: _toggled(_draft.accountIds, a.id),
                              ),
                            ),
                            avatar: Icon(
                              AppIcons.resolve(a.iconCode),
                              size: 16,
                              color: AppColors.iconOnTint(
                                Color(a.colorValue),
                                isDark: theme.brightness == Brightness.dark,
                                tintAlpha: 0,
                                surface: _draft.accountIds.contains(a.id)
                                    ? Color.alphaBlend(
                                        theme.colorScheme.primary.withAlpha(40),
                                        theme.colorScheme.surface,
                                      )
                                    : theme.colorScheme.surface,
                              ),
                            ),
                          ),
                      ]),
                    ),
                  _section(
                    l10n.filterCategories,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        categoryGroup(l10n.txTypeExpense, expenseCats),
                        categoryGroup(l10n.txTypeIncome, incomeCats),
                      ],
                    ),
                  ),
                  if (tags.isNotEmpty)
                    _section(
                      l10n.filterLabels,
                      _wrap([
                        for (final t in tags)
                          _pill(
                            '#$t',
                            _draft.tags.contains(t),
                            () => _update(
                              _draft.copyWith(tags: _toggled(_draft.tags, t)),
                            ),
                          ),
                      ]),
                    ),
                  if (people.isNotEmpty)
                    _section(
                      l10n.filterPeople,
                      _wrap([
                        for (final p in people)
                          _pill(
                            '@$p',
                            _draft.people.contains(p),
                            () => _update(
                              _draft.copyWith(
                                people: _toggled(_draft.people, p),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  if (places.isNotEmpty)
                    _section(
                      l10n.filterPlaces,
                      _wrap([
                        for (final p in places)
                          _pill(
                            p,
                            _draft.places.contains(p),
                            () => _update(
                              _draft.copyWith(
                                places: _toggled(_draft.places, p),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  _section(
                    l10n.filterMore,
                    Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.filterRecurringOnly),
                          subtitle: Text(l10n.filterRecurringOnlySubtitle),
                          value: _draft.recurringOnly,
                          onChanged: (v) =>
                              _update(_draft.copyWith(recurringOnly: v)),
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.filterAttachmentOnly),
                          value: _draft.attachmentOnly,
                          onChanged: (v) =>
                              _update(_draft.copyWith(attachmentOnly: v)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            padding: EdgeInsetsDirectional.fromSTEB(
              20,
              12,
              20,
              keyboardOpen ? 12 : media.viewPadding.bottom + 12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (count == 0 && _amountError == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.filterNoMatches,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: context.warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: _amountError != null
                      ? null
                      : () => Navigator.pop(context, _draft),
                  child: Text(l10n.filterShowResults(count)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountField(MoneyEditingController c, String label) {
    return MoneyField(
      controller: c,
      label: label,
      onChanged: (_) => _amountsChanged(),
    );
  }
}
