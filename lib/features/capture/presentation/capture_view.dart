import 'dart:async';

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

/// Setup of notification capture and the queue of payments to review.
class CaptureView extends ConsumerWidget {
  const CaptureView({super.key});

  Future<void> _turnOn(BuildContext context, WidgetRef ref) async {
    final capture = ref.read(captureProvider.notifier);
    // Play's prominent disclosure: shown before access is requested, and only
    // an explicit button press counts as consent.
    final agreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Read payment notifications?'),
        content: const SingleChildScrollView(
          child: Text(
            'To suggest expenses, Coinpath reads new notifications on this '
            'phone, including while the app is closed, and looks for payments.\n\n'
            '• From apps you switch on, it saves the amount, merchant, app name '
            'and time for you to review.\n'
            '• From a new payment app, it holds only the first payment so you '
            'can review it and choose whether to switch that app on.\n'
            '• Messaging, SMS and email apps are ignored.\n'
            '• Everything stays on this phone. Notification text is never saved '
            'or sent anywhere.\n\n'
            'You can turn this off at any time.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Agree'),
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
    if (await ref.read(captureProvider.notifier).openAccessSettings()) return;
    showNotice(
      messenger,
      'This phone does not offer notification access.',
      kind: NoticeKind.error,
    );
  }

  Future<void> _openAppDetails(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(captureProvider.notifier).openAppDetails()) return;
    showNotice(
      messenger,
      'Could not open app info settings.',
      kind: NoticeKind.error,
    );
  }

  Future<void> _reconnect(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(captureProvider.notifier).reconnect();
    showNotice(
      messenger,
      ok
          ? 'Listener reconnected.'
          : 'Still paused. Turn notification access off and on again.',
      kind: ok ? NoticeKind.success : NoticeKind.info,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capture = ref.watch(captureProvider);
    final notifier = ref.read(captureProvider.notifier);
    final theme = Theme.of(context);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Expense capture')),
      body: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.scrollPadding(),
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                title: const Text('Read payment notifications'),
                subtitle: const Text(
                  'Suggests expenses for you to review. Nothing is added by itself.',
                ),
                value: capture.enabled,
                onChanged: (on) =>
                    on ? _turnOn(context, ref) : notifier.setEnabled(false),
              ),
            ),
            if (capture.enabled && !capture.access) ...[
              const SizedBox(height: 12),
              _WarningCard(
                icon: Icons.notifications_off_outlined,
                message:
                    'Allow notification access to finish. If the switch is '
                    'greyed out, open App info, tap ⋮, then “Allow restricted '
                    'settings”.',
                actionLabel: 'Open settings',
                onAction: () => _openSettings(context, ref),
                onAppInfo: () => _openAppDetails(context, ref),
              ),
            ],
            if (capture.enabled && capture.access && !capture.connected) ...[
              const SizedBox(height: 12),
              _WarningCard(
                icon: Icons.sync_problem_outlined,
                message:
                    'Listener is paused by Android. Tap Reconnect, or set '
                    'Battery to Unrestricted in App info if this keeps happening.',
                actionLabel: 'Reconnect',
                onAction: () => _reconnect(context, ref),
                onAppInfo: () => _openAppDetails(context, ref),
              ),
            ],
            if (capture.pending.isNotEmpty) ...[
              heading('To review (${capture.pending.length})'),
              for (final expense in capture.pending)
                Padding(
                  key: ValueKey(expense.id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PendingTile(expense),
                ),
            ],
            if (capture.enabled) ...[
              heading('Apps to capture from'),
              AppCard(
                padding: EdgeInsets.zero,
                child: capture.apps.isEmpty
                    ? const ListTile(
                        title: Text('No apps yet'),
                        subtitle: Text(
                          'After a bank or e-wallet sends a payment notification, '
                          'its first payment appears in “To review” and the app is '
                          'listed here.',
                        ),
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
            // The warning cards above cover the other states.
            if (capture.enabled && capture.access && capture.connected) ...[
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: const Text('Missing payments?'),
                  subtitle: const Text(
                    'Some phones stop apps in the background. In App info, set '
                    'Battery to Unrestricted. Force stop also pauses capture '
                    'until you open Coinpath again.',
                  ),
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
                child: const Text('App info'),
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
                  'Saved and enabled ${expense.app}.',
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
                    'Saved. ${expense.app} is still off; switch it on below.',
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
    final notifier = ref.read(captureProvider.notifier);
    if (expense.appId.isNotEmpty) {
      await notifier.setAllowed(expense.appId, false);
    } else {
      await notifier.remove([expense.id]);
    }
    showNotice(
      messenger,
      'Ignored ${expense.app}. You can switch it on below anytime.',
      kind: NoticeKind.info,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                '${expense.app}, ${DateText.shortDate(expense.time)}',
                if (expense.needsAppApproval) 'New app',
                if (recorded) 'May already be recorded',
                if (!sameCurrency) 'Other currency: enter the amount yourself',
              ].join('\n'),
            ),
            trailing: IconButton(
              tooltip: 'Dismiss ${expense.title}',
              icon: const Icon(Icons.close),
              onPressed: () => notifier.remove([expense.id]),
            ),
            onTap: () => _openReview(context, ref, sameCurrency),
          ),
          if (expense.needsAppApproval) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    onPressed: () =>
                        _openReview(context, ref, sameCurrency, allowApp: true),
                    child: Text(
                      'Review & allow',
                      semanticsLabel: 'Review and allow ${expense.app}',
                    ),
                  ),
                  TextButton(
                    onPressed: () => _ignoreApp(context, ref),
                    child: Text(
                      'Ignore app',
                      semanticsLabel: 'Ignore app ${expense.app}',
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
          title: Text(
            count == 1 ? '1 payment to review' : '$count payments to review',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.pushPage<void>(const CaptureView()),
        ),
      ),
    );
  }
}
