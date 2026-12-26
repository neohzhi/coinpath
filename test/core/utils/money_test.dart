// Run with: flutter test
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/utils/money.dart';

void main() {
  group('Money.parse', () {
    test('plain and decimal-dot', () {
      expect(Money.parse('1250'), 1250.0);
      expect(Money.parse('1250.50'), 1250.5);
      expect(Money.parse('.5'), 0.5);
    });

    test(
      'decimal comma (the old tryParse() ?? 0.0 bug turned these into 0)',
      () {
        expect(Money.parse('1250,50'), 1250.5);
        expect(Money.parse('12,5'), 12.5);
        expect(Money.parse('0,99'), 0.99);
      },
    );

    test('thousands separators', () {
      expect(Money.parse('1,250.50'), 1250.5);
      expect(Money.parse('1.250,50'), 1250.5);
      expect(Money.parse('1,234'), 1234.0);
      expect(Money.parse('1,234,567'), 1234567.0);
      expect(Money.parse('1.234.567'), 1234567.0);
      expect(Money.parse('1 250,50'), 1250.5);
    });

    test('symbols, signs, accounting negatives', () {
      expect(Money.parse('\$5'), 5.0);
      expect(Money.parse('RM 12.30'), 12.3);
      expect(Money.parse('12.30 EUR'), 12.3);
      expect(Money.parse('-3.2'), -3.2);
      expect(Money.parse('\u22123.2'), -3.2);
      expect(Money.parse('(45.00)'), -45.0);
      expect(Money.parse(r'$-45.00'), -45.0);
      expect(Money.parse('RM -12.50'), -12.5);
      expect(Money.parse('USD -100.00'), -100.0);
      expect(Money.parse('45.00-'), -45.0);
    });

    test('rejects garbage instead of guessing', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('   '), isNull);
      expect(Money.parse(null), isNull);
      expect(Money.parse('abc'), isNull);
      expect(Money.parse('12abc34'), isNull);
      expect(Money.parse('1.2.3'), isNull);
      expect(Money.parse('1,2,3'), isNull);
      expect(Money.parse('12-3'), isNull);
      expect(Money.parse('--5'), isNull);
      expect(Money.parse('(-45.00)'), isNull);
      expect(Money.parse('Order 99'), isNull);
      expect(Money.parse('Room 101'), isNull);
    });
  });

  group('Money.round2', () {
    test('removes binary float noise', () {
      expect(Money.round2(0.1 + 0.2), 0.3);
      expect(Money.round2(100.0 - 33.33 - 33.33 - 33.34), 0.0);
    });
    test('non-finite becomes 0 and never -0.0', () {
      expect(Money.round2(double.nan), 0.0);
      expect(Money.round2(double.infinity), 0.0);
      expect(Money.round2(1e308), 0.0);
      expect(Money.round2(-0.001).isNegative, isFalse);
      expect(Money.toMinor(1e308), 0);
      expect(Money.formatGrouped(double.nan), '0.00');
      expect(Money.formatGrouped(double.infinity, decimals: 0), '0');
      expect(Money.formatGrouped(1e22), isNotEmpty);
    });
  });

  group('Money.splitEvenly', () {
    test('shares always add up to the total (100 / 3)', () {
      final shares = Money.splitEvenly(100, 3);
      expect(shares, [33.34, 33.33, 33.33]);
      expect(Money.round2(shares.fold(0.0, (a, b) => a + b)), 100.0);
    });
    test('exact division', () {
      expect(Money.splitEvenly(90, 3), [30.0, 30.0, 30.0]);
    });
    test('one cent between many people', () {
      final shares = Money.splitEvenly(0.01, 3);
      expect(shares, [0.01, 0.0, 0.0]);
    });
    test('zero or negative participants and zero-decimal currencies', () {
      expect(Money.splitEvenly(10, 0), isEmpty);
      expect(Money.splitEvenly(double.infinity, 3), isEmpty);
      expect(Money.splitEvenly(100, 3, decimals: 0), [34.0, 33.0, 33.0]);
    });
  });

  group('Money.parse bare punctuation', () {
    test('returns null for inputs containing no digits', () {
      expect(Money.parse('.'), isNull);
      expect(Money.parse(','), isNull);
      expect(Money.parse(r'$.'), isNull);
      expect(Money.parseUnsigned('.'), isNull);
      expect(Money.parseUnsigned(','), isNull);
    });
  });
}
