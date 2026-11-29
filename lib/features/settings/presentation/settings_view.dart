import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import 'dart:convert';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/state/theme_mode_x.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/features/home_widget/presentation/home_widgets_view.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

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

  void _showCurrencyPicker(BuildContext context, AppController state) {
    showModalBottomSheet(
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
          final isSelected = state.currency == c['code'];
          return ListTile(
            title: Text('${c['name']} (${c['code']})'),
            trailing: Text(
              c['symbol']!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            selected: isSelected,
            onTap: () {
              state.setCurrency(c['code']!, c['symbol']!);
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  void _exportFullBackup(BuildContext context, AppController state) {
    final date = DateTime.now().toIso8601String().substring(0, 10);
    FileShareService.exportTextFile(
      context,
      title: 'Back up your data',
      fileName: 'Coinpath_Backup_$date.json',
      content: state.exportBackup(),
      mimeType: 'application/json',
    );
  }

  void _exportLedgerCsv(BuildContext context, AppController state) {
    final csv = TransactionCsv.exportTransactionsToCsv(
      transactions: state.transactions,
      accounts: state.accounts,
      categories: state.categories,
    );
    FileShareService.exportTextFile(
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

  Future<void> _importBackupFile(
    BuildContext context,
    AppController state,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
      );
      if (pickedFiles.isEmpty) return; // cancelled

      final file = pickedFiles.first;
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxImportBytes) {
        showNotice(
          messenger,
          'That file is too large to import (over 30 MB).',
          kind: NoticeKind.error,
        );
        return;
      }
      // allowMalformed: a stray byte in a Windows-edited CSV must not abort the import.
      final content = utf8.decode(bytes, allowMalformed: true);

      switch (file.extension?.toLowerCase()) {
        case 'json':
          if (!context.mounted) return;
          await _restoreBackup(context, messenger, state, content);
        case 'csv':
          if (!context.mounted) return;
          await _importCsv(context, messenger, state, content);
        default:
          showNotice(
            messenger,
            'Choose a .json backup or a .csv spreadsheet file.',
            kind: NoticeKind.error,
          );
      }
    } catch (e) {
      showNotice(messenger, 'Import error: $e', kind: NoticeKind.error);
    }
  }

  /// Backup file: validate and show what is inside FIRST, then confirm, then replace.
  Future<void> _restoreBackup(
    BuildContext context,
    ScaffoldMessengerState messenger,
    AppController state,
    String content,
  ) async {
    final prep = await state.prepareRestore(content);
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
      () => state.applyRestore(preview, warningsOut: warnings),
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

  /// Spreadsheet: parse, show what would happen, confirm, import, offer Undo.
  Future<void> _importCsv(
    BuildContext context,
    ScaffoldMessengerState messenger,
    AppController state,
    String content,
  ) async {
    final result = TransactionCsv.importTransactionsFromCsv(
      csvString: content,
      accounts: state.accounts,
      categories: state.categories,
      existing: state.transactions,
    );

    final notes = <String>[
      if (result.duplicates > 0)
        '${result.duplicates} row(s) are already in the app and were left out.',
      if (result.defaultedAccount > 0)
        '${result.defaultedAccount} row(s) used the first account (name not recognised).',
      if (result.defaultedCategory > 0)
        '${result.defaultedCategory} row(s) used a default category (name not recognised).',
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
      if (notes.isNotEmpty) await _showDetails(context, 'Import notes', notes);
      return;
    }

    if (!context.mounted) return;
    final n = result.transactions.length;
    final ok = await confirmAction(
      context,
      title: 'Import $n transaction${n == 1 ? '' : 's'}?',
      message:
          'They will be added to your accounts and change your balances. '
          '${result.skipped.isEmpty ? '' : '${result.skipped.length} row(s) will be skipped. '}'
          '${result.duplicates == 0 ? '' : '${result.duplicates} duplicate(s) were left out. '}'
          'You can undo right after.',
      confirmLabel: 'Import',
    );
    if (!ok || !context.mounted) return;

    final outcome = await runWithProgress(
      context,
      'Importing…',
      () => state.importTransactions(result.transactions),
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
    showUndoSnackBar(
      messenger,
      'Imported $n transaction${n == 1 ? '' : 's'}.',
      () => state.removeTransactions(outcome.ids),
    );
    if (notes.isNotEmpty) await _showDetails(context, 'Import notes', notes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watchApp();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          _sectionHeader(context, 'Appearance'),
          _AppearanceSelector(
            selected: state.themeMode.material,
            onChanged: (mode) => state.setThemeMode(mode.app),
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
                  subtitle: Text('${state.currency} (${state.currencySymbol})'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => _showCurrencyPicker(context, state),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: const Text('Privacy Mode'),
                  value: state.isPrivacyMode,
                  onChanged: (_) => state.togglePrivacyMode(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.widgets_outlined),
                  title: const Text('Home Screen Widgets'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage(const HomeWidgetsView()),
                ),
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
                  onTap: () => _exportFullBackup(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_download_outlined),
                  title: const Text('Restore From Backup'),
                  onTap: () => _importBackupFile(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: const Text('Export to Spreadsheet'),
                  onTap: () => _exportLedgerCsv(context, state),
                ),
                if (state.canUndoRestore) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: const Text('Undo Last Restore / Reset'),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await confirmDestructive(
                        context,
                        title: 'Undo last restore / reset?',
                        message: 'This replaces your current data with what you had before it.',
                        confirmLabel: 'Undo',
                      );
                      if (!ok) return;
                      final done = await state.undoLastRestore();
                      showNotice(
                        messenger,
                        done ? 'Previous data restored.' : 'Nothing to undo.',
                        kind: done ? NoticeKind.success : NoticeKind.info,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'About & Legal'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage(
                    const LegalDocumentScreen(
                      document: LegalDocuments.privacyPolicy,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms of Service'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage(
                    const LegalDocumentScreen(
                      document: LegalDocuments.termsOfService,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.slideshow_outlined),
                  title: const Text('Replay Intro'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () =>
                      context.pushPage(const OnboardingScreen(replay: true)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, 'Danger Zone'),
          AppCard(
            padding: EdgeInsets.zero,
            borderColor: Colors.red.withAlpha(50),
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                'Reset All Data',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final confirm = await confirmDestructive(
                  context,
                  title: 'Reset everything?',
                  message:
                      'All accounts, transactions, budgets, goals and other records will be cleared. '
                      'A copy is kept so you can undo this right after.',
                  confirmLabel: 'Reset All',
                );
                if (confirm) {
                  await state.resetAll();
                  showUndoSnackBar(
                    messenger,
                    'All data has been reset.',
                    () => state.undoLastRestore(),
                  );
                }
              },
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
