import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/domain/localized_legal_content.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  test('buildSupportMailtoUri keeps %20 encoding, English headers, and intact non-Latin prompt', () {
    for (final locale in kSupportedLocales) {
      final l10n = lookupSafeAppLocalizations(locale);
      final uri = buildSupportMailtoUri(
        version: '1.0.0+1',
        os: 'android',
        prompt: l10n.legalEmailBodyPrompt,
      );
      expect(uri.scheme, 'mailto');
      expect(uri.query, isNot(contains('+')));
      expect(uri.query, contains('%20'));

      final params = <String, String>{};
      for (final part in uri.query.split('&')) {
        final idx = part.indexOf('=');
        params[Uri.decodeComponent(part.substring(0, idx))] =
            Uri.decodeComponent(part.substring(idx + 1));
      }
      expect(params['subject'], 'Coinpath - Privacy / Data Request');
      expect(params['body'], contains('App Version: 1.0.0+1'));
      expect(params['body'], contains('Policy version: $kLegalPolicyVersion'));
      expect(params['body'], contains('Device OS: android'));
      expect(params['body'], contains(l10n.legalEmailBodyPrompt));
    }
  });

  testWidgets('LegalDocumentView localizes last updated metadata date', (
    tester,
  ) async {
    const zhHans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    final l10n = lookupSafeAppLocalizations(zhHans);
    final expectedDate = DateText.longDate(
      kLegalLastUpdatedDate,
      locale: zhHans.toLanguageTag(),
    );

    await tester.pumpWidget(
      const MaterialApp(
        locale: zhHans,
        supportedLocales: kSupportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: LegalDocumentScreen(document: LegalDocuments.privacyPolicy),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(l10n.legalMeta(expectedDate, kLegalPolicyVersion)),
      findsOneWidget,
    );
    final englishDate = DateText.longDate(kLegalLastUpdatedDate, locale: 'en');
    expect(find.textContaining(englishDate), findsNothing);
  });

  test('English ARB legal copy matches canonical LegalDocuments verbatim', () {
    final en = lookupSafeAppLocalizations(const Locale('en'));

    void checkMatch(LegalDocument actual, LegalDocument expected) {
      expect(actual.id, expected.id);
      expect(actual.title, expected.title);
      expect(actual.summary, expected.summary);
      expect(actual.sections.length, expected.sections.length);
      for (var i = 0; i < actual.sections.length; i++) {
        expect(actual.sections[i].heading, expected.sections[i].heading);
        expect(actual.sections[i].paragraphs, expected.sections[i].paragraphs);
        expect(actual.sections[i].bullets, expected.sections[i].bullets);
      }
    }

    checkMatch(localizedPrivacyPolicy(en), LegalDocuments.privacyPolicy);
    checkMatch(localizedTermsOfService(en), LegalDocuments.termsOfService);
  });

  test(
    'Chinese scripts resolve to distinct Simplified vs Traditional legal copy',
    () {
      final zhCn = lookupSafeAppLocalizations(const Locale('zh', 'CN'));
      final zhMy = lookupSafeAppLocalizations(const Locale('zh', 'MY'));
      final zhTw = lookupSafeAppLocalizations(const Locale('zh', 'TW'));
      expect(
        localizedPrivacyPolicy(zhCn).summary,
        localizedPrivacyPolicy(zhMy).summary,
      );
      expect(
        localizedPrivacyPolicy(zhCn).summary,
        isNot(localizedPrivacyPolicy(zhTw).summary),
      );
      expect(
        localizedTermsOfService(zhCn).sections.first.heading,
        isNot(localizedTermsOfService(zhTw).sections.first.heading),
      );
    },
  );

  for (final locale in kSupportedLocales) {
    for (final dark in [false, true]) {
      for (final doc in [
        LegalDocuments.privacyPolicy,
        LegalDocuments.termsOfService,
      ]) {
        testWidgets(
          'LegalDocumentScreen(${doc.id}) renders localized copy in '
          '${locale.toLanguageTag()} (${dark ? 'dark' : 'light'}) at 2.0x text',
          (tester) async {
            tester.view.physicalSize = const Size(360, 640);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);

            final l10n = lookupSafeAppLocalizations(locale);
            final expected = localizedLegalDocument(doc, l10n);

            await tester.pumpWidget(
              MaterialApp(
                theme: dark ? AppTheme.darkTheme() : AppTheme.lightTheme(),
                locale: locale,
                supportedLocales: kSupportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                localeListResolutionCallback: resolveAppLocaleList,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2.0)),
                  child: child!,
                ),
                home: LegalDocumentScreen(document: doc),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text(expected.summary), findsOneWidget);
            await tester.scrollUntilVisible(
              find.text(expected.sections.first.heading),
              200,
              scrollable: find.byType(Scrollable),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.text(expected.sections.first.heading), findsOneWidget);
          },
        );
      }
    }
  }

  testWidgets(
    'updates legal copy and date live when locale changes mid-session',
    (tester) async {
      final localeNotifier = ValueNotifier<Locale>(const Locale('en'));
      addTearDown(localeNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<Locale>(
          valueListenable: localeNotifier,
          builder: (_, locale, _) => MaterialApp(
            theme: AppTheme.lightTheme(),
            locale: locale,
            supportedLocales: kSupportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            localeListResolutionCallback: resolveAppLocaleList,
            home: const LegalDocumentScreen(
              document: LegalDocuments.termsOfService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(LegalDocuments.termsOfService.summary), findsOneWidget);

      const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
      localeNotifier.value = zhHant;
      await tester.pumpAndSettle();
      final zhHantL10n = lookupSafeAppLocalizations(zhHant);
      expect(
        find.text(localizedTermsOfService(zhHantL10n).summary),
        findsOneWidget,
      );
      expect(
        find.text(
          zhHantL10n.legalMeta(
            DateText.longDate(
              kLegalLastUpdatedDate,
              locale: zhHant.toLanguageTag(),
            ),
            kLegalPolicyVersion,
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('showLegalSheet renders localized document body', (tester) async {
    const ms = Locale('ms');
    final msL10n = lookupSafeAppLocalizations(ms);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        locale: ms,
        supportedLocales: kSupportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        localeListResolutionCallback: resolveAppLocaleList,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () =>
                  showLegalSheet(context, LegalDocuments.privacyPolicy),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text(localizedPrivacyPolicy(msL10n).summary), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
