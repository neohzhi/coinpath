import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Small, static look-alikes of real Coinpath screens for the intro slides.
/// They show made-up sample numbers (never user data), are not interactive and
/// are hidden from screen readers; the wrapper gives them one short label.
class OnboardingPreview extends StatelessWidget {
  const OnboardingPreview({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(width: double.infinity, child: child),
              PositionedDirectional(
                top: -10,
                end: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text(
                      context.l10n.onboardingSampleBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sample figures formatted with the user's real currency (symbol and decimals),
/// so the previews match what the app will show. Sample values are written for
/// 2-decimal currencies and scaled up for whole-unit ones (JPY, IDR...), where
/// 12.50 would look unrealistic.
class _SampleMoney {
  const _SampleMoney(this._format);

  /// Rebuilds if the currency ever changes while a preview is on screen.
  factory _SampleMoney.of(WidgetRef ref) =>
      _SampleMoney(ref.watch(moneyProvider));

  final MoneyFormat _format;

  int get _decimals => _format.decimals;
  double _scaled(double v) => _decimals == 0 ? v * 100 : v;

  /// "$12.50", "RM3,200.00", "¥1,200" ...
  String money(double v) => _format.format(_scaled(v), hideInPrivacy: false);

  /// Same without the symbol, for typed input such as "12.50 + 3.20".
  String number(double v) =>
      Money.formatGrouped(_scaled(v), decimals: _decimals);
}

/// Slide 1: balance card with income/expense, plus two recent transactions.
class DashboardPreview extends ConsumerWidget {
  const DashboardPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = _SampleMoney.of(ref);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withAlpha(170);
    final base = theme.cardTheme.color ?? theme.colorScheme.surface;

    Widget flow(IconData icon, String label, double amount, Color color) =>
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withAlpha(isDark ? 36 : 26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: color,
                    child: Icon(
                      icon,
                      size: 14,
                      color: AppColors.onColor(color),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: theme.textTheme.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          money.money(amount),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    Widget tx(
      IconData icon,
      Color tint,
      String title,
      String sub,
      String amount,
      Color amountColor,
    ) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        radius: 14,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: tint.withAlpha(isDark ? 50 : 36),
              child: Icon(icon, size: 18, color: tint),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    sub,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    amount,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: amountColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: primary.withAlpha(isDark ? 90 : 70)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(primary.withAlpha(isDark ? 70 : 42), base),
                base,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.carouselTotalBalance,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 2),
                Text(
                  money.money(2450),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    flow(
                      Icons.arrow_downward_rounded,
                      l10n.txTypeIncome,
                      3200,
                      AppColors.incomeFor(isDark),
                    ),
                    const SizedBox(width: 8),
                    flow(
                      Icons.arrow_upward_rounded,
                      l10n.txTypeExpense,
                      750,
                      AppColors.expenseFor(isDark),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Tints come from semantic colours, not palette positions, so they survive
        // any change to AppColors.categoryPalette.
        tx(
          Icons.restaurant_rounded,
          AppColors.warningFor(isDark),
          l10n.onboardingSampleBreakfast,
          l10n.accountDefaultCash,
          '-${money.money(12)}',
          AppColors.expenseFor(isDark),
        ),
        tx(
          Icons.work_rounded,
          AppColors.incomeFor(isDark),
          l10n.catSalary,
          l10n.accountTypeBank,
          '+${money.money(3200)}',
          AppColors.incomeFor(isDark),
        ),
      ],
    );
  }
}

/// Slide 2: the amount field evaluating a typed sum, and one-tap templates.
class QuickEntryPreview extends ConsumerWidget {
  const QuickEntryPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = _SampleMoney.of(ref);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withAlpha(170);

    Widget chip(IconData icon, String label) => DecoratedBox(
      decoration: BoxDecoration(
        color: primary.withAlpha(isDark ? 40 : 24),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withAlpha(isDark ? 90 : 70)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );

    Widget opChip(String symbol, {bool active = false}) => DecoratedBox(
      decoration: BoxDecoration(
        color: active
            ? primary.withAlpha(isDark ? 48 : 28)
            : theme.colorScheme.onSurface.withAlpha(isDark ? 16 : 10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active
              ? primary
              : theme.colorScheme.onSurface.withAlpha(isDark ? 36 : 24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          symbol,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: active ? primary : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );

    return AppCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.fieldAmount,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withAlpha(isDark ? 14 : 10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: primary, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${money.number(12.50)} + ${money.number(3.20)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '= ${money.money(15.70)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: primary,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.calculate_rounded, size: 20, color: primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              opChip('+', active: true),
              opChip('\u2212'),
              opChip('\u00d7'),
              opChip('\u00f7'),
              opChip('='),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.templatesTitle,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              chip(Icons.restaurant_rounded, l10n.onboardingSampleBreakfast),
              chip(Icons.directions_train_rounded, l10n.onboardingSampleTrain),
              chip(Icons.coffee_rounded, l10n.onboardingSampleCoffee),
            ],
          ),
        ],
      ),
    );
  }
}
