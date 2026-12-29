import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/data/import_preview.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

const _previewRows = 5;

/// Shows the first rows and totals of a CSV before anything is written.
/// Returns true only when the user taps Import.
Future<bool> showCsvImportPreview(
  BuildContext context,
  CsvImportResult result,
) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _CsvImportSheet(result),
    ) ??
    false;

class _CsvImportSheet extends ConsumerStatefulWidget {
  const _CsvImportSheet(this.result);

  final CsvImportResult result;

  @override
  ConsumerState<_CsvImportSheet> createState() => _CsvImportSheetState();
}

class _CsvImportSheetState extends ConsumerState<_CsvImportSheet> {
  bool _reveal = false;
  late final ImportPreview _preview;
  late final DateTime _first;
  late final DateTime _last;
  late final double _expenseTotal;
  late final double _incomeTotal;
  late final double _transferTotal;

  @override
  void initState() {
    super.initState();
    _preview = ImportPreview(widget.result.transactions);
    _first = _preview.first;
    _last = _preview.last;
    _expenseTotal = _preview.total(TransactionType.expense);
    _incomeTotal = _preview.total(TransactionType.income);
    _transferTotal = _preview.total(TransactionType.transfer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final theme = Theme.of(context);
    final result = widget.result;
    final setting = ref.watch(moneyProvider);
    final money = setting.hidden && _reveal
        ? MoneyFormat(
            code: setting.code,
            symbol: setting.symbol,
            hidden: false,
            locale: setting.locale,
          )
        : setting;
    final accounts = {
      for (final a in ref.watch(accountsProvider))
        a.id: localizedAccountName(a, l10n),
    };
    final count = result.transactions.length;
    final warning = ImportPreview.warningFor(result.headers, l10n: l10n);
    final totals = <(double, String)>[
      (_expenseTotal, l10n.csvTotalExpenses),
      (_incomeTotal, l10n.csvTotalIncome),
      (_transferTotal, l10n.csvTotalTransfers),
    ];

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        0,
        20,
        context.sheetBottomPadding(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.csvPreviewTitle(count),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateText.date(_first, locale: tag)} – '
                  '${DateText.date(_last, locale: tag)}',
                ),
                if (warning != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      warning,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                for (final (total, label) in totals)
                  if (total > 0)
                    MergeSemantics(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 12,
                        children: [
                          Text(label),
                          Text(
                            money.format(total),
                            semanticsLabel: money.hidden
                                ? l10n.amountHidden
                                : null,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                if (setting.hidden)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(() => _reveal = !_reveal),
                      child: Text(
                        _reveal ? l10n.csvHideAmounts : l10n.csvShowAmounts,
                      ),
                    ),
                  ),
                const Divider(height: 24),
                for (final t in result.transactions.take(_previewRows))
                  Builder(
                    builder: (_) {
                      final title = localizedTransactionTitle(t, l10n);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          '$title · ${money.format(t.amount)}',
                          semanticsLabel: money.hidden
                              ? l10n.csvPreviewHiddenA11y(title)
                              : null,
                        ),
                        subtitle: Text(
                          '${DateText.date(t.date, locale: tag)} · '
                          '${t.type.localized(l10n)} · ${accounts[t.accountId] ?? ''}',
                        ),
                      );
                    },
                  ),
                if (count > _previewRows)
                  Text(l10n.settingsAndMore(count - _previewRows)),
                const SizedBox(height: 12),
                Text(
                  [
                    if (result.skipped.isNotEmpty)
                      l10n.csvSkippedNote(result.skipped.length),
                    if (result.duplicates > 0)
                      l10n.csvDupesLeftOut(result.duplicates),
                    if (result.defaultedDate > 0)
                      l10n.csvNoDateNote(result.defaultedDate),
                    if (result.defaultedAccount > 0)
                      l10n.csvDefaultAccNote(result.defaultedAccount),
                    if (result.defaultedCategory > 0)
                      l10n.csvDefaultCatNote(result.defaultedCategory),
                    if (result.signInferenceUnavailable) l10n.csvNoTypeExpense,
                    l10n.csvUndoRightAfter,
                  ].join(' '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            overflowSpacing: 8,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.csvImportButton(count)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
