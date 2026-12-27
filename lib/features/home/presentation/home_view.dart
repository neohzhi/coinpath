import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinpath/features/capture/presentation/capture_view.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/app_logo.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/features/home/presentation/widgets/balance_carousel.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/utils/navigation.dart';

class HomeView extends ConsumerWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeView({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  const Text(
                    'Coinpath',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    DateFormat.yMMMM().format(today),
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
          // Privacy mode: masks every monetary figure
          IconButton(
            tooltip: money.hidden
                ? 'Disable Privacy Mode'
                : 'Enable Privacy Mode',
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CaptureReviewCard(),

            // 1. Total Balance Hero Card
            const BalanceCarousel(),
            const SizedBox(height: 8),

            // 2. Quick Actions Bar
            _buildQuickActions(context, ref),
            const SizedBox(height: 24),

            // 3. Budgets At a Glance
            if (activeBudgets.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Budget Health',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        onNavigateTab?.call(2), // Jump to Budgets tab
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...activeBudgets.map((b) => _buildBudgetCard(context, ref, b)),
              const SizedBox(height: 20),
            ],

            // 4. Net Worth Summary Strip
            _buildNetWorthStrip(context, ref),
            const SizedBox(height: 24),

            // 5. Recent Transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Recent Transactions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      onNavigateTab?.call(1), // Jump to Transactions tab
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (recentTransactions.isEmpty)
              const AppCard(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No transactions yet. Use the quick actions above to log one!',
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
    final commands = ref.commands;
    final templates = ref.watch(templatesProvider);
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.remove_circle_outline,
            label: 'Expense',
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
            label: 'Income',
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
            label: 'Transfer',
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
            label: 'Template',
            color: context.warningColor,
            onTap: () {
              if (templates.isEmpty) {
                // Nothing to pick: go straight to where one can be created.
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
                        'Logged "${tmpl.name}"',
                        () =>
                            commands.deleteTransaction(result.transaction!.id),
                      );
                    } else {
                      showNotice(
                        messenger,
                        result.error ?? 'Could not log this template.',
                        kind: NoticeKind.error,
                        actionLabel: 'Fix',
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
                          money.hidden
                              ? 'Rollover: ${money.format(status.carriedOver)}'
                              : 'Rollover: ${status.carriedOver > 0 ? '+' : ''}${money.format(status.carriedOver)}',
                          semanticsLabel: money.hidden
                              ? 'Rollover: amount hidden'
                              : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: status.carriedOver > 0
                                ? context.incomeColor
                                : context.expenseColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(fontWeight: FontWeight.bold, color: barColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(
            value: progress,
            color: barColor,
            semanticsLabel: '${budget.name} budget used',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Spent: ${money.format(spent)}',
                  semanticsLabel: money.hidden ? 'Spent: amount hidden' : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Limit: ${money.format(effectiveLimit)}',
                  semanticsLabel: money.hidden ? 'Limit: amount hidden' : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
                      const Text(
                        'Estimated Net Worth',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Assets + Balance - Debts',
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
                alignment: Alignment.centerRight,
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
