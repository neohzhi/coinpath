import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart'; // CustomSemanticsAction
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/paging.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The Home screen's hero: swipe left/right from the **Total** card to one card
/// per account. With a single account there is nothing to swipe, so only the
/// Total card is shown.
class BalanceCarousel extends ConsumerStatefulWidget {
  const BalanceCarousel({super.key});

  @override
  ConsumerState<BalanceCarousel> createState() => _BalanceCarouselState();
}

bool _shouldStackFlows(BuildContext context, double innerWidth) {
  final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return textScale > 1.2 || innerWidth < 245;
}

class _BalanceCarouselState extends ConsumerState<BalanceCarousel> {
  // One full-width card per page: nothing of the neighbouring cards is visible at rest.
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index, int count) {
    final target = clampPage(index, count);
    if (!_controller.hasClients) return;
    // Respect "remove animations" / reduced motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Cards hold text, so their height follows the user's text size and
  /// reflows when the two flow boxes stack vertically.
  double _cardHeight(BuildContext context) {
    final ratio = MediaQuery.textScalerOf(context).scale(16) / 16;
    // Home uses 20dp horizontal padding; _CardShell uses 20dp padding + 1.5dp border per side.
    final innerWidth = MediaQuery.sizeOf(context).width - 40 - 43;
    if (!_shouldStackFlows(context, innerWidth)) {
      final factor = (1 + (ratio - 1) * 0.9).clamp(1.0, 2.4);
      return 224 * factor;
    }
    return (300 + (ratio - 1).clamp(0.0, 1.5) * 240).clamp(300.0, 660.0);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);

    if (accounts.length <= 1) {
      _page = 0;
      // Same fixed height as the carousel cards: the card lays out with a Spacer,
      // which needs a bounded height (Home scrolls, so it would otherwise be unbounded).
      return SizedBox(height: _cardHeight(context), child: const _TotalCard());
    }

    final count = accounts.length + 1;
    final page = clampPage(_page, count);
    if (page != _page) {
      // An account was deleted while its card was showing: land on a valid card.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _page = page);
        if (_controller.hasClients) _controller.jumpToPage(page);
      });
    }

    final l10n = context.l10n;
    final titles = [
      l10n.carouselAllAccounts,
      for (final a in accounts) localizedAccountName(a, l10n),
    ];

    return Column(
      children: [
        Semantics(
          customSemanticsActions: {
            CustomSemanticsAction(label: l10n.carouselNextCard): () =>
                _goTo(page + 1, count),
            CustomSemanticsAction(label: l10n.carouselPrevCard): () =>
                _goTo(page - 1, count),
          },
          child: SizedBox(
            height: _cardHeight(context),
            child: PageView.builder(
              controller: _controller,
              itemCount: count,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _page = i);
              },
              itemBuilder: (context, i) => i == 0
                  ? const _TotalCard()
                  : _AccountCard(
                      account: accounts[i - 1],
                      onOpen: () => context.pushPage<void>(
                        TransactionsView(initialAccountId: accounts[i - 1].id),
                      ),
                    ),
            ),
          ),
        ),
        _PageIndicator(
          controller: _controller,
          page: page,
          count: count,
          titles: titles,
          onSelect: (i) => _goTo(i, count),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- indicator

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({
    required this.controller,
    required this.page,
    required this.count,
    required this.titles,
    required this.onSelect,
  });

  final PageController controller;
  final int page;
  final int count;
  final List<String> titles;
  final ValueChanged<int> onSelect;

  static const int _maxDots = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final spoken = l10n.carouselCardOf(titles[page], page + 1, count);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Many accounts or narrow screens: dots would overflow, so use a counter with arrows.
        if (count > _maxDots || count * 48.0 > constraints.maxWidth) {
          return Semantics(
            container: true,
            liveRegion: true,
            label: spoken,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: l10n.carouselPrevCard,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: page > 0 ? () => onSelect(page - 1) : null,
                ),
                ExcludeSemantics(
                  child: Text(
                    '${page + 1} / $count',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: l10n.carouselNextCard,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: page < count - 1 ? () => onSelect(page + 1) : null,
                ),
              ],
            ),
          );
        }

        const dotSize = 8.0;
        const activeWidth = 24.0;
        const gap =
            20.0; // tap area around each dot: 28 x 48 when inactive, as before
        final inactive = theme.colorScheme.onSurface.withAlpha(48);
        final active = theme.colorScheme.primary;

        return Semantics(
          container: true,
          liveRegion: true, // announces the new card after a swipe
          label: spoken,
          child: SizedBox(
            height: 48,
            // Follows the finger: the active dot stretches into a capsule and
            // hands over to the next one while the cards slide.
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final position =
                    (controller.hasClients ? controller.page : null) ??
                    page.toDouble();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < count; i++)
                      Semantics(
                        button: true,
                        selected: i == page,
                        label: l10n.carouselShowTitle(titles[i]),
                        excludeSemantics: true,
                        onTap: () => onSelect(i),
                        child: InkResponse(
                          onTap: () => onSelect(i),
                          radius: 24,
                          child: Builder(
                            builder: (context) {
                              final t = (1 - (position - i).abs()).clamp(
                                0.0,
                                1.0,
                              );
                              return SizedBox(
                                width: math.max(
                                  48.0,
                                  dotSize + (activeWidth - dotSize) * t + gap,
                                ),
                                height: 48,
                                child: Center(
                                  child: Container(
                                    width:
                                        dotSize + (activeWidth - dotSize) * t,
                                    height: dotSize,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        dotSize / 2,
                                      ),
                                      color: Color.lerp(inactive, active, t),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// -------------------------------------------------------------------- cards

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.child,
    required this.gradient,
    required this.borderColor,
  });

  final Widget child;
  final List<Color> gradient;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadii.lgBorder,
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: child,
    );
  }
}

class _FlowBox extends StatelessWidget {
  const _FlowBox({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Slightly deeper text in light mode keeps >=4.5:1 contrast over the tinted box.
    final textColor = isDark ? color : Color.lerp(color, Colors.black, 0.25)!;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 35 : 24),
        borderRadius: AppRadii.mdBorder,
        border: Border.all(color: color.withAlpha(isDark ? 60 : 42)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: color,
            child: Icon(icon, color: AppColors.onColor(color), size: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                CurrencyText(
                  amount: amount,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends ConsumerWidget {
  const _TotalCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accounts = ref.watch(accountsProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final monthTotals = ref.watch(currentMonthTotalsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final n = accounts.length;
    final excluded = accounts.where((a) => a.isExcludedFromTotal).length;
    final chip =
        '${l10n.countAccounts(n)}${excluded > 0 ? l10n.carouselExcludedSuffix(excluded) : ''}';

    return _CardShell(
      gradient: isDark
          ? [const Color(0xFF1E3A34), const Color(0xFF162522)]
          : [const Color(0xFFE0F2F1), const Color(0xFFFFFFFF)],
      borderColor: AppColors.primary.withAlpha(isDark ? 80 : 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.carouselTotalBalance,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    borderRadius: AppRadii.smBorder,
                  ),
                  child: Text(
                    chip,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? theme.colorScheme.primary
                          : AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: CurrencyText(
              amount: totalBalance,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: isDark ? Colors.white : AppColors.lightText,
              ),
            ),
          ),
          const Spacer(),
          _FlowPair(
            first: _FlowBox(
              label: l10n.txTypeIncome,
              amount: monthTotals.income,
              color: context.incomeColor,
              icon: Icons.arrow_downward,
            ),
            second: _FlowBox(
              label: l10n.txTypeExpense,
              amount: monthTotals.expense,
              color: context.expenseColor,
              icon: Icons.arrow_upward,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({required this.account, required this.onOpen});

  final Account account;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = Color(account.colorValue);
    final base = isDark ? const Color(0xFF1E222B) : Colors.white;
    final summary = ref.watch(accountMonthSummariesProvider)[account.id]!;
    final negative = account.balance < 0;
    final displayName = localizedAccountName(account, l10n);

    final cardTop = Color.alphaBlend(tint.withAlpha(isDark ? 70 : 42), base);
    // Only a *tint* of the account colour is used as the background, so the
    // theme's normal text colours keep their contrast whatever colour was chosen.
    return Semantics(
      container: true,
      button: true,
      hint: l10n.carouselOpenAccountHint(displayName),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _CardShell(
            gradient: [cardTop, base],
            borderColor: tint.withAlpha(isDark ? 130 : 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: tint.withAlpha(35),
                      child: Icon(
                        AppIcons.resolve(account.iconCode),
                        size: 20,
                        color: AppColors.iconOnTint(
                          tint,
                          isDark: isDark,
                          surface: cardTop,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              height: 1.15,
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                account.type.localized(l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              if (account.isExcludedFromTotal)
                                Tooltip(
                                  message: l10n.carouselNotInTotalTooltip,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.onSurface
                                          .withAlpha(20),
                                      borderRadius: AppRadii.smBorder,
                                    ),
                                    child: Text(
                                      l10n.carouselNotInTotal,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: CurrencyText(
                    amount: account.balance,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: negative
                          ? context.expenseColor
                          : (isDark ? Colors.white : AppColors.lightText),
                    ),
                  ),
                ),
                const Spacer(),
                _FlowPair(
                  first: _FlowBox(
                    label: l10n.carouselMoneyIn,
                    amount: summary.moneyIn,
                    color: context.incomeColor,
                    icon: Icons.arrow_downward,
                  ),
                  second: _FlowBox(
                    label: l10n.carouselMoneyOut,
                    amount: summary.moneyOut,
                    color: context.expenseColor,
                    icon: Icons.arrow_upward,
                  ),
                ),
              ],
            ),
          ),
          // The whole card is the tap target. It sits ABOVE the card so the ripple is visible
          // (a decoration paints over an InkWell that is underneath it).
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(borderRadius: AppRadii.lgBorder, onTap: onOpen),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowPair extends StatelessWidget {
  const _FlowPair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_shouldStackFlows(context, constraints.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 8), second],
          );
        }
        return Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
