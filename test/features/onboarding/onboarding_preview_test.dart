import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';

Widget _app(AppData data, {double textScale = 1}) => ProviderScope(
  overrides: [
    ledgerRepositoryProvider.overrideWithValue(InMemoryLedgerRepository()),
    initialAppDataProvider.overrideWithValue(data),
    initialConsentProvider.overrideWithValue(ConsentRecord.none),
  ],
  child: MaterialApp(
    theme: AppTheme.lightTheme(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: const OnboardingScreen(),
  ),
);

void main() {
  testWidgets('slide 1 sample uses the current currency symbol and decimals', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(AppData(currency: 'MYR', currencySymbol: 'RM')),
    );
    expect(find.text('RM2,450.00'), findsOneWidget);
    expect(find.text('SAMPLE'), findsOneWidget);
  });

  testWidgets('whole-unit currencies get whole-number sample amounts', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(AppData(currency: 'JPY', currencySymbol: '¥')),
    );
    expect(find.text('¥245,000'), findsOneWidget);
  });

  testWidgets('slide 2 shows the typed sum and its result', (tester) async {
    await tester.pumpWidget(
      _app(AppData(currency: 'USD', currencySymbol: r'$')),
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('12.50 + 3.20'), findsOneWidget);
    expect(find.text(r'= $15.70'), findsOneWidget);
  });

  testWidgets('previews do not overflow at 360dp wide and 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(AppData(), textScale: 2));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
