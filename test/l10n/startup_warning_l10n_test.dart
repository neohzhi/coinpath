import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/main_scaffold.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  test(
    'localizedLoadWarning translates collection and count in all 5 locales',
    () {
      final en = lookupSafeAppLocalizations(const Locale('en'));
      for (final locale in kSupportedLocales) {
        final l10n = lookupSafeAppLocalizations(locale);
        final one = localizedLoadWarning(
          const LoadWarning(collectionKey: 'billSplits', count: 1),
          l10n,
        );
        final many = localizedLoadWarning(
          const LoadWarning(collectionKey: 'goals', count: 3),
          l10n,
        );
        expect(one.trim(), isNotEmpty);
        expect(many, contains('3'));
        if (locale.languageCode != 'en') {
          expect(
            one,
            isNot(
              localizedLoadWarning(
                const LoadWarning(collectionKey: 'billSplits', count: 1),
                en,
              ),
            ),
          );
        }
      }
    },
  );

  testWidgets('MainScaffold displays localized startup warning once in Malay', (
    tester,
  ) async {
    const warning = LoadWarning(collectionKey: 'goals', count: 2);
    final ms = lookupSafeAppLocalizations(const Locale('ms'));
    final container = ProviderContainer(
      overrides: [
        ledgerRepositoryProvider.overrideWithValue(InMemoryLedgerRepository()),
        initialAppDataProvider.overrideWithValue(
          AppData(startupWarnings: const [warning]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('ms'),
          supportedLocales: kSupportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: MainScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(localizedLoadWarning(warning, ms)), findsOneWidget);
  });
}
