import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/features/budgets/presentation/add_edit_budget_view.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/utils/navigation.dart';

class BudgetsView extends ConsumerWidget {
  const BudgetsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final budgetStatuses = ref.watch(budgetStatusesProvider);
    final budgets = ref.watch(budgetsProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            tooltip: 'Add Budget',
            icon: const Icon(Icons.add),
            onPressed: () {
              context.pushPage<void>(const AddEditBudgetView());
            },
          ),
        ],
      ),
      body: budgets.isEmpty
          ? EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No Budgets Configured',
              subtitle: 'Create a budget to stay disciplined and track spending with rollover.',
              buttonText: 'Create Budget',
              onButtonPressed: () {
                context.pushPage<void>(const AddEditBudgetView());
              },
            )
          : LongPressReorderList<Budget>(
              padding: context.scrollPadding(fab: true),
              spacing: 14,
              items: budgets,
              idOf: (budget) => budget.id,
              onReorder: commands.reorderBudgets,
              itemBuilder: (context, budget) {
                final status = budgetStatuses[budget.id]!;
                final spent = status.spent;
                final effectiveLimit = status.limit;
                final remaining = status.remaining;
                final progress = status.progress;
                final isOver = status.isOver;
                final isNear = status.isNear;

                Color progressColor = theme.colorScheme.primary;
                if (isOver) {
                  progressColor = context.expenseColor;
                } else if (isNear) {
                  progressColor = context.warningColor;
                }

                return AppCard(
                  onTap: () {
                    context.pushPage<void>(
                      AddEditBudgetView(budgetToEdit: budget),
                    );
                  },
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        budget.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withAlpha(30),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        budget.period.displayName,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (budget.rolloverEnabled &&
                                    status.carriedOver != 0) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    money.hidden
                                        ? (status.carriedOver > 0
                                              ? 'Carried over: ${money.format(status.carriedOver.abs())}'
                                              : 'Overspent last period: ${money.format(status.carriedOver.abs())}')
                                        : '${status.carriedOver > 0 ? 'Carried over: +' : 'Overspent last period: '}${money.format(status.carriedOver.abs())}',
                                    semanticsLabel: money.hidden
                                        ? (status.carriedOver > 0
                                              ? 'Carried over: amount hidden'
                                              : 'Overspent last period: amount hidden')
                                        : null,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: status.carriedOver > 0
                                          ? context.incomeColor
                                          : context.expenseColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: progressColor,
                                ),
                              ),
                              Text(
                                isOver ? 'Over budget' : 'Spent',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Progress Bar
                      AppProgressBar(
                        value: progress,
                        color: progressColor,
                        semanticsLabel: '${budget.name} budget used',
                        height: 10,
                      ),
                      const SizedBox(height: 12),

                      // Numbers row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Spent',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    money.format(spent),
                                    semanticsLabel: money.hidden
                                        ? 'Amount hidden'
                                        : null,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Remaining',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    money.format(remaining),
                                    semanticsLabel: money.hidden
                                        ? 'Amount hidden'
                                        : null,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: remaining >= 0
                                          ? context.incomeColor
                                          : context.expenseColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Effective Limit',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    money.format(effectiveLimit),
                                    semanticsLabel: money.hidden
                                        ? 'Amount hidden'
                                        : null,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'New Budget',
        child: const Icon(Icons.add),
        onPressed: () {
          context.pushPage<void>(const AddEditBudgetView());
        },
      ),
    );
  }
}
