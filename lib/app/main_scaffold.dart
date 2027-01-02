import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_navigation_bar.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/analytics/presentation/analytics_view.dart';
import 'package:coinpath/features/budgets/presentation/budgets_view.dart';
import 'package:coinpath/features/home/presentation/home_view.dart';
import 'package:coinpath/features/home_widget/presentation/widget_action_runner.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/features/more/presentation/more_view.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;
  final GlobalKey _bodyKey = GlobalKey();

  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final warnings = ref.read(appControllerProvider).startupWarnings;
      if (warnings.isEmpty) return;
      final l10n = context.l10n;
      showNotice(
        ScaffoldMessenger.of(context),
        warnings.map((w) => localizedLoadWarning(w, l10n)).join('\n'),
        kind: NoticeKind.warning,
        duration: const Duration(seconds: 10),
        showCloseIcon: true,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainWidgetAction());
  }

  void _drainWidgetAction() {
    if (!mounted) return;
    final action = ref.read(pendingWidgetActionProvider.notifier).take();
    if (action == null) return;
    runWidgetAction(
      context: context,
      ref: ref,
      action: action,
      openTab: _onTabTapped,
    ).catchError((Object e, StackTrace st) {
      debugPrint('Widget action failed: $e\n$st');
      if (!mounted) return;
      showNotice(
        ScaffoldMessenger.of(context),
        context.l10n.widgetActionFailed,
        kind: NoticeKind.error,
      );
    });
  }

  void _onTabTapped(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _currentIndex = index;
      _visited.add(index);
    });
  }

  Widget _page(int i) {
    switch (i) {
      case 0:
        return HomeView(onNavigateTab: _onTabTapped);
      case 1:
        return const TransactionsView();
      case 2:
        return const BudgetsView();
      case 3:
        return const AnalyticsView();
      default:
        return const MoreView();
    }
  }

  void _newTransaction() {
    context.pushPage<void>(const AddEditTransactionView());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      AppNavDestination(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
      ),
      AppNavDestination(
        label: l10n.navActivity,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
      ),
      AppNavDestination(
        label: l10n.navBudgets,
        icon: Icons.pie_chart_outline,
        selectedIcon: Icons.pie_chart,
      ),
      AppNavDestination(
        label: l10n.navAnalytics,
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
      ),
      AppNavDestination(
        label: l10n.navMore,
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view,
      ),
    ];

    ref.listen(pendingWidgetActionProvider, (_, next) {
      if (next != null) _drainWidgetAction();
    });
    ref.listen(saveFailureProvider, (_, _) {
      Timer.run(() {
        if (!context.mounted) return;
        showNotice(
          ScaffoldMessenger.of(context),
          context.l10n.saveFailedNotice,
          kind: NoticeKind.error,
        );
      });
    });
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 720 && size.height >= 480;

    final body = IndexedStack(
      key: _bodyKey,
      index: _currentIndex,
      children: [
        for (var i = 0; i < destinations.length; i++)
          _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
      ],
    );

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return DayWatcher(
      child: PopScope(
        canPop: _currentIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onTabTapped(0);
        },
        child: Scaffold(
          body: Row(
            children: [
              if (isWide) ...[
                SafeArea(
                  right: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: NavigationRail(
                            selectedIndex: _currentIndex,
                            onDestinationSelected: _onTabTapped,
                            labelType: NavigationRailLabelType.all,
                            leading: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: FloatingActionButton.small(
                                heroTag: null,
                                tooltip: l10n.newTransactionTooltip,
                                onPressed: _newTransaction,
                                child: const Icon(Icons.add),
                              ),
                            ),
                            destinations: [
                              for (final d in destinations)
                                NavigationRailDestination(
                                  icon: Icon(d.icon),
                                  selectedIcon: Icon(d.selectedIcon),
                                  label: Text(
                                    d.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
              ],
              Expanded(child: body),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : isCupertino
              ? MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: CupertinoTabBar(
                    currentIndex: _currentIndex,
                    onTap: _onTabTapped,
                    backgroundColor: theme.colorScheme.surface.withAlpha(240),
                    activeColor: theme.colorScheme.primary,
                    inactiveColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    iconSize: 24,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.cardBorder(isDark),
                        width: 0.5,
                      ),
                    ),
                    items: [
                      for (final d in destinations)
                        BottomNavigationBarItem(
                          icon: Icon(d.icon),
                          activeIcon: Icon(d.selectedIcon),
                          label: d.label,
                          tooltip: d.tooltip ?? d.label,
                        ),
                    ],
                  ),
                )
              : AppNavigationBar(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _onTabTapped,
                  destinations: destinations,
                ),
        ),
      ),
    );
  }
}
