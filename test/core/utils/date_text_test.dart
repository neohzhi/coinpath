import 'package:coinpath/core/utils/date_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    // The same call main() makes, so every language has date data.
    await initializeDateFormatting();
  });

  final afternoon = DateTime(2026, 11, 2, 14, 5);

  group('US English', () {
    test('writes dates without padding or fixed patterns', () {
      expect(DateText.date(afternoon, locale: 'en_US'), 'Nov 2, 2026');
      expect(DateText.longDate(afternoon, locale: 'en_US'), 'November 2, 2026');
      expect(DateText.shortDate(afternoon, locale: 'en_US'), 'Nov 2');
      expect(DateText.monthShort(afternoon, locale: 'en_US'), 'Nov');
      expect(DateText.monthLong(afternoon, locale: 'en_US'), 'November');
    });

    test('follows the 24-hour setting', () {
      expect(
        DateText.timeOf(afternoon, use24Hour: true, locale: 'en_US'),
        '14:05',
      );
      final twelve = DateText.timeOf(
        afternoon,
        use24Hour: false,
        locale: 'en_US',
      );
      expect(twelve, contains('2:05'));
      expect(twelve, contains('PM'));
    });
  });

  test('other languages change month names and the clock default', () {
    // November is spelled the same in English and Malay, March is not.
    final march = DateTime(2026, 3, 1);
    final malay = DateText.monthLong(march, locale: 'ms_MY');
    expect(malay, isNotEmpty);
    expect(malay, isNot(DateText.monthLong(march, locale: 'en_US')));
    expect(
      DateText.longDate(afternoon, locale: 'de_DE'),
      isNot(DateText.longDate(afternoon, locale: 'en_US')),
    );
    // German writes time on a 24-hour clock even when the phone has no
    // 24-hour switch on.
    expect(
      DateText.timeOf(afternoon, use24Hour: false, locale: 'de_DE'),
      isNot(contains('PM')),
    );
  });

  group('resolveLocale', () {
    test('keeps a locale that has data', () {
      expect(DateText.resolveLocale('en_US'), 'en_US');
      expect(DateText.resolveLocale('en_GB'), 'en_GB');
    });

    test('shortens a region with no data to its language', () {
      expect(DateText.resolveLocale('ms_MY'), 'ms');
      expect(DateText.resolveLocale('ms_XX'), 'ms');
    });

    test('falls back to US English for an unknown language', () {
      expect(DateText.resolveLocale('xx_YY'), 'en_US');
    });
  });

  testWidgets('time(context) reads the phone 24-hour setting', (tester) async {
    late String shown24;
    late String shown12;
    Widget probe(bool use24, void Function(String) out) => MediaQuery(
      data: MediaQueryData(alwaysUse24HourFormat: use24),
      child: Builder(
        builder: (context) {
          out(DateText.time(context, afternoon, locale: 'en_US'));
          return const SizedBox.shrink();
        },
      ),
    );

    await tester.pumpWidget(probe(true, (v) => shown24 = v));
    await tester.pumpWidget(probe(false, (v) => shown12 = v));

    expect(shown24, '14:05');
    expect(shown12, contains('PM'));
  });
}
