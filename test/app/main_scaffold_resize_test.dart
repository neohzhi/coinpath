import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/main_scaffold.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  testWidgets('MainScaffold preserves tab state across 720x480 breakpoint', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = InMemoryLedgerRepository();
    final data = await AppBootstrap.load(repo, firstRunSeed: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(data),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const MainScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Activity tab and enter a search query.
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Coffee');
    await tester.pump(const Duration(milliseconds: 200));

    // Cross the 720x480 breakpoint into wide NavigationRail layout.
    tester.view.physicalSize = const Size(900, 700);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.controller!.text, 'Coffee');

    // Cross back to narrow NavigationBar layout.
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    final fieldAfter = tester.widget<TextField>(find.byType(TextField).first);
    expect(fieldAfter.controller!.text, 'Coffee');
  });

  testWidgets(
    'MainScaffold uses CupertinoTabBar on narrow iOS and NavigationRail on wide iOS',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = InMemoryLedgerRepository();
      final data = await AppBootstrap.load(repo, firstRunSeed: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ledgerRepositoryProvider.overrideWithValue(repo),
            initialAppDataProvider.overrideWithValue(data),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme().copyWith(platform: TargetPlatform.iOS),
            home: const MainScaffold(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoTabBar), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      tester.view.physicalSize = const Size(900, 700);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(CupertinoTabBar), findsNothing);
    },
  );
}
