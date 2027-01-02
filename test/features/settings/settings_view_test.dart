import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/settings/presentation/settings_view.dart';

import '../../support/in_memory_ledger_repository.dart';

void main() {
  testWidgets(
    'SettingsView currency picker shows sheet header and checkmark on selected currency',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      final data = await AppBootstrap.load(repo, firstRunSeed: true);
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(data),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const SettingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Primary currency'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Primary currency'), findsAtLeastNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
}
