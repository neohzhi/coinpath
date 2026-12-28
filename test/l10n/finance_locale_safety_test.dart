import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('Language vs Currency decoupling', () {
    for (final (code, symbol, decimals) in const [
      ('MYR', 'RM', 2),
      ('EUR', '€', 2),
      ('JPY', '¥', 0),
    ]) {
      test(
        'switching across all 5 locales preserves $code ($symbol)',
        () async {
          final repo = InMemoryLedgerRepository();
          final data = await AppBootstrap.load(repo, firstRunSeed: true);
          final container = ProviderContainer(
            overrides: [
              ledgerRepositoryProvider.overrideWithValue(repo),
              initialAppDataProvider.overrideWithValue(data),
              initialLocaleOverrideProvider.overrideWithValue(null),
              initialSystemLocalesProvider.overrideWithValue(const [
                Locale('en'),
              ]),
            ],
          );
          addTearDown(container.dispose);

          container
              .read(appControllerProvider.notifier)
              .setCurrency(code, symbol);

          for (final locale in [...kSupportedLocales, null]) {
            await container
                .read(localeControllerProvider.notifier)
                .setLocale(locale);
            final appData = container.read(appControllerProvider);
            final money = container.read(moneyProvider);
            expect(appData.currency, code);
            expect(appData.currencySymbol, symbol);
            expect(money.code, code);
            expect(money.symbol, symbol);
            expect(money.decimals, decimals);
            expect(
              money.format(1234.56, hideInPrivacy: false),
              startsWith(symbol),
            );
          }
        },
      );
    }

    test('MoneyFormat updates grouping per locale without altering symbol', () {
      const taFormat = MoneyFormat(code: 'MYR', symbol: 'RM', locale: 'ta');
      const enFormat = MoneyFormat(code: 'MYR', symbol: 'RM', locale: 'en');
      expect(taFormat.format(123456.78, hideInPrivacy: false), 'RM1,23,456.78');
      expect(enFormat.format(123456.78, hideInPrivacy: false), 'RM123,456.78');
    });
  });

  group('Safe numeric parsing across localized scripts & separators', () {
    test('parses standard, Indian/Tamil grouping, full-width, and localized digits', () {
      expect(Money.parse('1,23,456.78'), 123456.78);
      expect(Money.parse('123,456.78'), 123456.78);
      expect(Money.parse('１２３４．５６'), 1234.56);
      expect(Money.parse('௧௨௩௪.௫௬'), 1234.56);
      expect(Money.parse('١٢٣٤.٥٦'), 1234.56);
      expect(Money.parse('١٢٣٤٫٥٦'), 1234.56);
      expect(Money.parse('۱٬۲۳۴.۵۶'), 1234.56);
      expect(Money.parse('－４２．５０'), -42.50);
      expect(Money.parse('12,34'), 12.34);
      expect(Money.parseUnsigned('1,23,456.78'), 123456.78);
      expect(Money.parse('invalid'), isNull);
    });
  });

  group('Date localization across all 5 locales', () {
    test('produces distinct localized dates including zh-Hans vs zh-Hant', () {
      final sample = DateTime(2026, 11, 2);
      final outputs = <String, String>{
        for (final locale in kSupportedLocales)
          locale.toLanguageTag(): DateText.longDate(
            sample,
            locale: locale.toLanguageTag(),
          ),
      };
      expect(outputs['en'], isNot(equals(outputs['ms'])));
      expect(outputs['ms'], isNot(equals(outputs['ta'])));
      expect(outputs['en'], isNot(equals(outputs['zh-Hans'])));
      expect(outputs['zh-Hans'], isNotEmpty);
      expect(outputs['zh-Hant'], isNotEmpty);
      // Confirm Traditional vs Simplified Chinese month/day formatting succeeds.
      expect(DateText.monthLong(sample, locale: 'zh-Hans'), isNotEmpty);
      expect(DateText.monthLong(sample, locale: 'zh-Hant'), isNotEmpty);
      expect(
        DateText.date(sample, locale: 'ta'),
        isNot(equals(DateText.date(sample, locale: 'en'))),
      );
    });
  });

  group('Database & Category isolation', () {
    test('localizes all 12 default categories and preserves custom/renamed names', () {
      for (final locale in kSupportedLocales) {
        final l10n = lookupSafeAppLocalizations(locale);
        for (final entry in kDefaultCategoryCanonicalNames.entries) {
          final defCat = Category(
            id: entry.key,
            name: entry.value,
            iconCode: 0,
            colorValue: 0xFF000000,
            isDefault: true,
          );
          final display = localizedCategoryName(defCat, l10n);
          expect(display, isNotEmpty);
          if (locale != const Locale('en')) {
            expect(
              display,
              isNot(equals(entry.value)),
              reason:
                  '${entry.key} should be translated for ${locale.toLanguageTag()}',
            );
          }

          // Renamed default category must stay verbatim.
          final renamed = defCat.copyWith(name: 'My Custom Lunch');
          expect(localizedCategoryName(renamed, l10n), 'My Custom Lunch');

          // Non-default category with same text must stay verbatim.
          final userCat = Category(
            id: 'custom_${entry.key}',
            name: entry.value,
            iconCode: 0,
            colorValue: 0xFF000000,
            isDefault: false,
          );
          expect(localizedCategoryName(userCat, l10n), entry.value);
        }
      }
    });
  });
}
