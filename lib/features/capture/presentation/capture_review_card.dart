import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/features/capture/domain/capture_review.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// One captured payment: what will be recorded and what can be done with it.
///
/// Callbacks are null while another action is running.
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.item,
    required this.amountText,
    required this.categoryName,
    required this.accountName,
    required this.expiresSoon,
    required this.otherCurrency,
    required this.allowApp,
    required this.onAllowAppChanged,
    required this.onSave,
    required this.onReview,
    required this.onPickCategory,
    required this.onPickAccount,
    required this.onDismiss,
  });

  final ReviewItem item;
  final String amountText;
  final String? categoryName;
  final String? accountName;
  final bool expiresSoon;
  final bool otherCurrency;

  /// For a new app: whether saving also switches it on.
  final bool allowApp;
  final ValueChanged<bool>? onAllowAppChanged;
  final VoidCallback? onSave;

  /// Opens the full editor.
  final VoidCallback? onReview;
  final VoidCallback? onPickCategory;
  final VoidCallback? onPickAccount;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final expense = item.expense;
    final title = expense.title;
    final app = expense.app;
    final newApp = expense.needsAppApproval;
    final locale = context.activeLanguageTag;
    final when =
        '${DateText.shortDate(expense.time, locale: locale)}, '
        '${DateText.time(context, expense.time, locale: locale)}';
    final notes = [
      if (item.possibleDuplicate) l10n.captureMaybeRecorded,
      if (otherCurrency) l10n.captureOtherCurrency,
      if (expiresSoon) l10n.captureExpiresSoon,
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Wraps the amount under the title when text is large.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(
                      amountText,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('$app · $when', style: theme.textTheme.bodySmall),
                for (final note in notes)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.info_outline,
                            size: 16,
                            color: context.warningColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(note, style: theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Field(
                label: l10n.txFormCategory,
                value: categoryName,
                icon: Icons.category_outlined,
                onPressed: onPickCategory,
              ),
              _Field(
                label: l10n.txFormAccount,
                value: accountName,
                icon: Icons.account_balance_wallet_outlined,
                onPressed: onPickAccount,
              ),
            ],
          ),
          if (newApp) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.captureAllowFuture(app),
                style: theme.textTheme.bodyMedium,
              ),
              subtitle: Text(l10n.captureNewApp),
              value: allowApp,
              onChanged: onAllowAppChanged,
            ),
          ],
          const SizedBox(height: 12),
          // Dismiss sits apart from the actions that keep the payment.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: onDismiss,
                child: Text(
                  l10n.captureDismiss,
                  semanticsLabel: l10n.captureDismissTooltip(title),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Otherwise the main button already opens the editor.
                  if (item.canSave ||
                      item.block == ReviewBlock.missingCategory ||
                      item.block == ReviewBlock.missingAccount)
                    OutlinedButton(
                      onPressed: onReview,
                      child: Text(
                        l10n.actionEdit,
                        semanticsLabel: l10n.captureEditA11y(title),
                      ),
                    ),
                  _primary(context),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _primary(BuildContext context) {
    final l10n = context.l10n;
    final title = item.expense.title;
    final (
      String label,
      String? semantics,
      VoidCallback? action,
    ) = switch (item.block) {
      null => (l10n.actionSave, l10n.captureSaveA11y(title), onSave),
      ReviewBlock.missingCategory => (
        l10n.captureChooseCategory,
        null,
        onPickCategory,
      ),
      ReviewBlock.missingAccount => (
        l10n.captureChooseAccount,
        null,
        onPickAccount,
      ),
      ReviewBlock.needsAmount => (l10n.captureEnterAmount, null, onReview),
      _ => (l10n.captureReviewAction, l10n.captureReviewA11y(title), onReview),
    };
    return FilledButton(
      onPressed: action,
      child: Text(label, semanticsLabel: semantics),
    );
  }
}

/// A tappable value, such as the category the payment will be saved under.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final chosen = value;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        chosen ?? label,
        semanticsLabel: chosen == null ? label : '$label: $chosen',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
