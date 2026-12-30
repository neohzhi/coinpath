import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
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
}
