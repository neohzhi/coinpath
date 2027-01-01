import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/capture/data/capture_gateway.dart';
import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/capture/presentation/capture_settings_view.dart';
import 'package:coinpath/features/capture/presentation/capture_view.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';

import '../../support/in_memory_ledger_repository.dart';

class _FakeCaptureNotifier extends CaptureNotifier {
  _FakeCaptureNotifier(this._state);
  final CaptureState _state;

  @override
  CaptureState build() => _state;

  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets(
    'CaptureView and CaptureSettingsView virtualize large lists without exceptions',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      final data = await AppBootstrap.load(repo, firstRunSeed: true);

      final fakeState = CaptureState(
        loaded: true,
        enabled: true,
        access: true,
        connected: true,
        apps: [
          for (var i = 0; i < 40; i++)
            CaptureApp(id: 'app_$i', name: 'Bank App $i', allowed: i.isEven),
        ],
        pending: [
          for (var i = 0; i < 30; i++)
            CapturedExpense(
              id: 'exp_$i',
              app: 'Bank App 0',
              appId: 'app_0',
              merchant: 'Purchase $i',
              amount: 10.0 + i,
              currency: 'USD',
              time: DateTime(2026, 12, 1, 12, i % 60),
              needsAppApproval: false,
            ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(data),
          captureProvider.overrideWith(() => _FakeCaptureNotifier(fakeState)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const CaptureView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const CaptureSettingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
