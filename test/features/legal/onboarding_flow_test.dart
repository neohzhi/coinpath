import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/app_gate.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../../support/in_memory_ledger_repository.dart';

import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/reconsent_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';

Widget _app({
  ConsentRecord consent = ConsentRecord.none,
  InMemoryLedgerRepository? repo,
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(
        repo ?? InMemoryLedgerRepository(),
      ),
      initialAppDataProvider.overrideWithValue(AppData()),
      initialConsentProvider.overrideWithValue(consent),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: AppGate(mainBuilder: (_) => const Text('MAIN')),
    ),
  );
}

ConsentRecord _accepted(int version) => ConsentRecord(
  onboardingCompleted: true,
  accepted: true,
  acceptedAtIso: '2026-11-14T00:00:00.000Z',
  policyVersion: version,
);

Finder get _getStarted => find.widgetWithText(ElevatedButton, 'Get Started');

void main() {
  group('ConsentRecord', () {
    test('unreadable or missing data means no consent yet', () {
      expect(ConsentRecord.parse(null).needsOnboarding, isTrue);
      expect(ConsentRecord.parse('').needsOnboarding, isTrue);
      expect(ConsentRecord.parse('not json').needsOnboarding, isTrue);
      expect(ConsentRecord.parse('[1,2]').needsOnboarding, isTrue);
    });

    test('round-trips through JSON', () {
      final parsed = ConsentRecord.parse(
        jsonEncode(_accepted(kLegalPolicyVersion).toJson()),
      );
      expect(parsed.needsOnboarding, isFalse);
      expect(parsed.needsReconsent, isFalse);
      expect(parsed.policyVersion, kLegalPolicyVersion);
      expect(parsed.acceptedAt, DateTime.utc(2026, 11, 14));
    });

    test('an older policy version needs re-consent', () {
      expect(_accepted(kLegalPolicyVersion - 1).needsReconsent, isTrue);
    });
  });

  group('startup routing', () {
    testWidgets('first run shows onboarding, not the app', (tester) async {
      await tester.pumpWidget(_app());
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('MAIN'), findsNothing);
    });

    testWidgets('returning user goes straight to the app', (tester) async {
      await tester.pumpWidget(_app(consent: _accepted(kLegalPolicyVersion)));
      expect(find.text('MAIN'), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('outdated policy version shows re-consent', (tester) async {
      await tester.pumpWidget(
        _app(consent: _accepted(kLegalPolicyVersion - 1)),
      );
      expect(find.byType(ReconsentScreen), findsOneWidget);
      expect(find.text('MAIN'), findsNothing);
    });
  });

  group('onboarding', () {
    testWidgets(
      'Skip jumps to consent; Get Started needs the checkbox; consent is saved',
      (tester) async {
        final repo = InMemoryLedgerRepository();
        await tester.pumpWidget(_app(repo: repo));

        expect(find.text('Next'), findsOneWidget);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(find.byType(CheckboxListTile), findsOneWidget);
        expect(tester.widget<ElevatedButton>(_getStarted).onPressed, isNull);

        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        expect(tester.widget<ElevatedButton>(_getStarted).onPressed, isNotNull);

        await tester.tap(_getStarted);
        await tester.pumpAndSettle();

        expect(find.text('MAIN'), findsOneWidget);
        final saved = ConsentRecord.parse(
          (await repo.loadSettings())[SettingKeys.legalConsent],
        );
        expect(saved.accepted, isTrue);
        expect(saved.onboardingCompleted, isTrue);
        expect(saved.policyVersion, kLegalPolicyVersion);
        expect(saved.acceptedAt, isNotNull);
      },
    );

    testWidgets('Next walks through all three slides', (tester) async {
      await tester.pumpWidget(_app());
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Log it in seconds'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Private by design'), findsOneWidget);
      expect(_getStarted, findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('no overflow at 360x640 with text scale $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(textScale: scale));
        for (var i = 0; i < 2; i++) {
          expect(tester.takeException(), isNull);
          await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        expect(_getStarted, findsOneWidget);
      });
    }

    testWidgets(
      'first-run slide 3 exposes standalone focusable legal buttons at 360x640 2x',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(textScale: 2.0));
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        final termsBtn = find.widgetWithText(TextButton, 'Terms of Service');
        final privacyBtn = find.widgetWithText(TextButton, 'Privacy Policy');
        expect(termsBtn, findsOneWidget);
        expect(privacyBtn, findsOneWidget);

        await tester.dragUntilVisible(
          termsBtn,
          find.byType(SingleChildScrollView).first,
          const Offset(0, -100),
        );
        await tester.tap(termsBtn);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Close'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
