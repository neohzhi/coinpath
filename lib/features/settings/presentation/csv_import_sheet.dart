import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/data/import_preview.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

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
  late final String? _warning;

  @override
  void initState() {
    super.initState();
    _preview = ImportPreview(widget.result.transactions);
    _first = _preview.first;
    _last = _preview.last;
    _expenseTotal = _preview.total(TransactionType.expense);
    _incomeTotal = _preview.total(TransactionType.income);
    _transferTotal = _preview.total(TransactionType.transfer);
    _warning = ImportPreview.warningFor(widget.result.headers);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = widget.result;
    final setting = ref.watch(moneyProvider);
    // Privacy Mode hides amounts, but checking a file needs them on request.
    final money = setting.hidden && _reveal
        ? MoneyFormat(code: setting.code, symbol: setting.symbol, hidden: false)
        : setting;
    final accounts = {
      for (final a in ref.watch(accountsProvider)) a.id: a.name,
    };
    final count = result.transactions.length;
    final totals = <(double, String)>[
      (_expenseTotal, 'Total expenses'),
      (_incomeTotal, 'Total income'),
      (_transferTotal, 'Total transfers'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, context.sheetBottomPadding(16)),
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
                    'Import $count transaction${count == 1 ? '' : 's'}?',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateText.shortDate(_first)} ${_first.year} – '
                  '${DateText.shortDate(_last)} ${_last.year}',
                ),
                if (_warning != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _warning,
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
                                ? 'Amount hidden'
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
                      child: Text(_reveal ? 'Hide amounts' : 'Show amounts'),
                    ),
                  ),
                const Divider(height: 24),
                for (final t in result.transactions.take(_previewRows))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      '${t.title} · ${money.format(t.amount)}',
                      semanticsLabel: money.hidden
                          ? '${t.title}, amount hidden'
                          : null,
                    ),
                    subtitle: Text(
                      '${DateText.shortDate(t.date)} ${t.date.year} · '
                      '${t.type.name} · ${accounts[t.accountId] ?? ''}',
                    ),
                  ),
                if (count > _previewRows)
                  Text('…and ${count - _previewRows} more'),
                const SizedBox(height: 12),
                Text(
                  [
                    if (result.skipped.isNotEmpty)
                      '${result.skipped.length} row(s) will be skipped.',
                    if (result.duplicates > 0)
                      '${result.duplicates} duplicate(s) were left out.',
                    if (result.defaultedDate > 0)
                      '${result.defaultedDate} row(s) have no date and will be dated today.',
                    if (result.defaultedAccount > 0)
                      '${result.defaultedAccount} row(s) use your first account (name not recognised).',
                    if (result.defaultedCategory > 0)
                      '${result.defaultedCategory} row(s) use a default category.',
                    if (result.signInferenceUnavailable)
                      'Rows with no Type are added as expenses.',
                    'You can undo right after.',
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
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Import $count'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
