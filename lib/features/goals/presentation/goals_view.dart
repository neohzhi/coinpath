import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/features/goals/presentation/add_edit_goal_view.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/l10n/locale_config.dart';

class GoalsView extends ConsumerWidget {
  const GoalsView({super.key});

  void _showAddFundsDialog(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => _AddFundsDialog(goal: goal, messenger: messenger),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final commands = ref.commands;
    final goals = ref.watch(goalsProvider);
    final theme = Theme.of(context);
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.goalsTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.goalsNewTooltip,
              icon: const Icon(Icons.add),
              onPressed: () {
                context.pushPage<void>(const AddEditGoalView());
              },
            ),
        ],
      ),
      body: goals.isEmpty
          ? Padding(
              padding: context.scrollPadding(fab: !isCupertino),
              child: EmptyState(
                icon: Icons.flag_outlined,
                title: l10n.goalsEmptyTitle,
                subtitle: l10n.goalsEmptySubtitle,
                buttonText: l10n.goalsCreate,
                onButtonPressed: () {
                  context.pushPage<void>(const AddEditGoalView());
                },
              ),
            )
          : LongPressReorderList<SavingsGoal>(
              padding: context.scrollPadding(fab: !isCupertino),
              spacing: 14,
              items: goals,
              idOf: (goal) => goal.id,
              onReorder: commands.reorderGoals,
              itemBuilder: (context, goal) {
                final isDark = theme.brightness == Brightness.dark;
                final progress = goal.progressPercentage;
                final goalColor = Color(goal.colorValue);
                final goalTextColor = AppColors.textOnSurface(
                  goalColor,
                  isDark: isDark,
                );
                final daysLeft = goal.daysLeftFrom(today);
                final dueText = daysLeft >= 0
                    ? l10n.goalsDaysLeft(daysLeft)
                    : l10n.goalsPastDue;

                return AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: goalColor.withAlpha(35),
                                  child: Icon(
                                    AppIcons.resolve(goal.iconCode),
                                    color: AppColors.iconOnTint(
                                      goalColor,
                                      isDark:
                                          Theme.of(context).brightness ==
                                          Brightness.dark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        goal.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        dueText,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color:
                                              theme.textTheme.bodySmall?.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.goalsEditTooltip,
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () {
                              context.pushPage<void>(
                                AddEditGoalView(goalToEdit: goal),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppProgressBar(
                        value: progress,
                        color: goalColor,
                        semanticsLabel: l10n.goalsSavedA11y(goal.name),
                        height: 10,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.goalsSavedLabel,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: CurrencyText(
                                    amount: goal.currentAmount,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: goalTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${(progress * 100).toInt()}%',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: goalTextColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  l10n.goalsTargetLabel,
                                  textAlign: TextAlign.end,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: CurrencyText(
                                    amount: goal.targetAmount,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.goalsAddFunds),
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
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.goalsNewTooltip,
              child: const Icon(Icons.add),
              onPressed: () {
                context.pushPage<void>(const AddEditGoalView());
              },
            ),
    );
  }
}

class _AddFundsDialog extends ConsumerStatefulWidget {
  const _AddFundsDialog({required this.goal, required this.messenger});

  final SavingsGoal goal;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_AddFundsDialog> createState() => _AddFundsDialogState();
}

class _AddFundsDialogState extends ConsumerState<_AddFundsDialog> {
  late final MoneyEditingController _amountController;
  late final TextEditingController _noteController;
  String? _amountError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amountController = MoneyEditingController(
      decimals: ref.read(moneyProvider).decimals,
    );
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final amt = _amountController.amount ?? 0.0;
    if (amt <= 0) {
      setState(() => _amountError = l10n.errAmountGtZero);
      return;
    }
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    setState(() => _saving = true);
    try {
      final saved = await commands.addGoalContribution(
        widget.goal.id,
        amt,
        _noteController.text.trim(),
      );
      if (!saved) return;
      if (mounted) Navigator.pop(context);
      showNotice(
        widget.messenger,
        l10n.goalsAddedFunds(money.format(amt), widget.goal.name),
        kind: NoticeKind.success,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.goalsContributeTitle(widget.goal.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoneyField(
            controller: _amountController,
            label: l10n.goalsAmountToAdd,
            errorText: _amountError,
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(labelText: l10n.goalsNoteOptional),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.goalsAddFunds),
        ),
      ],
    );
  }
}
