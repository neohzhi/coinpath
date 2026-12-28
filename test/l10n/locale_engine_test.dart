import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  group('resolveAppLocaleList', () {
    const cases = <(List<Locale>?, Locale)>[
      (
        [Locale('zh', 'MY')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      ),
      (
        [Locale('zh', 'SG')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      ),
      (
        [Locale('zh', 'CN')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      ),
      (
        [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'TW',
          ),
        ],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      ),
      (
        [Locale('zh', 'TW')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      (
        [Locale('zh', 'HK')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      (
        [Locale('zh', 'MO')],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      (
        [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'CN',
          ),
        ],
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      ([Locale('ms', 'SG')], Locale('ms')),
      ([Locale('ms', 'MY')], Locale('ms')),
      ([Locale('en', 'MY')], Locale('en')),
      ([Locale('en', 'GB')], Locale('en')),
      ([Locale('ta', 'SG')], Locale('ta')),
      ([Locale('ta', 'MY')], Locale('ta')),
      ([Locale('ta', 'IN')], Locale('ta')),
      ([Locale('fr', 'FR')], Locale('en')),
      ([Locale('fr', 'FR'), Locale('ta', 'SG')], Locale('ta')),
      ([], Locale('en')),
      (null, Locale('en')),
    ];

    for (final (input, expected) in cases) {
      test('$input -> ${expected.toLanguageTag()}', () {
        expect(resolveAppLocaleList(input, kSupportedLocales), expected);
      });
    }
  });

  group('tryParseStoredLocale and parseAndResolve', () {
    test('parses valid canonical and legacy tags', () {
      expect(tryParseStoredLocale('en'), const Locale('en'));
      expect(tryParseStoredLocale('ms'), const Locale('ms'));
      expect(tryParseStoredLocale('ta'), const Locale('ta'));
      expect(
        tryParseStoredLocale('zh-Hans'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      );
      expect(
        tryParseStoredLocale('zh_Hans'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      );
      expect(
        tryParseStoredLocale('zh-Hant'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        tryParseStoredLocale('zh_Hant'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        tryParseStoredLocale('zh'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      );
    });

    test('corrupt or wrong-type values fall back silently to null', () {
      for (final raw in <Object?>[
        null,
        '',
        '   ',
        'xx_BAD',
        'ja',
        'zh-XYZ',
        123,
        true,
        <String>['en'],
      ]) {
        expect(tryParseStoredLocale(raw), isNull, reason: 'raw=$raw');
        final result = LocaleController.parseAndResolve(raw, const [
          Locale('ms', 'MY'),
        ]);
        expect(result.overrideLocale, isNull);
        expect(result.resolvedLocale, const Locale('ms'));
      }
    });
  });

  group('LocaleController lifecycle and persistence', () {
    test('System Default reacts to live OS locale changes', () async {
      final repo = InMemoryLedgerRepository();
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialLocaleOverrideProvider.overrideWithValue(null),
          initialSystemLocalesProvider.overrideWithValue(const [
            Locale('en', 'MY'),
          ]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(localeControllerProvider).isSystemDefault, isTrue);
      expect(container.read(resolvedLocaleProvider), const Locale('en'));

      container.read(localeControllerProvider.notifier).onSystemLocalesChanged(
        const [Locale('ta', 'SG')],
      );
      expect(container.read(resolvedLocaleProvider), const Locale('ta'));

      container.read(localeControllerProvider.notifier).onSystemLocalesChanged(
        const [Locale('zh', 'TW')],
      );
      expect(
        container.read(resolvedLocaleProvider),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
    });

    test(
      'explicit override persists, ignores OS changes, and clears back',
      () async {
        final repo = InMemoryLedgerRepository();
        final container = ProviderContainer(
          overrides: [
            ledgerRepositoryProvider.overrideWithValue(repo),
            initialLocaleOverrideProvider.overrideWithValue(null),
            initialSystemLocalesProvider.overrideWithValue(const [
              Locale('en', 'MY'),
            ]),
          ],
        );
        addTearDown(container.dispose);

        const zhHans = Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
        );
        await container
            .read(localeControllerProvider.notifier)
            .setLocale(zhHans);

        expect(container.read(localeOverrideProvider), zhHans);
        expect(container.read(resolvedLocaleProvider), zhHans);
        expect(await repo.getSetting(SettingKeys.locale), 'zh-Hans');

        // OS locale changes must NOT override an explicit user selection.
        container
            .read(localeControllerProvider.notifier)
            .onSystemLocalesChanged(const [Locale('ms', 'MY')]);
        expect(container.read(resolvedLocaleProvider), zhHans);

        // Cold-boot preload reads back exact stored override.
        final reloaded = await LocaleController.loadStoredOverride(repo);
        expect(reloaded, zhHans);

        // Clearing returns to System Default and follows latest OS locale.
        await container.read(localeControllerProvider.notifier).setLocale(null);
        expect(container.read(localeOverrideProvider), isNull);
        expect(container.read(resolvedLocaleProvider), const Locale('ms'));
        expect(await repo.getSetting(SettingKeys.locale), '');
      },
    );

    test('corrupt stored setting silently falls back on cold boot', () async {
      final repo = InMemoryLedgerRepository();
      await repo.setSetting(SettingKeys.locale, 'not-a-locale!!');
      expect(await LocaleController.loadStoredOverride(repo), isNull);
    });

    test('loadFromRaw recovers gracefully without throwing', () {
      final repo = InMemoryLedgerRepository();
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialLocaleOverrideProvider.overrideWithValue(const Locale('ms')),
          initialSystemLocalesProvider.overrideWithValue(const [
            Locale('ta', 'MY'),
          ]),
        ],
      );
      addTearDown(container.dispose);

      container.read(localeControllerProvider.notifier).loadFromRaw(12345);
      expect(container.read(localeOverrideProvider), isNull);
      expect(container.read(resolvedLocaleProvider), const Locale('ta'));
    });
  });

  group('lookupSafeAppLocalizations and native platform parity', () {
    test('resolves all supported and regional/unsupported locales safely', () {
      final zhHans = lookupSafeAppLocalizations(const Locale('zh', 'CN'));
      final zhHant = lookupSafeAppLocalizations(const Locale('zh', 'TW'));
      expect(zhHans.navHome, isNotEmpty);
      expect(zhHant.navHome, isNotEmpty);
      expect(
        zhHans.onboardingGetStarted,
        isNot(equals(zhHant.onboardingGetStarted)),
      );
      expect(
        lookupSafeAppLocalizations(const Locale('fr', 'FR')).appTitle,
        'Coinpath',
      );
      expect(lookupSafeAppLocalizations(null).appTitle, 'Coinpath');
    });

    test('l10n_untranslated.json has zero untranslated messages', () {
      final file = File('l10n_untranslated.json');
      expect(file.existsSync(), isTrue);
      final parsed =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      expect(parsed, isEmpty);
    });

    test('Android and iOS locale configs list all 5 supported tags', () {
      const expectedTags = ['en', 'ms', 'ta', 'zh-Hans', 'zh-Hant'];

      final androidXml = File('android/app/src/main/res/xml/locales_config.xml')
          .readAsStringSync();
      for (final tag in expectedTags) {
        expect(androidXml, contains('android:name="$tag"'));
      }

      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('android:localeConfig="@xml/locales_config"'));

      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, isNot(contains('generateLocaleConfig = true')));

      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('<key>CFBundleLocalizations</key>'));
      for (final tag in expectedTags) {
        expect(plist, contains('<string>$tag</string>'));
      }
    });
  });
}
