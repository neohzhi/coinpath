import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/core/widgets/form_sheet.dart';
import 'package:coinpath/features/capture/domain/capture_review.dart';
import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/capture/presentation/capture_actions.dart';
import 'package:coinpath/features/capture/presentation/capture_review_card.dart';
import 'package:coinpath/features/capture/presentation/capture_settings_view.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/capture/state/capture_review_controller.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Matches the native queue: entries are dropped after 30 days or 100 items.
const _expiryWarningAge = Duration(days: 27);
const _queueLimit = 100;

/// The queue of captured payments to review.
class CaptureView extends ConsumerWidget {
  const CaptureView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capture = ref.watch(captureProvider);
    final items = ref.watch(reviewItemsProvider);
    final busy = ref.watch(captureReviewProvider);
    final l10n = context.l10n;
    final ready = [
      for (final i in items)
        if (i.canBulkSave) i,
    ];

    final List<Widget> headerWidgets;
    final bool hasQueueItems = capture.loaded && items.isNotEmpty;
    if (!capture.loaded) {
      headerWidgets = [
        SizedBox(
          height: 240,
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.captureTitle),
          ),
        ),
      ];
    } else if (capture.failed && items.isEmpty) {
      headerWidgets = [
        EmptyState(
          icon: Icons.error_outline,
          title: l10n.captureTitle,
          subtitle: l10n.captureLoadFailed,
          buttonText: l10n.captureRetry,
          onButtonPressed: ref.read(captureProvider.notifier).refresh,
        ),
      ];
    } else if (!capture.enabled && items.isEmpty) {
      headerWidgets = [
        EmptyState(
          icon: Icons.notifications_active_outlined,
          title: l10n.captureToggleTitle,
          subtitle: l10n.captureToggleSubtitle,
          buttonText: l10n.captureTurnOn,
          onButtonPressed: () => turnOnCapture(context, ref),
        ),
      ];
    } else {
      headerWidgets = [
        if (capture.enabled && !capture.access)
          _WarningCard(
            icon: Icons.notifications_off_outlined,
            message: l10n.captureNeedAccessMsg,
            actionLabel: l10n.captureOpenSettings,
            onAction: () => openCaptureAccess(context, ref),
          )
        else if (capture.enabled && !capture.connected)
          _WarningCard(
            icon: Icons.sync_problem_outlined,
            message: l10n.capturePausedMsg,
            actionLabel: l10n.captureReconnect,
            onAction: () => reconnectCapture(context, ref),
          ),
        if (items.length >= _queueLimit)
          _WarningCard(
            icon: Icons.inbox_outlined,
            message: l10n.captureQueueFull,
          ),
        if (items.isEmpty)
          EmptyState(
            icon: Icons.done_all,
            title: l10n.captureAllCaughtUp,
            subtitle: l10n.captureAllCaughtUpBody,
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.captureToReviewHeader(items.length),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (ready.length > 1)
                  FilledButton.tonal(
                    onPressed: busy
                        ? null
                        : () => _saveReady(context, ref, ready),
                    child: Text(l10n.captureSaveReady(ready.length)),
                  ),
              ],
            ),
          ),
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.captureTitle),
        actions: [
          IconButton(
            tooltip: l10n.captureSettingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                context.pushPage<void>(const CaptureSettingsView()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: ref.read(captureProvider.notifier).refresh,
        child: hasQueueItems
            ? ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.scrollPadding(),
                itemCount: headerWidgets.length + items.length,
                itemBuilder: (context, index) {
                  if (index < headerWidgets.length) {
                    return headerWidgets[index];
                  }
                  final item = items[index - headerWidgets.length];
                  return Padding(
                    key: ValueKey(item.expense.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _card(context, ref, item, busy),
                  );
                },
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.scrollPadding(),
                children: headerWidgets,
              ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    WidgetRef ref,
    ReviewItem item,
    bool busy,
  ) {
    final category = ref.watch(categoriesByIdProvider)[item.choice.categoryId];
    final account = ref.watch(accountsByIdProvider)[item.choice.accountId];
    VoidCallback? idle(VoidCallback action) => busy ? null : action;
    final expense = item.expense;
    final allowApp =
        expense.needsAppApproval &&
        !ref.watch(declinedAppsProvider).contains(expense.id);

    return ReviewCard(
      item: item,
      otherCurrency: !item.expense.matchesCurrency(
        ref.watch(moneyProvider).code,
      ),
      amountText: _amountText(ref.watch(moneyProvider), item),
      categoryName: category == null
          ? null
          : localizedCategoryName(category, context.l10n),
      accountName: account == null
          ? null
          : localizedAccountName(account, context.l10n),
      expiresSoon:
          DateTime.now().difference(item.expense.time) >= _expiryWarningAge,
      allowApp: allowApp,
      onAllowAppChanged: busy
          ? null
          : (allow) => ref
                .read(declinedAppsProvider.notifier)
                .setAllowed(expense.id, allow),
      onSave: idle(() => _save(context, ref, item, allowApp: allowApp)),
      onReview: idle(() => _openEditor(context, ref, item, allowApp)),
      onPickCategory: idle(() => _pickCategory(context, ref, item)),
      onPickAccount: idle(() => _pickAccount(context, ref, item)),
      onDismiss: idle(() => _dismiss(context, ref, item.expense)),
    );
  }

  static String _amountText(MoneyFormat money, ReviewItem item) {
    final amount = item.amount;
    if (amount != null) return money.format(amount);
    final expense = item.expense;
    return MoneyFormat(
      code: expense.currency,
      symbol: '${expense.currency} ',
      hidden: money.hidden,
      locale: money.locale,
    ).format(expense.amount);
  }

  static void _notifyUndoable(
    ScaffoldMessengerState messenger,
    String message,
    ReviewUndo undo,
  ) => showUndoSnackBar(messenger, message, () => unawaited(undo()));

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    ReviewItem item, {
    bool allowApp = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final expense = item.expense;
    final undo = await ref.read(captureReviewProvider.notifier).save([
      item,
    ], allowApp: allowApp);
    if (undo == null) return;
    _notifyUndoable(
      messenger,
      allowApp
          ? l10n.captureSavedEnabled(expense.app)
          : expense.needsAppApproval
          ? l10n.captureSavedStillOff(expense.app)
          : l10n.captureSavedOne(expense.title),
      undo,
    );
  }

  Future<void> _saveReady(
    BuildContext context,
    WidgetRef ref,
    List<ReviewItem> ready,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final categories = ref.read(categoriesByIdProvider);
    final accounts = ref.read(accountsByIdProvider);
    final money = ref.read(moneyProvider);
    String line(ReviewItem i) {
      final category = categories[i.choice.categoryId];
      final account = accounts[i.choice.accountId];
      return [
        '${i.expense.title}: ${_amountText(money, i)}',
        if (category != null) localizedCategoryName(category, l10n),
        if (account != null) localizedAccountName(account, l10n),
      ].join(' · ');
    }

    final shown = {for (final i in ready) i.expense.id: line(i)};
    final confirmed = await confirmAction(
      context,
      title: l10n.captureSaveReady(ready.length),
      message: shown.values.join('\n\n'),
      confirmLabel: l10n.actionSave,
    );
    if (!confirmed || !context.mounted) return;
    // Save only what was confirmed, and only if it has not changed since.
    final current = [
      for (final i in ref.read(reviewItemsProvider))
        if (i.canBulkSave && shown[i.expense.id] == line(i)) i,
    ];
    final undo = await ref.read(captureReviewProvider.notifier).save(current);
    if (undo == null) return;
    _notifyUndoable(messenger, l10n.captureSavedMany(current.length), undo);
  }

  Future<void> _dismiss(
    BuildContext context,
    WidgetRef ref,
    CapturedExpense expense,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final undo = await ref
        .read(captureReviewProvider.notifier)
        .dismiss(expense);
    if (undo == null) return;
    _notifyUndoable(
      messenger,
      expense.needsAppApproval
          ? l10n.captureDismissedNewApp(expense.app)
          : l10n.captureDismissed(expense.title),
      undo,
    );
  }

  /// The full editor, filled in with what the card shows.
  void _openEditor(
    BuildContext context,
    WidgetRef ref,
    ReviewItem item,
    bool allowApp,
  ) {
    final capture = ref.read(captureProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final expense = item.expense;
    final allow = allowApp && expense.appId.isNotEmpty;

    Future<void> finish() async {
      await capture.resolve([
        expense.id,
      ], allowAppId: allow ? expense.appId : null);
      if (allow) {
        showNotice(
          messenger,
          l10n.captureSavedEnabled(expense.app),
          kind: NoticeKind.success,
        );
      } else if (expense.needsAppApproval && expense.appId.isNotEmpty) {
        // Saving alone does not allow the app, so say that it is off.
        showNotice(messenger, l10n.captureSavedStillOff(expense.app));
      }
    }

    context.pushPage<void>(
      AddEditTransactionView(
        initialType: TransactionType.expense,
        draft: TransactionDraft(
          title: expense.title,
          amount: item.amount,
          date: expense.time,
          categoryId: item.choice.categoryId,
          accountId: item.choice.accountId,
        ),
        onSaved: () => unawaited(finish()),
      ),
    );
  }

  Future<void> _pickCategory(
    BuildContext context,
    WidgetRef ref,
    ReviewItem item,
  ) async {
    final picks = ref.read(reviewPicksProvider.notifier);
    final l10n = context.l10n;
    final id = await _pick(
      context,
      title: l10n.txFormCategory,
      selected: item.choice.categoryId,
      options: {
        for (final c in ref.read(categoriesProvider))
          if (!c.isIncome) c.id: localizedCategoryName(c, l10n),
      },
    );
    if (id != null) picks.pick(item.expense.id, categoryId: id);
  }

  Future<void> _pickAccount(
    BuildContext context,
    WidgetRef ref,
    ReviewItem item,
  ) async {
    final picks = ref.read(reviewPicksProvider.notifier);
    final l10n = context.l10n;
    final id = await _pick(
      context,
      title: l10n.txFormAccount,
      selected: item.choice.accountId,
      options: {
        for (final a in ref.read(accountsProvider))
          a.id: localizedAccountName(a, l10n),
      },
    );
    if (id != null) picks.pick(item.expense.id, accountId: id);
  }

  Future<String?> _pick(
    BuildContext context, {
    required String title,
    required String? selected,
    required Map<String, String> options,
  }) => showFormSheet<String>(
    context,
    builder: (sheetContext, _) => [
      Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(sheetContext).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 8),
      for (final option in options.entries)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(option.value),
          selected: option.key == selected,
          trailing: option.key == selected ? const Icon(Icons.check) : null,
          onTap: () => Navigator.pop(sheetContext, option.key),
        ),
    ],
  );
}

/// A problem that affects capture, with the button that fixes it if any.
class _WarningCard extends ConsumerWidget {
  const _WarningCard({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = actionLabel;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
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
          if (label != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(onPressed: onAction, child: Text(label)),
                OutlinedButton(
                  onPressed: () => openCaptureAppDetails(context, ref),
                  child: Text(context.l10n.captureAppInfo),
                ),
              ],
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
          trailing: Theme.of(context).platform == TargetPlatform.iOS
              ? const Icon(Icons.arrow_forward_ios, size: 14)
              : const Icon(Icons.chevron_right),
          onTap: () => context.pushPage<void>(const CaptureView()),
        ),
      ),
    );
  }
}
