import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/app_logo.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/capture/presentation/capture_view.dart';
import 'package:coinpath/features/home/presentation/widgets/balance_carousel.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:coinpath/l10n/locale_config.dart';

class HomeView extends ConsumerWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeView({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final commands = ref.commands;
    final transactions = ref.watch(transactionsProvider);
    final budgets = ref.watch(budgetsProvider);
    final money = ref.watch(moneyProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final recentTransactions = transactions.take(5).toList();
    final activeBudgets = budgets.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateText.yearMonth(today, locale: tag),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: money.hidden
                ? l10n.homeDisablePrivacy
                : l10n.homeEnablePrivacy,
            icon: Icon(
              money.hidden ? Icons.visibility_off : Icons.visibility,
              color: money.hidden ? context.warningColor : null,
            ),
            onPressed: () => commands.togglePrivacyMode(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CaptureReviewCard(),
            const BalanceCarousel(),
            const SizedBox(height: 8),
            _buildQuickActions(context, ref),
            const SizedBox(height: 24),
            if (activeBudgets.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.homeBudgetHealth,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab?.call(2),
                    child: Text(l10n.homeViewAll),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...activeBudgets.map((b) => _buildBudgetCard(context, ref, b)),
              const SizedBox(height: 20),
            ],
            _buildNetWorthStrip(context, ref),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.homeRecentTransactions,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigateTab?.call(1),
                  child: Text(l10n.homeSeeAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (recentTransactions.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    l10n.homeNoTransactions,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentTransactions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final tx = recentTransactions[index];
                  return TransactionTile(transaction: tx, compact: true);
                },
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final templates = ref.watch(templatesProvider);
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.remove_circle_outline,
            label: l10n.txTypeExpense,
            color: context.expenseColor,
            onTap: () => context.pushPage<void>(
              const AddEditTransactionView(
                initialType: TransactionType.expense,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.add_circle_outline,
            label: l10n.txTypeIncome,
            color: context.incomeColor,
            onTap: () => context.pushPage<void>(
              const AddEditTransactionView(initialType: TransactionType.income),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.swap_horiz,
            label: l10n.txTypeTransfer,
            color: context.transferColor,
            onTap: () => context.pushPage<void>(
              const AddEditTransactionView(
                initialType: TransactionType.transfer,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.flash_on,
            label: l10n.homeQuickTemplate,
            color: context.warningColor,
            onTap: () {
              if (templates.isEmpty) {
                context.pushPage<void>(const TemplatesView());
                return;
              }
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => TemplateSelectorSheet(
                  onSelected: (tmpl) async {
                    final messenger = ScaffoldMessenger.of(context);
                    final result = await commands.logTemplate(tmpl.id);
                    if (result.ok) {
                      showUndoSnackBar(
                        messenger,
                        l10n.homeLoggedTemplate(tmpl.name),
                        () =>
                            commands.deleteTransaction(result.transaction!.id),
                        actionLabel: l10n.actionUndo,
                      );
                    } else {
                      showNotice(
                        messenger,
                        result.error ?? l10n.homeTemplateLogError,
                        kind: NoticeKind.error,
                        actionLabel: l10n.actionFix,
                        onAction: () {
                          if (context.mounted) {
                            showTemplateEditor(context, template: tmpl);
                          }
                        },
                      );
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref, Budget budget) {
    final l10n = context.l10n;
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final status = ref.watch(budgetStatusesProvider)[budget.id]!;
    final spent = status.spent;
    final effectiveLimit = status.limit;
    final progress = status.progress;
    final isOver = status.isOver;
    final isNear = status.isNear;

    Color barColor = theme.colorScheme.primary;
    if (isOver) {
      barColor = context.expenseColor;
    } else if (isNear) {
      barColor = context.warningColor;
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      budget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (budget.rolloverEnabled && status.carriedOver != 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (status.carriedOver > 0
                                      ? context.incomeColor
                                      : context.expenseColor)
                                  .withAlpha(30),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.homeRolloverLabel(
                            money.hidden
                                ? money.format(status.carriedOver)
                                : '${status.carriedOver > 0 ? '+' : ''}${money.format(status.carriedOver)}',
                          ),
                          semanticsLabel: money.hidden
                              ? l10n.homeRolloverHiddenA11y
                              : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: status.carriedOver > 0
                                ? context.incomeColor
                                : context.expenseColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: barColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(
            value: progress,
            color: barColor,
            semanticsLabel: l10n.homeBudgetUsedA11y(budget.name),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.homeSpentLabel(money.format(spent)),
                  semanticsLabel: money.hidden
                      ? l10n.homeSpentHiddenA11y
                      : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodySmall?.color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.homeLimitLabel(money.format(effectiveLimit)),
                  semanticsLabel: money.hidden
                      ? l10n.homeLimitHiddenA11y
                      : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNetWorthStrip(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final netWorth = ref.watch(netWorthProvider);
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withAlpha(35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeEstimatedNetWorth,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        l10n.homeNetWorthFormula,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: CurrencyText(
                  amount: netWorth,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      radius: 18,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(35),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
