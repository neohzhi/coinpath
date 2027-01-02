import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/theme_mode_x.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/capture/presentation/capture_view.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/settings/presentation/about_legal_screen.dart';
import 'package:coinpath/features/settings/presentation/csv_import_sheet.dart';
import 'package:coinpath/features/settings/presentation/language_settings_page.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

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

  static const List<(String, String)> _currencies = [
    ('USD', '\$'),
    ('EUR', '€'),
    ('GBP', '£'),
    ('INR', '₹'),
    ('JPY', '¥'),
    ('CAD', 'CA\$'),
    ('AUD', 'AU\$'),
    ('SGD', 'SG\$'),
    ('MYR', 'RM'),
    ('IDR', 'Rp'),
    ('BRL', 'R\$'),
  ];

  Widget _chevron(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS
      ? const Icon(Icons.arrow_forward_ios, size: 14)
      : const Icon(Icons.chevron_right);

  void _showCurrencyPicker(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final l10n = ctx.l10n;
        final theme = Theme.of(ctx);
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.settingsPrimaryCurrency,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 16),
                  itemCount: _currencies.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final (code, symbol) = _currencies[index];
                    final isSelected = money.code == code;
                    return ListTile(
                      title: Text(
                        '${localizedCurrencyName(code, l10n)} ($code)',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            symbol,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.check,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                      selected: isSelected,
                      onTap: () {
                        commands.setCurrency(code, symbol);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportFullBackup(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final commands = ref.commands;
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final String content;
    try {
      content = await runWithProgress(
        context,
        l10n.settingsPreparingBackup,
        commands.exportBackupAsync,
      );
    } catch (e, st) {
      developer.log(
        'Coinpath: backup export failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      showNotice(messenger, l10n.settingsBackupFailed, kind: NoticeKind.error);
      return;
    }
    if (!context.mounted) return;
    await FileShareService.exportTextFile(
      context,
      title: l10n.settingsBackupShareTitle,
      fileName: 'Coinpath_Backup_$date.json',
      content: content,
      mimeType: 'application/json',
    );
  }

  Future<void> _exportLedgerCsv(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final transactions = ref.read(transactionsProvider);
    final String csv;
    try {
      csv = await runWithProgress(
        context,
        l10n.settingsPreparingCsv,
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
      showNotice(messenger, l10n.settingsCsvFailed, kind: NoticeKind.error);
      return;
    }
    if (!context.mounted) return;
    await FileShareService.exportTextFile(
      context,
      title: l10n.settingsCsvShareTitle,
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
      builder: (ctx) {
        final l10n = ctx.l10n;
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Text(
              '${shown.join('\n')}${extra > 0 ? '\n${l10n.settingsAndMore(extra)}' : ''}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.actionOk),
            ),
          ],
        );
      },
    );
  }

  static const _maxImportBytes = 30 * 1024 * 1024;

  void _showTooLarge(BuildContext context, ScaffoldMessengerState messenger) =>
      showNotice(
        messenger,
        context.l10n.settingsFileTooLarge,
        kind: NoticeKind.error,
      );

  Future<void> _importBackupFile(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
      );
      if (pickedFiles.isEmpty) return;

      final file = pickedFiles.first;
      final ext = file.extension?.toLowerCase();
      if (ext != 'json' && ext != 'csv') {
        showNotice(
          messenger,
          l10n.settingsInvalidFileExt,
          kind: NoticeKind.error,
        );
        return;
      }

      if ((await file.length() ?? 0) > _maxImportBytes) {
        if (context.mounted) _showTooLarge(context, messenger);
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxImportBytes) {
        if (context.mounted) _showTooLarge(context, messenger);
        return;
      }
      if (!context.mounted) return;
      final String content;
      try {
        content = await runWithProgress(
          context,
          l10n.settingsReadingFile,
          () => Isolate.run(
            () => utf8.decode(bytes, allowMalformed: ext == 'csv'),
          ),
        );
      } on FormatException {
        showNotice(messenger, l10n.settingsCorruptUtf8, kind: NoticeKind.error);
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
      showNotice(messenger, l10n.settingsImportFailed, kind: NoticeKind.error);
    }
  }

  Future<void> _restoreBackup(
    BuildContext context,
    ScaffoldMessengerState messenger,
    WidgetRef ref,
    String content,
  ) async {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final commands = ref.commands;
    final prep = await runWithProgress(
      context,
      l10n.settingsCheckingBackup,
      () => commands.prepareRestore(content),
    );
    final preview = prep.preview;
    if (preview == null) {
      showNotice(
        messenger,
        l10n.settingsRestoreFailed(prep.error ?? ''),
        kind: NoticeKind.error,
      );
      return;
    }
    if (!context.mounted) return;
    final ok = await confirmDestructive(
      context,
      title: l10n.settingsReplaceAllTitle,
      message: preview.summaryLocalized(l10n, tag),
      confirmLabel: l10n.settingsRestoreConfirm,
    );
    if (!ok || !context.mounted) return;

    final warnings = <BackupWarning>[];
    final error = await runWithProgress(
      context,
      l10n.settingsRestoring,
      () => commands.applyRestore(preview, warningsOut: warnings),
    );
    if (!context.mounted) return;
    if (error != null) {
      showNotice(
        messenger,
        l10n.settingsRestoreFailed(error),
        kind: NoticeKind.error,
      );
      return;
    }
    showNotice(
      messenger,
      l10n.settingsRestoreSuccess,
      kind: NoticeKind.success,
    );
    if (warnings.isNotEmpty) {
      await _showDetails(
        context,
        l10n.settingsRestoredWithNotes,
        warnings.map((w) => localizedBackupWarning(w, l10n)).toList(),
      );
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

  Future<void> _importCsv(
    BuildContext context,
    ScaffoldMessengerState messenger,
    WidgetRef ref,
    String content,
  ) async {
    final l10n = context.l10n;
    final commands = ref.commands;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final transactions = ref.read(transactionsProvider);
    final result = await runWithProgress(
      context,
      l10n.settingsReadingCsv,
      () => _parseCsvInIsolate(
        csvString: content,
        accounts: accounts,
        categories: categories,
        existing: transactions,
      ),
    );
    if (!context.mounted) return;

    final notes = <String>[
      if (result.duplicates > 0) l10n.settingsCsvDupes(result.duplicates),
      if (result.defaultedAccount > 0)
        l10n.settingsCsvDefaultAccount(result.defaultedAccount),
      if (result.defaultedCategory > 0)
        l10n.settingsCsvDefaultCategory(result.defaultedCategory),
      if (result.defaultedDate > 0)
        l10n.settingsCsvDefaultDate(result.defaultedDate),
      if (result.signInferred > 0)
        l10n.settingsCsvSignInferred(result.signInferred),
      if (result.signInferenceUnavailable) l10n.settingsCsvSignUnavailable,
      ...result.skipped.map((issue) => localizedCsvIssue(issue, l10n)),
    ];

    if (result.transactions.isEmpty) {
      showNotice(
        messenger,
        result.duplicates > 0
            ? l10n.settingsCsvNothingNew
            : l10n.settingsCsvEmpty,
        kind: NoticeKind.info,
      );
      if (notes.isNotEmpty && context.mounted) {
        await _showDetails(context, l10n.settingsImportNotes, notes);
      }
      return;
    }

    final n = result.transactions.length;
    final ok = await showCsvImportPreview(context, result);
    if (!ok || !context.mounted) return;

    final outcome = await runWithProgress(
      context,
      l10n.settingsImporting,
      () => commands.importTransactions(result.transactions),
    );
    if (!context.mounted) return;
    if (!outcome.saved) {
      showNotice(
        messenger,
        l10n.settingsImportSaveFailed,
        kind: NoticeKind.error,
      );
      return;
    }
    if (notes.isNotEmpty) {
      await _showDetails(context, l10n.settingsImportNotes, notes);
    }
    showUndoSnackBar(
      messenger,
      l10n.settingsImportedCount(n),
      () => commands.removeTransactions(outcome.ids),
      actionLabel: l10n.actionUndo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final money = ref.watch(moneyProvider);
    final themeMode = ref.watch(themeModeProvider);
    final canUndoRestore = ref.watch(canUndoRestoreProvider);
    final localeState = ref.watch(localeControllerProvider);
    final languageSubtitle = localeState.isSystemDefault
        ? l10n.settingsLanguageRowSubtitleSystem(
            nativeEndonymFor(localeState.systemResolvedLocale),
          )
        : nativeEndonymFor(localeState.overrideLocale!);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          _sectionHeader(context, l10n.settingsSectionAppearance),
          _AppearanceSelector(
            selected: themeMode.material,
            onChanged: (mode) => commands.setThemeMode(mode.app),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, l10n.settingsSectionPreferences),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: Text(l10n.languageSettingsTitle),
                  subtitle: Text(
                    languageSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _chevron(context),
                  onTap: () =>
                      context.pushPage<void>(const LanguageSettingsPage()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: Text(l10n.settingsPrimaryCurrency),
                  subtitle: Text('${money.code} (${money.symbol})'),
                  trailing: _chevron(context),
                  onTap: () => _showCurrencyPicker(context, ref),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: Text(l10n.settingsPrivacyMode),
                  value: money.hidden,
                  onChanged: (_) => commands.togglePrivacyMode(),
                ),
                if (ref.watch(captureProvider.select((s) => s.supported))) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(l10n.settingsExpenseCapture),
                    subtitle: Text(l10n.settingsExpenseCaptureSub),
                    trailing: _chevron(context),
                    onTap: () => context.pushPage<void>(const CaptureView()),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, l10n.settingsSectionBackup),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: Text(l10n.settingsBackupData),
                  subtitle: Text(l10n.settingsBackupDataSub),
                  onTap: _busy
                      ? null
                      : () =>
                            _runGuarded(() => _exportFullBackup(context, ref)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_download_outlined),
                  title: Text(l10n.settingsRestoreData),
                  subtitle: Text(l10n.settingsRestoreDataSub),
                  onTap: _busy
                      ? null
                      : () =>
                            _runGuarded(() => _importBackupFile(context, ref)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(l10n.settingsExportCsv),
                  subtitle: Text(l10n.settingsExportCsvSub),
                  onTap: _busy
                      ? null
                      : () => _runGuarded(() => _exportLedgerCsv(context, ref)),
                ),
                if (canUndoRestore) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: Text(l10n.settingsUndoRestore),
                    onTap: _busy
                        ? null
                        : () => _runGuarded(() async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await confirmDestructive(
                              context,
                              title: l10n.settingsUndoRestoreTitle,
                              message: l10n.settingsUndoRestoreMessage,
                              confirmLabel: l10n.actionUndo,
                            );
                            if (!ok || !context.mounted) return;
                            final done = await runWithProgress(
                              context,
                              l10n.settingsRestoringPrev,
                              commands.undoLastRestore,
                            );
                            showNotice(
                              messenger,
                              done
                                  ? l10n.settingsPrevRestored
                                  : l10n.settingsNothingToUndo,
                              kind: done ? NoticeKind.success : NoticeKind.info,
                            );
                          }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, l10n.settingsSectionAbout),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.settingsAboutLegal),
              trailing: _chevron(context),
              onTap: () => context.pushPage<void>(const AboutLegalScreen()),
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(context, l10n.settingsSectionDanger),
          AppCard(
            padding: EdgeInsets.zero,
            borderColor: context.expenseColor.withAlpha(50),
            child: ListTile(
              leading: Icon(Icons.delete_forever, color: context.expenseColor),
              title: Text(
                l10n.settingsResetAll,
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
                        title: l10n.settingsResetTitle,
                        message: l10n.settingsResetMessage,
                        confirmLabel: l10n.settingsResetConfirm,
                      );
                      if (!confirm || !context.mounted) return;
                      final ok = await runWithProgress(
                        context,
                        l10n.settingsResetting,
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
                          l10n.settingsResetFailed,
                          kind: NoticeKind.error,
                        );
                        return;
                      }
                      showUndoSnackBar(messenger, l10n.settingsResetDone, () {
                        Future<void> runUndo() async {
                          final done = mounted
                              ? await runWithProgress(
                                  context,
                                  l10n.settingsRestoringPrev,
                                  commands.undoLastRestore,
                                )
                              : await commands.undoLastRestore();
                          showNotice(
                            messenger,
                            done
                                ? l10n.settingsPrevRestored
                                : l10n.settingsNothingToUndo,
                            kind: done ? NoticeKind.success : NoticeKind.info,
                          );
                        }

                        if (mounted) {
                          _runGuarded(runUndo);
                        } else {
                          runUndo();
                        }
                      }, actionLabel: l10n.actionUndo);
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
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      ),
    );
  }
}

class _AppearanceSelector extends StatelessWidget {
  const _AppearanceSelector({required this.selected, required this.onChanged});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(ThemeMode, String, IconData)>[
      (
        ThemeMode.system,
        l10n.settingsThemeSystem,
        Icons.brightness_auto_outlined,
      ),
      (ThemeMode.light, l10n.settingsThemeLight, Icons.light_mode_outlined),
      (ThemeMode.dark, l10n.settingsThemeDark, Icons.dark_mode_outlined),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final showIcons = scale <= 1.3;
    final stacked = scale > 1.8;
    final animate = !MediaQuery.disableAnimationsOf(context);

    final segments = [
      for (final (mode, label, icon) in options)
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
      label: l10n.settingsSectionAppearance,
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
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 10,
              ),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
