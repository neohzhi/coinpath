import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/legal/licenses_screen.dart';
import 'package:coinpath/features/settings/presentation/about_legal_screen.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpLocalized(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.lightTheme(),
      locale: locale,
      supportedLocales: kSupportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      localeListResolutionCallback: resolveAppLocaleList,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: inner!,
      ),
      home: child,
    ),
  );
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerBundledFontLicenses);

  test('license header lines are not treated as package names', () {
    for (final junk in [
      '',
      'Apache License',
      'Version 2.0, January 2004',
      'http://www.apache.org/licenses/',
      '## License',
      'MIT License',
    ]) {
      expect(isPlausiblePackageName(junk), isFalse, reason: '"$junk"');
    }
    for (final real in [
      'abseil-cpp',
      '_fe_analyzer_shared',
      'flutter',
      'Noto Sans',
    ]) {
      expect(isPlausiblePackageName(real), isTrue, reason: real);
    }
  });

  test('junk-only entries go to "other"; no license text is dropped', () {
    final grouped = groupLicenses([
      const LicenseEntryWithLineBreaks([
        '',
        'Apache License',
      ], 'junk-only text'),
      const LicenseEntryWithLineBreaks([
        '  zeta ',
        'Apache License',
      ], 'zeta text'),
      const LicenseEntryWithLineBreaks(['alpha', 'zeta'], 'shared text'),
    ]);

    expect(grouped.byPackage.keys.toList(), ['alpha', 'zeta']);
    expect(grouped.byPackage['zeta']!.length, 2);
    expect(grouped.other.length, 1);
  });

  test(
    'registerBundledFontLicenses registers Noto Sans and Droid Sans Fallback',
    () async {
      registerBundledFontLicenses();
      // Safe to call repeatedly without duplicating entries.
      registerBundledFontLicenses();

      final entries = <LicenseEntry>[];
      await for (final entry in LicenseRegistry.licenses) {
        entries.add(entry);
      }

      final noto = entries
          .where((e) => e.packages.contains('Noto Sans'))
          .toList();
      final droid = entries
          .where((e) => e.packages.contains('Droid Sans Fallback'))
          .toList();

      expect(noto, hasLength(1));
      expect(
        noto.single.paragraphs.map((p) => p.text).join('\n'),
        contains('SIL OPEN FONT LICENSE'),
      );
      expect(droid, hasLength(1));
      expect(
        droid.single.paragraphs.map((p) => p.text).join('\n'),
        contains('Apache License'),
      );
    },
  );

  testWidgets(
    'opens LicensesScreen from AboutLegalScreen and displays detail',
    (tester) async {
      registerBundledFontLicenses();
      await _pumpLocalized(tester, const AboutLegalScreen());

      expect(find.text('Open-source licences'), findsOneWidget);
      await tester.tap(find.text('Open-source licences'));
      await _settle(tester);

      expect(find.byType(LicensesScreen), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);

      final licensesList = find.descendant(
        of: find.byType(LicensesScreen),
        matching: find.byType(Scrollable),
      );
      final droidTile = find.text('Droid Sans Fallback');
      await tester.scrollUntilVisible(droidTile, 300, scrollable: licensesList);
      await tester.pumpAndSettle();
      expect(droidTile, findsOneWidget);

      final notoTile = find.text('Noto Sans');
      await tester.scrollUntilVisible(notoTile, 300, scrollable: licensesList);
      await tester.pumpAndSettle();
      expect(notoTile, findsOneWidget);

      await tester.tap(notoTile);
      await tester.pumpAndSettle();
      expect(find.textContaining('SIL OPEN FONT LICENSE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in kSupportedLocales) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'AboutLegalScreen and LicensesScreen render without overflow in '
          '${locale.toLanguageTag()} (${dark ? 'dark' : 'light'}, ${scale}x)',
          (tester) async {
            final l10n = lookupSafeAppLocalizations(locale);
            final theme = dark ? AppTheme.darkTheme() : AppTheme.lightTheme();

            await _pumpLocalized(
              tester,
              const AboutLegalScreen(),
              locale: locale,
              theme: theme,
              textScale: scale,
            );
            expect(find.text(l10n.aboutOpenSourceLicenses), findsOneWidget);
            expect(tester.takeException(), isNull);

            await _pumpLocalized(
              tester,
              const LicensesScreen(),
              locale: locale,
              theme: theme,
              textScale: scale,
            );
            expect(find.text(l10n.licensesTitle), findsOneWidget);
            expect(find.byType(CircularProgressIndicator), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
