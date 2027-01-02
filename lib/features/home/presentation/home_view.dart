import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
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
    final accounts = ref.watch(accountsProvider);
    final assets = ref.watch(assetsProvider);
    final loans = ref.watch(loansProvider);
    final transactions = ref.watch(transactionsProvider);
    final budgets = ref.watch(budgetsProvider);
    final money = ref.watch(moneyProvider);
    final today = ref.watch(todayProvider);
    final showNetWorthStrip =
        accounts.length > 1 ||
        assets.isNotEmpty ||
        loans.any((l) => !l.isSettled);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaler = MediaQuery.textScalerOf(context);
    final toolbarHeight = math.max(
      kToolbarHeight,
      scaler.scale(18) * 1.35 + scaler.scale(12) * 1.35 + 16,
    );

    final recentTransactions = transactions.take(5).toList();
    final activeBudgets = budgets.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: toolbarHeight,
        title: Row(
          children: [
            const AppLogo(size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
        padding: context.scrollPadding(bottom: 32),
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
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.homeBudgetHealth,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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
            if (showNetWorthStrip) ...[
              _buildNetWorthStrip(context, ref),
              const SizedBox(height: 24),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.homeRecentTransactions,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.homeNoTransactions,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.add),
                        label: Text(l10n.txAddTooltip),
                        onPressed: () => context.pushPage<void>(
                          const AddEditTransactionView(),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Material(
                color: theme.cardTheme.color,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.mdBorder,
                  side: BorderSide(color: AppColors.cardBorder(isDark)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < recentTransactions.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 66,
                          endIndent: 14,
                          color: AppColors.cardBorder(isDark),
                        ),
                      TransactionTile(
                        transaction: recentTransactions[i],
                        compact: true,
                        inCard: false,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final templates = ref.watch(templatesProvider);
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    final buttons = [
      _QuickActionButton(
        icon: Icons.remove_circle_outline,
        label: l10n.txTypeExpense,
        color: context.expenseColor,
        onTap: () => context.pushPage<void>(
          const AddEditTransactionView(initialType: TransactionType.expense),
        ),
      ),
      _QuickActionButton(
        icon: Icons.add_circle_outline,
        label: l10n.txTypeIncome,
        color: context.incomeColor,
        onTap: () => context.pushPage<void>(
          const AddEditTransactionView(initialType: TransactionType.income),
        ),
      ),
      _QuickActionButton(
        icon: Icons.swap_horiz,
        label: l10n.txTypeTransfer,
        color: context.transferColor,
        onTap: () => context.pushPage<void>(
          const AddEditTransactionView(initialType: TransactionType.transfer),
        ),
      ),
      _QuickActionButton(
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
            showDragHandle: true,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadii.sheetTop,
            ),
            builder: (_) => TemplateSelectorSheet(
              onSelected: (tmpl) async {
                final messenger = ScaffoldMessenger.of(context);
                final result = await commands.logTemplate(tmpl.id);
                if (result.ok) {
                  showUndoSnackBar(
                    messenger,
                    l10n.homeLoggedTemplate(tmpl.name),
                    () => commands.deleteTransaction(result.transaction!.id),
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
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (textScale > 1.2 || constraints.maxWidth < 340) {
          return Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: buttons[0]),
                    const SizedBox(width: 8),
                    Expanded(child: buttons[1]),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: buttons[2]),
                    const SizedBox(width: 8),
                    Expanded(child: buttons[3]),
                  ],
                ),
              ),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: buttons[0]),
              const SizedBox(width: 8),
              Expanded(child: buttons[1]),
              const SizedBox(width: 8),
              Expanded(child: buttons[2]),
              const SizedBox(width: 8),
              Expanded(child: buttons[3]),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref, Budget budget) {
    final l10n = context.l10n;
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final status = ref.watch(budgetStatusesProvider)[budget.id]!;
    final displayedSpent = status.effectiveSpent;
    final displayedLimit = status.totalLimit;
    final progress = status.progress;
    final percentText = '${status.percentUsed}%';
    final isOver = status.isOver;
    final isNear = status.isNear;

    Color barColor = theme.colorScheme.primary;
    if (isOver) {
      barColor = context.expenseColor;
    } else if (isNear) {
      barColor = context.warningColor;
    }

    return AppCard(
      onTap: onNavigateTab == null ? null : () => onNavigateTab!(2),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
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
                        fontSize: 14,
                      ),
                    ),
                    if (isOver || isNear)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: barColor.withAlpha(isDark ? 32 : 18),
                          borderRadius: AppRadii.smBorder,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                isOver
                                    ? Icons.warning_amber_rounded
                                    : Icons.info_outline,
                                size: 13,
                                color: barColor,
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
                                  color: barColor,
                                ),
                              ),
                            ),
                          ],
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
                                  .withAlpha(isDark ? 32 : 18),
                          borderRadius: AppRadii.smBorder,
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
                          maxLines: 2,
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
                percentText,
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
            semanticsLabel: isOver
                ? '${l10n.homeBudgetUsedA11y(budget.name)}, $percentText, ${l10n.budgetStatusOverLimit}'
                : (isNear
                      ? '${l10n.homeBudgetUsedA11y(budget.name)}, $percentText, ${l10n.budgetStatusNearLimit}'
                      : l10n.homeBudgetUsedA11y(budget.name)),
            semanticsValue: status.percentUsed <= 100 ? percentText : null,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  l10n.homeSpentLabel(money.format(displayedSpent)),
                  semanticsLabel: money.hidden
                      ? l10n.homeSpentHiddenA11y
                      : null,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodySmall?.color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  l10n.homeLimitLabel(money.format(displayedLimit)),
                  semanticsLabel: money.hidden
                      ? l10n.homeLimitHiddenA11y
                      : null,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetWorthStrip(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final netWorth = ref.watch(netWorthProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final stackValue = textScale > 1.3;

    final amountWidget = CurrencyText(
      amount: netWorth,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );

    return AppCard(
      onTap: onNavigateTab == null ? null : () => onNavigateTab!(3),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(isDark ? 35 : 22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: theme.colorScheme.primary,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  l10n.homeNetWorthFormula,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
                if (stackValue) ...[const SizedBox(height: 6), amountWidget],
              ],
            ),
          ),
          if (!stackValue) ...[
            const SizedBox(width: 12),
            Flexible(flex: 0, child: amountWidget),
          ],
          if (onNavigateTab != null) ...[
            const SizedBox(width: 4),
            ExcludeSemantics(
              child: Icon(
                theme.platform == TargetPlatform.iOS
                    ? Icons.arrow_forward_ios
                    : Icons.chevron_right,
                size: theme.platform == TargetPlatform.iOS ? 14 : 20,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tileColor = isDark
        ? theme.colorScheme.surfaceContainerHighest.withAlpha(150)
        : Color.alphaBlend(
            Colors.black.withAlpha(10),
            theme.colorScheme.surfaceContainerHighest,
          );
    final blendedSurface = Color.alphaBlend(
      tileColor,
      theme.scaffoldBackgroundColor,
    );
    final tintAlpha = isDark ? 35 : 22;
    return Material(
      color: tileColor,
      borderRadius: AppRadii.mdBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(tintAlpha),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.iconOnTint(
                    color,
                    isDark: isDark,
                    tintAlpha: tintAlpha,
                    surface: blendedSurface,
                  ),
                  size: 20,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
