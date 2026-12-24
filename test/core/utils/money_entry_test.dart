import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/utils/money_entry.dart';

/// What the field shows after the user presses one key.
String key(
  String shown,
  String typed, {
  int decimals = 2,
  bool signed = false,
  bool optional = false,
}) =>
    MoneyEntry.reformat(
      '$shown$typed',
      decimals: decimals,
      allowNegative: signed,
      optional: optional,
    ) ??
    shown;

/// Presses a sequence of keys starting from the default "0.00".
String typeAll(
  String keys, {
  String start = '0.00',
  int decimals = 2,
  bool signed = false,
  bool optional = false,
}) {
  var shown = start;
  for (final k in keys.split('')) {
    shown = key(
      shown,
      k,
      decimals: decimals,
      signed: signed,
      optional: optional,
    );
  }
  return shown;
}

void main() {
  group('typing from the right (the requested behaviour)', () {
    test('"60" shows 0.60 and "3" shows 0.03', () {
      expect(typeAll('60'), '0.60');
      expect(typeAll('3'), '0.03');
    });

    test('digit by digit', () {
      var s = '0.00';
      s = key(s, '6');
      expect(s, '0.06');
      s = key(s, '0');
      expect(s, '0.60');
      s = key(s, '5');
      expect(s, '6.05');
      s = key(s, '0');
      expect(s, '60.50');
      s = key(s, '0');
      expect(s, '605.00');
    });

    test('thousands separators appear as the number grows', () {
      expect(typeAll('123456'), '1,234.56');
      expect(typeAll('123456789'), '1,234,567.89');
    });

    test('leading zeros never accumulate', () {
      expect(typeAll('0000'), '0.00');
      expect(typeAll('00012'), '0.12');
    });

    test('it starts at 0.00', () => expect(MoneyEntry.textFor(null), '0.00'));
  });

  group('backspace', () {
    // Backspace at the end of the text removes the last character; the digits that are left are re-read.
    String back(String shown) =>
        MoneyEntry.reformat(shown.substring(0, shown.length - 1))!;

    test('drops the last digit and shifts right', () {
      expect(back('0.60'), '0.06');
      expect(back('0.06'), '0.00');
      expect(back('1,234.56'), '123.45');
    });
    test('on zero it stays zero', () => expect(back('0.00'), '0.00'));
  });

  group('limits and junk', () {
    test('at most 12 digits: the 13th is rejected and the text stays', () {
      final full = typeAll('999999999999'); // 9,999,999,999.99
      expect(full, '9,999,999,999.99');
      expect(MoneyEntry.reformat('${full}1'), isNull);
      expect(key(full, '1'), full);
    });

    test('letters, symbols and pasted currency text are ignored', () {
      expect(MoneyEntry.reformat('RM 1,234.56'), '1,234.56');
      expect(MoneyEntry.reformat('abc'), '0.00');
      expect(MoneyEntry.reformat('12.5.7!'), '12.57');
    });

    test('digits typed in other scripts are understood (Arabic-Indic, Persian, full-width)', () {
      expect(MoneyEntry.reformat('\u0661\u0662\u0663'), '1.23'); // ١٢٣
      expect(MoneyEntry.reformat('\u06F4\u06F5'), '0.45'); // ۴۵
      expect(MoneyEntry.reformat('\uFF11\uFF10\uFF10'), '1.00'); // １００
    });
  });

  group('currencies without cents (JPY, KRW, IDR ...)', () {
    test('digits are whole units', () {
      expect(typeAll('5', start: '0', decimals: 0), '5');
      expect(typeAll('1234567', start: '0', decimals: 0), '1,234,567');
      expect(MoneyEntry.textFor(null, decimals: 0), '0');
      expect(MoneyEntry.toAmount('1,234,567', decimals: 0), 1234567.0);
    });
  });

  group('signed fields (account balance, rollover)', () {
    test('a minus sign makes it negative and typing it again flips back', () {
      var s = '0.00';
      s = key(s, '5', signed: true);
      expect(s, '0.05');
      s = key(s, '-', signed: true);
      expect(s, '-0.05');
      s = key(s, '0', signed: true);
      expect(s, '-0.50');
      s = key(s, '-', signed: true);
      expect(s, '0.50');
    });

    test('a leading minus survives while no digit is typed yet', () {
      expect(typeAll('-', signed: true), '-0.00');
      expect(typeAll('-25', signed: true), '-0.25');
    });

    test('fields that do not allow negatives ignore the minus', () {
      expect(typeAll('-5'), '0.05');
    });

    test('unicode minus counts too', () {
      expect(MoneyEntry.reformat('\u22121234', allowNegative: true), '-12.34');
    });
  });

  group('optional fields (filter min/max): empty means "no value"', () {
    test('zero shows as an empty box', () {
      expect(MoneyEntry.textFor(null, optional: true), '');
      expect(MoneyEntry.reformat('0.00', optional: true), '');
      expect(typeAll('0', start: '', optional: true), '');
    });
    test('typing starts from the right as usual, and backspacing to zero empties it again', () {
      expect(typeAll('5', start: '', optional: true), '0.05');
      expect(typeAll('50', start: '', optional: true), '0.50');
      expect(MoneyEntry.reformat('0.0', optional: true), '');
    });
  });

  group('reading and writing amounts', () {
    test('toAmount', () {
      expect(MoneyEntry.toAmount('1,234.56'), 1234.56);
      expect(MoneyEntry.toAmount('-0.05'), -0.05);
      expect(MoneyEntry.toAmount('0.00'), 0.0);
      expect(MoneyEntry.toAmount(''), isNull);
      expect(MoneyEntry.toAmount('-0.00'), 0.0); // never -0.0
    });

    test('textFor rounds to the currency precision and groups', () {
      expect(MoneyEntry.textFor(1234.5), '1,234.50');
      expect(MoneyEntry.textFor(0.1 + 0.2), '0.30');
      expect(MoneyEntry.textFor(-5), '-5.00');
      expect(MoneyEntry.textFor(1234.5, decimals: 0), '1,235');
    });

    test('what you type is exactly what is read back (round trip)', () {
      for (final keys in ['1', '99', '12345', '9999999', '100']) {
        final shown = typeAll(keys);
        expect(MoneyEntry.textFor(MoneyEntry.toAmount(shown)), shown);
      }
    });

    test(
      'exactness: amounts come from integers, never from float arithmetic',
      () {
        expect(MoneyEntry.toAmount(typeAll('1')), 0.01);
        expect(MoneyEntry.toAmount(typeAll('29')), 0.29);
        expect(MoneyEntry.toAmount(typeAll('1999')), 19.99);
      },
    );

    test('large imported balances (>12 digits) round-trip in toAmount', () {
      expect(MoneyEntry.toAmount('1,234,567,890,123.45'), 1234567890123.45);
      expect(MoneyEntry.textFor(double.infinity), '0.00');
      expect(MoneyEntry.textFor(double.nan, optional: true), '');
    });
  });
}
