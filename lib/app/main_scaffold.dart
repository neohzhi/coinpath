import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/analytics/presentation/analytics_view.dart';
import 'package:coinpath/features/budgets/presentation/budgets_view.dart';
import 'package:coinpath/features/home/presentation/home_view.dart';
import 'package:coinpath/features/more/presentation/more_view.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/features/home_widget/presentation/widget_action_runner.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _Dest {
  const _Dest(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  static const _destinations = [
    _Dest('Home', Icons.home_outlined, Icons.home),
    _Dest('Activity', Icons.receipt_long_outlined, Icons.receipt_long),
    _Dest('Budgets', Icons.pie_chart_outline, Icons.pie_chart),
    _Dest('Analytics', Icons.bar_chart_outlined, Icons.bar_chart),
    _Dest('More', Icons.grid_view_outlined, Icons.grid_view),
  ];

  int _currentIndex = 0;

  /// Tabs are built the first time they are opened and then kept alive.
  /// (Building all five eagerly meant every data change rebuilt the charts and
  /// long lists of tabs the user could not even see.)
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final warnings = ref.read(appControllerProvider).startupWarnings;
      if (warnings.isEmpty) return;
      showNotice(
        ScaffoldMessenger.of(context),
        warnings.join('\n'),
        kind: NoticeKind.warning,
        duration: const Duration(seconds: 10),
        showCloseIcon: true,
      );
    });
    // A widget tap that cold-started the app is already waiting.
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainWidgetAction());
  }

  /// Carries out the pending home-screen widget tap, if there is a fresh one.
  void _drainWidgetAction() {
    if (!mounted) return;
    final action = ref.read(pendingWidgetActionProvider.notifier).take();
    if (action == null) return;
    // Not awaited, so a failure would otherwise vanish and the tap would look
    // dead. Say so instead.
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
        'Could not complete that widget action.',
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
    context.pushPage(const AddEditTransactionView());
  }

  @override
  Widget build(BuildContext context) {
    // A widget tap while the app is already open.
    ref.listen(pendingWidgetActionProvider, (_, next) {
      if (next != null) _drainWidgetAction();
    });
    ref.listen(saveFailureProvider, (_, _) {
      // Deferred so it replaces the caller's own "saved" notice.
      Timer.run(() {
        if (!context.mounted) return;
        showNotice(
          ScaffoldMessenger.of(context),
          'Could not save your last change. Showing what is stored on this device.',
          kind: NoticeKind.error,
        );
      });
    });
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 720 && size.height >= 480;

    final body = IndexedStack(
      index: _currentIndex,
      children: [
        for (var i = 0; i < _destinations.length; i++)
          _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
      ],
    );

    // System back from any tab returns to Home before leaving the app.
    return DayWatcher(
      child: PopScope(
        canPop: _currentIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onTabTapped(0);
        },
        child: isWide
            ? Scaffold(
                body: Row(
                  children: [
                    SafeArea(
                      right: false,
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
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
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      child: FloatingActionButton.small(
                                        heroTag: null,
                                        tooltip: 'New Transaction',
                                        onPressed: _newTransaction,
                                        child: const Icon(Icons.add),
                                      ),
                                    ),
                                    destinations: [
                                      for (final d in _destinations)
                                        NavigationRailDestination(
                                          icon: Icon(d.icon),
                                          selectedIcon: Icon(d.selectedIcon),
                                          label: Text(d.label),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      ),
                    ),
                    const VerticalDivider(thickness: 1, width: 1),
                    Expanded(child: body),
                  ],
                ),
              )
            : Scaffold(
                body: body,
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _onTabTapped,
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: d.label,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
