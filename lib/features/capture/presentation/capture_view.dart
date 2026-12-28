import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Setup of notification capture and the queue of payments to review.
class CaptureView extends ConsumerWidget {
  const CaptureView({super.key});

  Future<void> _turnOn(BuildContext context, WidgetRef ref) async {
    final capture = ref.read(captureProvider.notifier);
    final l10n = context.l10n;
    // Play's prominent disclosure: shown before access is requested, and only
    // an explicit button press counts as consent.
    final agreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.captureDisclosureTitle),
        content: SingleChildScrollView(child: Text(l10n.captureDisclosureBody)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.captureNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.captureAgree),
          ),
        ],
      ),
    );
    if (agreed != true) return;
    await capture.setEnabled(true);
    if (context.mounted && !ref.read(captureProvider).access) {
      await _openSettings(context, ref);
    }
  }

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (await ref.read(captureProvider.notifier).openAccessSettings()) return;
    showNotice(messenger, l10n.captureNoAccessSettings, kind: NoticeKind.error);
  }

  Future<void> _openAppDetails(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (await ref.read(captureProvider.notifier).openAppDetails()) return;
    showNotice(messenger, l10n.captureNoAppInfo, kind: NoticeKind.error);
  }

  Future<void> _reconnect(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final ok = await ref.read(captureProvider.notifier).reconnect();
    showNotice(
      messenger,
      ok ? l10n.captureReconnected : l10n.captureStillPaused,
      kind: ok ? NoticeKind.success : NoticeKind.info,
    );
  }

  /// TEMPORARY diagnostic: remove once the Samsung capture bug is found.
  Future<void> _showDiagnostics(BuildContext context) async {
    const channel = MethodChannel('com.coinpath.app/capture');
    final log = await channel.invokeMethod<String>('diagnostics') ?? '';
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Capture log'),
        content: SingleChildScrollView(
          child: SelectableText(log.isEmpty ? 'Nothing recorded yet.' : log),
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: log)),
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capture = ref.watch(captureProvider);
    final notifier = ref.read(captureProvider.notifier);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    Widget heading(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 24, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.captureTitle)),
      body: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.scrollPadding(),
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                title: Text(l10n.captureToggleTitle),
                subtitle: Text(l10n.captureToggleSubtitle),
                value: capture.enabled,
                onChanged: (on) =>
                    on ? _turnOn(context, ref) : notifier.setEnabled(false),
              ),
            ),
            if (capture.enabled && !capture.access) ...[
              const SizedBox(height: 12),
              _WarningCard(
                icon: Icons.notifications_off_outlined,
                message: l10n.captureNeedAccessMsg,
                actionLabel: l10n.captureOpenSettings,
                onAction: () => _openSettings(context, ref),
                onAppInfo: () => _openAppDetails(context, ref),
              ),
            ],
            if (capture.enabled && capture.access && !capture.connected) ...[
              const SizedBox(height: 12),
              _WarningCard(
                icon: Icons.sync_problem_outlined,
                message: l10n.capturePausedMsg,
                actionLabel: l10n.captureReconnect,
                onAction: () => _reconnect(context, ref),
                onAppInfo: () => _openAppDetails(context, ref),
              ),
            ],
            if (capture.pending.isNotEmpty) ...[
              heading(l10n.captureToReviewHeader(capture.pending.length)),
              for (final expense in capture.pending)
                Padding(
                  key: ValueKey(expense.id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PendingTile(expense),
                ),
            ],
            if (capture.enabled) ...[
              heading(l10n.captureAppsHeader),
              AppCard(
                padding: EdgeInsets.zero,
                child: capture.apps.isEmpty
                    ? ListTile(
                        title: Text(l10n.captureNoAppsTitle),
                        subtitle: Text(l10n.captureNoAppsSubtitle),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < capture.apps.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            SwitchListTile(
                              title: Text(capture.apps[i].name),
                              value: capture.apps[i].allowed,
                              onChanged: (on) =>
                                  notifier.setAllowed(capture.apps[i].id, on),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
            if (capture.enabled)
              TextButton(
                onPressed: () => _showDiagnostics(context),
                child: const Text('Show capture log'),
              ),
            // The warning cards above cover the other states.
            if (capture.enabled && capture.access && capture.connected) ...[
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: Text(l10n.captureMissingTitle),
                  subtitle: Text(l10n.captureMissingSubtitle),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openAppDetails(context, ref),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A problem that stops capture, with the button that fixes it.
class _WarningCard extends StatelessWidget {
  const _WarningCard({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.onAppInfo,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback onAppInfo;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: context.warningColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(icon, color: context.warningColor)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(onPressed: onAction, child: Text(actionLabel)),
              OutlinedButton(
                onPressed: onAppInfo,
                child: Text(context.l10n.captureAppInfo),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PendingTile extends ConsumerWidget {
  const _PendingTile(this.expense);

  final CapturedExpense expense;

  /// Saving records the payment. Only [allowApp] also switches its app on.
  void _openReview(
    BuildContext context,
    WidgetRef ref,
    bool sameCurrency, {
    bool allowApp = false,
  }) {
    final notifier = ref.read(captureProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    context.pushPage<void>(
      AddEditTransactionView(
        initialType: TransactionType.expense,
        draft: TransactionDraft(
          title: expense.title,
          amount: sameCurrency ? expense.amount : null,
          date: expense.time,
        ),
        onSaved: () {
          if (allowApp && expense.appId.isNotEmpty) {
            unawaited(
              notifier.approveAppAndRemove(expense.id, expense.appId).then((_) {
                showNotice(
                  messenger,
                  l10n.captureSavedEnabled(expense.app),
                  kind: NoticeKind.success,
                );
              }),
            );
          } else {
            unawaited(
              notifier.remove([expense.id]).then((_) {
                // Saving alone does not allow the app, so say that it is off.
                if (expense.needsAppApproval && expense.appId.isNotEmpty) {
                  showNotice(
                    messenger,
                    l10n.captureSavedStillOff(expense.app),
                    kind: NoticeKind.info,
                  );
                }
              }),
            );
          }
        },
      ),
    );
  }

  Future<void> _ignoreApp(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final notifier = ref.read(captureProvider.notifier);
    if (expense.appId.isNotEmpty) {
      await notifier.setAllowed(expense.appId, false);
    } else {
      await notifier.remove([expense.id]);
    }
    showNotice(
      messenger,
      l10n.captureIgnoredApp(expense.app),
      kind: NoticeKind.info,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyProvider);
    final sameCurrency = expense.matchesCurrency(money.code);
    final recorded =
        sameCurrency && expense.looksRecorded(ref.watch(transactionsProvider));
    final amount = sameCurrency
        ? money.format(expense.amount)
        : money.hidden
        ? '${expense.currency} ••••'
        : '${expense.currency} ${expense.amount.toStringAsFixed(2)}';
    final notifier = ref.read(captureProvider.notifier);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text('${expense.title} · $amount'),
            subtitle: Text(
              [
                '${expense.app}, ${DateText.shortDate(expense.time, locale: context.activeLanguageTag)}',
                if (expense.needsAppApproval) l10n.captureNewApp,
                if (recorded) l10n.captureMaybeRecorded,
                if (!sameCurrency) l10n.captureOtherCurrency,
              ].join('\n'),
            ),
            trailing: IconButton(
              tooltip: l10n.captureDismissTooltip(expense.title),
              icon: const Icon(Icons.close),
              onPressed: () => notifier.remove([expense.id]),
            ),
            onTap: () => _openReview(context, ref, sameCurrency),
          ),
          if (expense.needsAppApproval) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    onPressed: () =>
                        _openReview(context, ref, sameCurrency, allowApp: true),
                    child: Text(
                      l10n.captureReviewAndAllow,
                      semanticsLabel: l10n.captureReviewAndAllowA11y(
                        expense.app,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _ignoreApp(context, ref),
                    child: Text(
                      l10n.captureIgnoreApp,
                      semanticsLabel: l10n.captureIgnoreAppA11y(expense.app),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Home screen prompt, shown only while something is waiting.
class CaptureReviewCard extends ConsumerWidget {
  const CaptureReviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(captureProvider.select((s) => s.pending.length));
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: Text(context.l10n.captureReviewCount(count)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.pushPage<void>(const CaptureView()),
        ),
      ),
    );
  }
}
