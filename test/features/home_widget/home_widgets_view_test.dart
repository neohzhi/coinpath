import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/presentation/home_widget_host.dart';
import 'package:coinpath/features/home_widget/presentation/home_widgets_view.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';

import '../../support/in_memory_ledger_repository.dart';

class _FakeGateway extends NoopHomeWidgetGateway {
  _FakeGateway({this.pinAnswer = true, Set<CoinpathWidget>? placed})
    : placed = placed ?? {};

  bool pinAnswer;
  Set<CoinpathWidget>? placed;
  final List<CoinpathWidget> requests = [];

  @override
  Future<bool> get canRequestPin async => true;

  @override
  Future<bool> requestPin(CoinpathWidget widget) async {
    requests.add(widget);
    return pinAnswer;
  }

  @override
  Future<Set<CoinpathWidget>?> placedWidgets() async => placed;
}

Future<void> _pump(WidgetTester tester, _FakeGateway gateway) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [homeWidgetGatewayProvider.overrideWithValue(gateway)],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: const HomeWidgetsView(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => HomeWidgetsView.giveUpAfter = const Duration(seconds: 30));

  testWidgets('a placed widget shows Added instead of Add', (tester) async {
    await _pump(tester, _FakeGateway(placed: {CoinpathWidget.overview}));
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Add'), findsNWidgets(2));
  });

  testWidgets('a second tap while confirming sends no second request', (
    tester,
  ) async {
    final gateway = _FakeGateway();
    await _pump(tester, gateway);

    await tester.tap(find.text('Add').first);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(FilledButton).first, warnIfMissed: false);
    await tester.pump();
    expect(gateway.requests, hasLength(1));
    await tester.pump(HomeWidgetsView.giveUpAfter);
  });

  testWidgets('a declined prompt shows no message and frees the button', (
    tester,
  ) async {
    HomeWidgetsView.giveUpAfter = const Duration(milliseconds: 100);
    await _pump(tester, _FakeGateway());

    await tester.tap(find.text('Add').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Add'), findsNWidgets(3));
  });

  testWidgets('a launcher that cannot be asked shows the manual hint', (
    tester,
  ) async {
    await _pump(tester, _FakeGateway(pinAnswer: false));

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('Press and hold your home screen'),
      ),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Add button semantics exposes tap action', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await _pump(tester, _FakeGateway());
      final node = tester.getSemantics(find.byType(FilledButton).first);
      expect(node.label, 'Add Quick Add widget to home screen');
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('HomeWidgetHost retries publishing after a failed publish', (
    tester,
  ) async {
    final gateway = _RetryingGateway();
    final repo = InMemoryLedgerRepository();
    final data = await AppBootstrap.load(repo, firstRunSeed: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(data),
          homeWidgetGatewayProvider.overrideWithValue(gateway),
        ],
        child: const MaterialApp(
          home: HomeWidgetHost(
            debounce: Duration(milliseconds: 10),
            child: Scaffold(body: Text('Host')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(gateway.calls, 1);

    // Simulate app resume after a failed initial publish: must retry same snapshot.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(gateway.calls, 2);

    // Now that the 2nd call returned true, another resume with identical data skips publish.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(gateway.calls, 2);
  });
}

class _RetryingGateway extends NoopHomeWidgetGateway {
  int calls = 0;

  @override
  Future<bool> publish(String snapshotJson) async {
    calls++;
    return calls >= 2;
  }
}
