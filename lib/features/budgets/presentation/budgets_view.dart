import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/budgets/presentation/add_edit_budget_view.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

class BudgetsView extends ConsumerWidget {
  const BudgetsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final budgetStatuses = ref.watch(budgetStatusesProvider);
    final budgets = ref.watch(budgetsProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgetsTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.budgetsAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: () {
                context.pushPage<void>(const AddEditBudgetView());
              },
            ),
        ],
      ),
      body: budgets.isEmpty
          ? Padding(
              padding: context.scrollPadding(fab: !isCupertino),
              child: EmptyState(
                icon: Icons.pie_chart_outline,
                title: l10n.budgetsEmptyTitle,
                subtitle: l10n.budgetsEmptySubtitle,
                buttonText: l10n.budgetsCreate,
                onButtonPressed: () {
                  context.pushPage<void>(const AddEditBudgetView());
                },
              ),
            )
          : LongPressReorderList<Budget>(
              padding: context.scrollPadding(fab: !isCupertino),
              spacing: 14,
              items: budgets,
              idOf: (budget) => budget.id,
              onReorder: commands.reorderBudgets,
              itemBuilder: (context, budget) {
                final status = budgetStatuses[budget.id]!;
                final displayedSpent = status.effectiveSpent;
                final displayedLimit = status.totalLimit;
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
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      budget.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withAlpha(30),
                                        borderRadius: AppRadii.smBorder,
                                      ),
                                      child: Text(
                                        budget.period.localized(l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    if (isOver || isNear)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: progressColor.withAlpha(
                                            theme.brightness == Brightness.dark
                                                ? 32
                                                : 18,
                                          ),
                                          borderRadius: AppRadii.smBorder,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ExcludeSemantics(
                                              child: Icon(
                                                isOver
                                                    ? Icons
                                                          .warning_amber_rounded
                                                    : Icons.info_outline,
                                                size: 13,
                                                color: progressColor,
                                              ),
                                            ),
                                            const SizedBox(width: 3),
                                            Flexible(
                                              child: Text(
                                                isOver
                                                    ? l10n.budgetStatusOverLimit
                                                    : l10n.budgetStatusNearLimit,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: progressColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                if (budget.rolloverEnabled &&
                                    status.carriedOver != 0) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    status.carriedOver > 0
                                        ? l10n.budgetsCarriedOver(
                                            money.hidden
                                                ? money.format(
                                                    status.carriedOver.abs(),
                                                  )
                                                : '+${money.format(status.carriedOver.abs())}',
                                          )
                                        : l10n.budgetsOverspentLast(
                                            money.format(
                                              status.carriedOver.abs(),
                                            ),
                                          ),
                                    semanticsLabel: money.hidden
                                        ? (status.carriedOver > 0
                                              ? l10n.budgetsCarriedOverHiddenA11y
                                              : l10n.budgetsOverspentLastHiddenA11y)
                                        : null,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: status.carriedOver > 0
                                          ? context.incomeColor
                                          : context.expenseColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${status.percentUsed}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: progressColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
                                l10n.budgetsSpent,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                      AppProgressBar(
                        value: progress,
                        color: progressColor,
                        semanticsLabel: isOver
                            ? '${l10n.homeBudgetUsedA11y(budget.name)}, ${status.percentUsed}%, ${l10n.budgetStatusOverLimit}'
                            : (isNear
                                  ? '${l10n.homeBudgetUsedA11y(budget.name)}, ${status.percentUsed}%, ${l10n.budgetStatusNearLimit}'
                                  : l10n.homeBudgetUsedA11y(budget.name)),
                        semanticsValue: status.percentUsed <= 100
                            ? '${status.percentUsed}%'
                            : null,
                        height: 10,
                      ),
                      const SizedBox(height: 12),
                      if (MediaQuery.textScalerOf(context).scale(1) > 1.35)
                        Column(
                          children: [
                            _metricRow(
                              theme,
                              l10n.budgetsSpent,
                              money.format(displayedSpent),
                              hidden: money.hidden,
                              hiddenLabel: l10n.amountHidden,
                            ),
                            const SizedBox(height: 6),
                            _metricRow(
                              theme,
                              l10n.budgetsRemaining,
                              money.format(remaining),
                              color: remaining >= 0
                                  ? context.incomeColor
                                  : context.expenseColor,
                              hidden: money.hidden,
                              hiddenLabel: l10n.amountHidden,
                            ),
                            const SizedBox(height: 6),
                            _metricRow(
                              theme,
                              l10n.budgetsEffectiveLimit,
                              money.format(displayedLimit),
                              hidden: money.hidden,
                              hiddenLabel: l10n.amountHidden,
                            ),
                          ],
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.budgetsSpent,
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
                                    child: Text(
                                      money.format(displayedSpent),
                                      semanticsLabel: money.hidden
                                          ? l10n.amountHidden
                                          : null,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n.budgetsRemaining,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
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
                                          ? l10n.amountHidden
                                          : null,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: remaining >= 0
                                            ? context.incomeColor
                                            : context.expenseColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    l10n.budgetsEffectiveLimit,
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
                                    child: Text(
                                      money.format(displayedLimit),
                                      semanticsLabel: money.hidden
                                          ? l10n.amountHidden
                                          : null,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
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
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.budgetsNewTooltip,
              child: const Icon(Icons.add),
              onPressed: () {
                context.pushPage<void>(const AddEditBudgetView());
              },
            ),
    );
  }

  Widget _metricRow(
    ThemeData theme,
    String label,
    String value, {
    Color? color,
    required bool hidden,
    required String hiddenLabel,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value,
              semanticsLabel: hidden ? hiddenLabel : null,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
