import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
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
            '• From other apps, it keeps only the name of an app that sends '
            'payment notifications, so you can choose it.\n'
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
      body: ListView(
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
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Allow notification access to finish. If the switch is greyed '
                    'out, open this app’s info screen, tap ⋮, then “Allow '
                    'restricted settings”.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _openSettings(context, ref),
                    child: const Text('Open settings'),
                  ),
                ],
              ),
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
                        'A bank or e-wallet appears here after it sends a payment '
                        'notification. Switch it on to capture its later payments.',
                      ),
                    )
                  : Column(
                      children: [
                        for (final app in capture.apps)
                          SwitchListTile(
                            title: Text(app.name),
                            value: app.allowed,
                            onChanged: (on) => notifier.setAllowed(app.id, on),
                          ),
                      ],
                    ),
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
        ],
      ),
    );
  }
}

class _PendingTile extends ConsumerWidget {
  const _PendingTile(this.expense);

  final CapturedExpense expense;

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
      child: ListTile(
        title: Text('${expense.title} · $amount'),
        subtitle: Text(
          [
            '${expense.app}, ${DateText.shortDate(expense.time)}',
            if (recorded) 'May already be recorded',
            if (!sameCurrency) 'Other currency: enter the amount yourself',
          ].join('\n'),
        ),
        trailing: IconButton(
          tooltip: 'Dismiss ${expense.title}',
          icon: const Icon(Icons.close),
          onPressed: () => notifier.remove([expense.id]),
        ),
        onTap: () => context.pushPage(
          AddEditTransactionView(
            initialType: TransactionType.expense,
            draft: TransactionDraft(
              title: expense.title,
              amount: sameCurrency ? expense.amount : null,
              date: expense.time,
            ),
            onSaved: () => notifier.remove([expense.id]),
          ),
        ),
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
          onTap: () => context.pushPage(const CaptureView()),
        ),
      ),
    );
  }
}
