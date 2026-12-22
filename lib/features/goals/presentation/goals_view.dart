import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/features/goals/presentation/add_edit_goal_view.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/utils/navigation.dart';

class GoalsView extends ConsumerWidget {
  const GoalsView({super.key});

  void _showAddFundsDialog(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    final amountController = MoneyEditingController(decimals: money.decimals);
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Contribute to ${goal.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoneyField(controller: amountController, label: 'Amount to add'),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = amountController.amount ?? 0.0;
              if (amt > 0) {
                commands.addGoalContribution(
                  goal.id,
                  amt,
                  noteController.text.trim(),
                );
                Navigator.pop(ctx);
                showNotice(
                  ScaffoldMessenger.of(context),
                  'Added ${money.format(amt)} to ${goal.name}! 🎉',
                  kind: NoticeKind.success,
                );
              }
            },
            child: const Text('Add Funds'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(todayProvider); // "days left" changes with the date
    final commands = ref.commands;
    final goals = ref.watch(goalsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goals'),
        actions: [
          IconButton(
            tooltip: 'New Goal',
            icon: const Icon(Icons.add),
            onPressed: () {
              context.pushPage(const AddEditGoalView());
            },
          ),
        ],
      ),
      body: goals.isEmpty
          ? EmptyState(
              icon: Icons.flag_outlined,
              title: 'No Savings Goals',
              subtitle: 'Set a target for an emergency fund, travel, or big purchase!',
              buttonText: 'Create Goal',
              onButtonPressed: () {
                context.pushPage(const AddEditGoalView());
              },
            )
          : LongPressReorderList<SavingsGoal>(
              padding: context.scrollPadding(),
              spacing: 14,
              items: goals,
              idOf: (goal) => goal.id,
              onReorder: commands.reorderGoals,
              itemBuilder: (context, goal) {
                final progress = goal.progressPercentage;
                final goalColor = Color(goal.colorValue);
                final daysLeft = goal.targetDate
                    .difference(DateTime.now())
                    .inDays;

                return AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: goalColor.withAlpha(30),
                                child: Icon(
                                  AppIcons.resolve(goal.iconCode),
                                  color: goalColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    goal.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    daysLeft > 0
                                        ? '$daysLeft days left'
                                        : 'Due date passed',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.textTheme.bodySmall?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          IconButton(
                            tooltip: 'Edit goal',
                            icon: const Icon(Icons.more_vert),
                            onPressed: () {
                              context.pushPage(
                                AddEditGoalView(goalToEdit: goal),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Progress Bar
                      AppProgressBar(
                        value: progress,
                        color: goalColor,
                        semanticsLabel: '${goal.name} saved',
                        height: 10,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saved',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                              ),
                              CurrencyText(
                                amount: goal.currentAmount,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: goalColor,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: goalColor,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Target',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                              ),
                              CurrencyText(
                                amount: goal.targetAmount,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Action Button: Add Funds
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Funds'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () =>
                              _showAddFundsDialog(context, ref, goal),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
