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

ConsentRecord _accepted(int version, {bool ageConfirmed = true}) =>
    ConsentRecord(
      onboardingCompleted: true,
      accepted: true,
      ageConfirmed: ageConfirmed,
      acceptedAtIso: '2026-11-14T00:00:00.000Z',
      policyVersion: version,
    );

Finder get _getStarted => find.widgetWithText(ElevatedButton, 'Get started');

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
      expect(parsed.ageConfirmed, isTrue);
      expect(parsed.policyVersion, kLegalPolicyVersion);
      expect(parsed.acceptedAt, DateTime.utc(2026, 11, 14));
    });

    test('missing ageConfirmed defaults to false without re-consent', () {
      final legacy = ConsentRecord.parse(
        jsonEncode({
          'onboardingCompleted': true,
          'accepted': true,
          'acceptedAt': '2026-11-14T00:00:00.000Z',
          'policyVersion': kLegalPolicyVersion,
        }),
      );
      expect(legacy.needsOnboarding, isFalse);
      expect(legacy.needsReconsent, isFalse);
      expect(legacy.ageConfirmed, isFalse);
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

    testWidgets(
      'outdated policy version shows re-consent with 1 box when age confirmed',
      (tester) async {
        await tester.pumpWidget(
          _app(consent: _accepted(kLegalPolicyVersion - 1, ageConfirmed: true)),
        );
        expect(find.byType(ReconsentScreen), findsOneWidget);
        expect(find.byType(CheckboxListTile), findsOneWidget);
        expect(find.text('MAIN'), findsNothing);
      },
    );

    testWidgets(
      'outdated policy version asks for age confirmation when not yet confirmed',
      (tester) async {
        final repo = InMemoryLedgerRepository();
        await tester.pumpWidget(
          _app(
            repo: repo,
            consent: _accepted(kLegalPolicyVersion - 1, ageConfirmed: false),
          ),
        );
        expect(find.byType(ReconsentScreen), findsOneWidget);
        expect(find.byType(CheckboxListTile), findsNWidgets(2));

        final acceptBtn = find.widgetWithText(
          ElevatedButton,
          'Accept and continue',
        );
        expect(tester.widget<ElevatedButton>(acceptBtn).onPressed, isNull);

        await tester.tap(find.byType(Checkbox).first);
        await tester.pump();
        expect(tester.widget<ElevatedButton>(acceptBtn).onPressed, isNull);

        await tester.tap(find.byType(Checkbox).last);
        await tester.pump();
        expect(tester.widget<ElevatedButton>(acceptBtn).onPressed, isNotNull);

        await tester.tap(acceptBtn);
        await tester.pumpAndSettle();
        expect(find.text('MAIN'), findsOneWidget);

        final saved = ConsentRecord.parse(
          (await repo.loadSettings())[SettingKeys.legalConsent],
        );
        expect(saved.ageConfirmed, isTrue);
        expect(saved.policyVersion, kLegalPolicyVersion);
      },
    );
  });

  group('onboarding', () {
    testWidgets(
      'Skip jumps to consent; Get Started needs both checkboxes; consent is saved',
      (tester) async {
        final repo = InMemoryLedgerRepository();
        await tester.pumpWidget(_app(repo: repo));

        expect(find.text('Next'), findsOneWidget);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(find.byType(CheckboxListTile), findsNWidgets(2));
        expect(tester.widget<ElevatedButton>(_getStarted).onPressed, isNull);

        await tester.ensureVisible(find.byType(Checkbox).first);
        await tester.tap(find.byType(Checkbox).first);
        await tester.pump();
        expect(
          tester.widget<ElevatedButton>(_getStarted).onPressed,
          isNull,
          reason: 'age confirmation box still unticked',
        );

        await tester.ensureVisible(find.byType(Checkbox).last);
        await tester.tap(find.byType(Checkbox).last);
        await tester.pump();
        expect(tester.widget<ElevatedButton>(_getStarted).onPressed, isNotNull);

        await tester.ensureVisible(_getStarted);
        await tester.tap(_getStarted);
        await tester.pumpAndSettle();

        expect(find.text('MAIN'), findsOneWidget);
        final saved = ConsentRecord.parse(
          (await repo.loadSettings())[SettingKeys.legalConsent],
        );
        expect(saved.accepted, isTrue);
        expect(saved.ageConfirmed, isTrue);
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
      'first-run slide 3 does not duplicate standalone legal buttons alongside ConsentCheckbox',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(textScale: 2.0));
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(
          find.widgetWithText(TextButton, 'Terms of Service'),
          findsNothing,
        );
        expect(find.widgetWithText(TextButton, 'Privacy Policy'), findsNothing);
        expect(find.byType(CheckboxListTile), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'first-run slide 3 ConsentCheckbox exposes custom semantics actions for legal docs',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(_app());
          await tester.tap(find.text('Skip'));
          await tester.pumpAndSettle();

          final consentNode = tester.getSemantics(
            find.byType(CheckboxListTile).first,
          );
          final customActionIds = consentNode
              .getSemanticsData()
              .customSemanticsActionIds;
          expect(customActionIds, isNotNull);
          expect(customActionIds!.length, greaterThanOrEqualTo(2));
        } finally {
          handle.dispose();
        }
      },
    );
  });
}
