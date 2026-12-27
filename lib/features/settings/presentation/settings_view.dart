import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:isolate';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/state/theme_mode_x.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/settings/presentation/about_legal_screen.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/features/capture/presentation/capture_view.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/settings/presentation/csv_import_sheet.dart';

class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  bool _busy = false;

  Future<void> _runGuarded(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const List<Map<String, String>> _currencies = [
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
    {'code': 'INR', 'symbol': '₹', 'name': 'Indian Rupee'},
    {'code': 'JPY', 'symbol': '¥', 'name': 'Japanese Yen'},
    {'code': 'CAD', 'symbol': 'CA\$', 'name': 'Canadian Dollar'},
    {'code': 'AUD', 'symbol': 'AU\$', 'name': 'Australian Dollar'},
    {'code': 'SGD', 'symbol': 'SG\$', 'name': 'Singapore Dollar'},
    {'code': 'MYR', 'symbol': 'RM', 'name': 'Malaysian Ringgit'},
    {'code': 'IDR', 'symbol': 'Rp', 'name': 'Indonesian Rupiah'},
    {'code': 'BRL', 'symbol': 'R\$', 'name': 'Brazilian Real'},
  ];

  void _showCurrencyPicker(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView.separated(
        padding: EdgeInsets.fromLTRB(20, 16, 20, ctx.sheetBottomPadding(16)),
        itemCount: _currencies.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final c = _currencies[index];
          final isSelected = money.code == c['code'];
          return ListTile(
            title: Text('${c['name']} (${c['code']})'),
            trailing: Text(
              c['symbol']!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            selected: isSelected,
            onTap: () {
              commands.setCurrency(c['code']!, c['symbol']!);
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  Future<void> _exportFullBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final commands = ref.commands;
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final String content;
    try {
      content = await runWithProgress(
        context,
        'Preparing backup…',
        commands.exportBackupAsync,
      );
    } catch (e, st) {
      developer.log(
        'Coinpath: backup export failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      showNotice(
        messenger,
        'Could not prepare the backup file. Please try again.',
        kind: NoticeKind.error,
      );
      return;
    }
    if (!context.mounted) return;
    await FileShareService.exportTextFile(
      context,
      title: 'Back up your data',
      fileName: 'Coinpath_Backup_$date.json',
      content: content,
      mimeType: 'application/json',
    );
  }

  Future<void> _exportLedgerCsv(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final transactions = ref.read(transactionsProvider);
    final String csv;
    try {
      csv = await runWithProgress(
        context,
        'Preparing spreadsheet…',
        () => Isolate.run(
          () => TransactionCsv.exportTransactionsToCsv(
            transactions: transactions,
            accounts: accounts,
            categories: categories,
          ),
        ),
      );
    } catch (e, st) {
      developer.log(
        'Coinpath: CSV export failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      showNotice(
        messenger,
        'Could not prepare the spreadsheet. Please try again.',
        kind: NoticeKind.error,
      );
      return;
    }
    if (!context.mounted) return;
    await FileShareService.exportTextFile(
      context,
      title: 'Export to spreadsheet',
      fileName: 'Coinpath_Full_Ledger.csv',
      content: csv,
      mimeType: 'text/csv',
    );
  }

  Future<void> _showDetails(
    BuildContext context,
    String title,
    List<String> lines,
  ) {
    final shown = lines.take(12).toList();
    final extra = lines.length - shown.length;
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(
            '${shown.join('\n')}${extra > 0 ? '\n…and $extra more' : ''}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Largest file we will read into memory (a backup of ~100k transactions is ~25 MB).
  static const _maxImportBytes = 30 * 1024 * 1024;

  void _showTooLarge(ScaffoldMessengerState messenger) => showNotice(
    messenger,
    'That file is too large to import (over 30 MB).',
    kind: NoticeKind.error,
  );

  Future<void> _importBackupFile(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
      );
      if (pickedFiles.isEmpty) return; // cancelled

      final file = pickedFiles.first;
      final ext = file.extension?.toLowerCase();
      if (ext != 'json' && ext != 'csv') {
        showNotice(
          messenger,
          'Choose a .json backup or a .csv spreadsheet file.',
          kind: NoticeKind.error,
        );
        return;
      }

      // Checked before reading, so a huge file never reaches memory. The size
      // can be unknown, so what was actually read is checked too.
      if ((await file.length() ?? 0) > _maxImportBytes) {
        _showTooLarge(messenger);
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxImportBytes) {
        _showTooLarge(messenger);
        return;
      }
      if (!context.mounted) return;
      final String content;
      try {
        content = await runWithProgress(
          context,
          'Reading file…',
          () => Isolate.run(
            // Strict UTF-8 for JSON backups so damaged bytes never corrupt the
            // ledger with replacement characters; lenient for Windows CSVs.
            () => utf8.decode(bytes, allowMalformed: ext == 'csv'),
          ),
        );
      } on FormatException {
        showNotice(
          messenger,
          'This backup file is corrupted or not valid UTF-8 text.',
          kind: NoticeKind.error,
        );
        return;
      }
      if (!context.mounted) return;

      if (ext == 'json') {
        await _restoreBackup(context, messenger, ref, content);
      } else {
        await _importCsv(context, messenger, ref, content);
      }
    } catch (e, st) {
      developer.log(
        'Coinpath: import failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      showNotice(
        messenger,
        'Could not import this file. Please try again.',
        kind: NoticeKind.error,
      );
    }
  }

  /// Backup file: validate and show what is inside FIRST, then confirm, then replace.
  Future<void> _restoreBackup(
    BuildContext context,
    ScaffoldMessengerState messenger,
    WidgetRef ref,
    String content,
  ) async {
    final commands = ref.commands;
    final prep = await runWithProgress(
      context,
      'Checking backup…',
      () => commands.prepareRestore(content),
    );
    final preview = prep.preview;
    if (preview == null) {
      showNotice(
        messenger,
        'Restore failed: ${prep.error}',
        kind: NoticeKind.error,
      );
      return;
    }
    if (!context.mounted) return;
    final ok = await confirmDestructive(
      context,
      title: 'Replace all data?',
      message: preview.summary(),
      confirmLabel: 'Restore',
    );
    if (!ok || !context.mounted) return;

    final warnings = <String>[];
    final error = await runWithProgress(
      context,
      'Restoring your data…',
      () => commands.applyRestore(preview, warningsOut: warnings),
    );
    if (!context.mounted) return;
    if (error != null) {
      showNotice(messenger, 'Restore failed: $error', kind: NoticeKind.error);
      return;
    }
    showNotice(
      messenger,
      'Backup restored successfully.',
      kind: NoticeKind.success,
    );
    if (warnings.isNotEmpty) {
      await _showDetails(context, 'Restored with notes', warnings);
    }
  }

  static Future<CsvImportResult> _parseCsvInIsolate({
    required String csvString,
    required List<Account> accounts,
    required List<Category> categories,
    required List<TransactionItem> existing,
  }) => Isolate.run(
    () => TransactionCsv.importTransactionsFromCsv(
      csvString: csvString,
      accounts: accounts,
      categories: categories,
      existing: existing,
    ),
  );

  /// Spreadsheet: parse, show what would happen, confirm, import, offer Undo.
  Future<void> _importCsv(
    BuildContext context,
    ScaffoldMessengerState messenger,
    WidgetRef ref,
    String content,
  ) async {
    final commands = ref.commands;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final transactions = ref.read(transactionsProvider);
    final result = await runWithProgress(
      context,
      'Reading CSV…',
      () => _parseCsvInIsolate(
        csvString: content,
        accounts: accounts,
        categories: categories,
        existing: transactions,
      ),
    );
    if (!context.mounted) return;

    final notes = <String>[
      if (result.duplicates > 0)
        '${result.duplicates} row(s) are already in the app and were left out.',
      if (result.defaultedAccount > 0)
        '${result.defaultedAccount} row(s) used the first account (name not recognised).',
      if (result.defaultedCategory > 0)
        '${result.defaultedCategory} row(s) used a default category (name not recognised).',
      if (result.defaultedDate > 0)
        '${result.defaultedDate} row(s) had no date and will be dated today.',
      if (result.signInferred > 0)
        '${result.signInferred} row(s) had no Type; income/expense was taken from the +/- sign.',
      if (result.signInferenceUnavailable) 'Some rows have no Type and all amounts have the same sign, so they were added as expenses.',
      ...result.skipped,
    ];

    if (result.transactions.isEmpty) {
      showNotice(
        messenger,
        result.duplicates > 0
            ? 'Nothing new to import: those rows are already in the app.'
            : 'No transactions to import.',
        kind: NoticeKind.info,
      );
      if (notes.isNotEmpty && context.mounted) {
        await _showDetails(context, 'Import notes', notes);
      }
      return;
    }

    final n = result.transactions.length;
    final ok = await showCsvImportPreview(context, result);
    if (!ok || !context.mounted) return;

    final outcome = await runWithProgress(
      context,
      'Importing…',
      () => commands.importTransactions(result.transactions),
    );
    if (!context.mounted) return;
    if (!outcome.saved) {
      showNotice(
        messenger,
        'Could not save the imported transactions, so nothing was added. Please try again.',
        kind: NoticeKind.error,
      );
      return;
    }
    // Notes first: the Undo notice times out, so it must not start behind them.
    if (notes.isNotEmpty) await _showDetails(context, 'Import notes', notes);
    showUndoSnackBar(
      messenger,
      'Imported $n transaction${n == 1 ? '' : 's'}.',
      () => commands.removeTransactions(outcome.ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final commands = ref.commands;
    final money = ref.watch(moneyProvider);
    final themeMode = ref.watch(themeModeProvider);
    final canUndoRestore = ref.watch(canUndoRestoreProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          _sectionHeader(context, 'Appearance'),
          _AppearanceSelector(
            selected: themeMode.material,
            onChanged: (mode) => commands.setThemeMode(mode.app),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'Preferences'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Primary Currency'),
                  subtitle: Text('${money.code} (${money.symbol})'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => _showCurrencyPicker(context, ref),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: const Text('Privacy Mode'),
                  value: money.hidden,
                  onChanged: (_) => commands.togglePrivacyMode(),
                ),
                if (ref.watch(captureProvider.select((s) => s.supported))) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Expense capture'),
                    subtitle: const Text(
                      'Suggest expenses from payment notifications',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () => context.pushPage<void>(const CaptureView()),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'Backup & Restore'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: const Text('Back Up My Data'),
                  subtitle: const Text(
                    'Full backup (JSON). Use this to restore your data.',
                  ),
                  onTap: _busy
                      ? null
                      : () =>
                            _runGuarded(() => _exportFullBackup(context, ref)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_download_outlined),
                  title: const Text('Restore From Backup'),
                  subtitle: const Text(
                    'A JSON backup replaces your data. A CSV file adds transactions.',
                  ),
                  onTap: _busy
                      ? null
                      : () =>
                            _runGuarded(() => _importBackupFile(context, ref)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: const Text('Export to Spreadsheet'),
                  subtitle: const Text(
                    'Transactions only (CSV). Not a full backup.',
                  ),
                  onTap: _busy
                      ? null
                      : () => _runGuarded(() => _exportLedgerCsv(context, ref)),
                ),
                if (canUndoRestore) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: const Text('Undo Last Restore / Reset'),
                    onTap: _busy
                        ? null
                        : () => _runGuarded(() async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await confirmDestructive(
                              context,
                              title: 'Undo last restore / reset?',
                              message: 'This replaces your current data with what you had before it.',
                              confirmLabel: 'Undo',
                            );
                            if (!ok || !context.mounted) return;
                            final done = await runWithProgress(
                              context,
                              'Restoring previous data…',
                              commands.undoLastRestore,
                            );
                            showNotice(
                              messenger,
                              done
                                  ? 'Previous data restored.'
                                  : 'Nothing to undo.',
                              kind: done ? NoticeKind.success : NoticeKind.info,
                            );
                          }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'About'),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About & Legal'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => context.pushPage<void>(const AboutLegalScreen()),
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'Danger Zone'),
          AppCard(
            padding: EdgeInsets.zero,
            borderColor: context.expenseColor.withAlpha(50),
            child: ListTile(
              leading: Icon(Icons.delete_forever, color: context.expenseColor),
              title: Text(
                'Reset All Data',
                style: TextStyle(
                  color: context.expenseColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: _busy
                  ? null
                  : () => _runGuarded(() async {
                      final messenger = ScaffoldMessenger.of(context);
                      final capture = ref.read(captureProvider.notifier);
                      final confirm = await confirmDestructive(
                        context,
                        title: 'Reset everything?',
                        message:
                            'All accounts, transactions, budgets, goals and other records will be cleared. '
                            'A copy is kept so you can undo this right after.',
                        confirmLabel: 'Reset All',
                      );
                      if (!confirm || !context.mounted) return;
                      final ok = await runWithProgress(
                        context,
                        'Resetting data…',
                        () async {
                          final resetOk = await commands.resetAll();
                          if (resetOk) {
                            await capture.clearAll();
                          }
                          return resetOk;
                        },
                      );
                      if (!ok) {
                        showNotice(
                          messenger,
                          'Could not reset your data. Nothing was cleared.',
                          kind: NoticeKind.error,
                        );
                        return;
                      }
                      showUndoSnackBar(
                        messenger,
                        'All data has been reset.',
                        () {
                          Future<void> runUndo() async {
                            final done = mounted
                                ? await runWithProgress(
                                    context,
                                    'Restoring previous data…',
                                    commands.undoLastRestore,
                                  )
                                : await commands.undoLastRestore();
                            showNotice(
                              messenger,
                              done
                                  ? 'Previous data restored.'
                                  : 'Nothing to undo.',
                              kind: done ? NoticeKind.success : NoticeKind.info,
                            );
                          }

                          if (mounted) {
                            _runGuarded(runUndo);
                          } else {
                            runUndo();
                          }
                        },
                      );
                    }),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- appearance

/// System / Light / Dark chooser. Each option is at least 48dp tall; when the
/// user's text size is large the icons are dropped, and at very large sizes
/// the options stack vertically so the labels never get cut off.
class _AppearanceSelector extends StatelessWidget {
  const _AppearanceSelector({required this.selected, required this.onChanged});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  static const _options = <(ThemeMode, String, IconData)>[
    (ThemeMode.system, 'System', Icons.brightness_auto_outlined),
    (ThemeMode.light, 'Light', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final showIcons = scale <= 1.3;
    final stacked = scale > 1.8;
    final animate = !MediaQuery.disableAnimationsOf(context);

    final segments = [
      for (final (mode, label, icon) in _options)
        _AppearanceSegment(
          label: label,
          icon: showIcons ? icon : null,
          selected: selected == mode,
          animate: animate,
          onTap: () => onChanged(mode),
        ),
    ];

    return Semantics(
      container: true,
      label: 'Appearance',
      child: AppCard(
        padding: const EdgeInsets.all(6),
        radius: 28,
        child: stacked
            ? Column(
                children: [
                  for (final s in segments)
                    SizedBox(width: double.infinity, child: s),
                ],
              )
            : Row(children: [for (final s in segments) Expanded(child: s)]),
      ),
    );
  }
}

class _AppearanceSegment extends StatelessWidget {
  const _AppearanceSegment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.animate,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final color = selected ? primary : theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      // Material (not a decorated container) so the ink splash is drawn on top of the fill.
      child: Material(
        animationDuration: animate
            ? const Duration(milliseconds: 180)
            : Duration.zero,
        color: selected ? primary.withAlpha(36) : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: color),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
