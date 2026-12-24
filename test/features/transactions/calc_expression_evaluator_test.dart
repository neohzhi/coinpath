import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/calc_expression_evaluator.dart';

double? e(String s) => CalcExpressionEvaluator.evaluate(s);

void main() {
  group('valid expressions', () {
    test('precedence and parentheses', () {
      expect(e('12 + 5 * 2'), 22.0);
      expect(e('(12 + 5) * 2'), 34.0);
      expect(e('100 - 25.5'), 74.5);
      expect(e('100/4/5'), 5.0);
      expect(e('2*3+4*5'), 26.0);
    });
    test('unicode and letter operators used by the UI chips', () {
      expect(e('6 \u00D7 7'), 42.0);
      expect(e('6 x 7'), 42.0);
      expect(e('6 X 7'), 42.0);
      expect(e('9 \u00F7 3'), 3.0);
    });
    test('unary signs', () {
      expect(e('-5 + 3'), -2.0);
      expect(e('5 * -3'), -15.0);
      expect(e('+5'), 5.0);
      expect(e('-(2+3)'), -5.0);
      expect(e('--5'), 5.0);
    });
    test('decimal comma keyboards', () {
      expect(e('12,50 + 1'), 13.5);
      expect(e('1.250,50 + 10'), 1260.5);
    });
    test('float noise is removed', () {
      expect(e('0.1 + 0.2'), 0.3);
    });
    test('plain number', () {
      expect(e('42'), 42.0);
      expect(e('  7.25  '), 7.25);
    });
  });

  group('invalid expressions return null (never a silently wrong number)', () {
    test('unknown characters (old code: "12a+3" -> 15)', () {
      expect(e('12a+3'), isNull);
      expect(e('5 \$ 3'), isNull);
    });
    test('implicit multiplication (old code: "2(3)" -> 3)', () {
      expect(e('2(3)'), isNull);
      expect(e('(2)(3)'), isNull);
    });
    test('dangling operators and empty input', () {
      expect(e('12 +'), isNull);
      expect(e('* 5'), isNull);
      expect(e(''), isNull);
      expect(e('   '), isNull);
    });
    test('unbalanced parentheses', () {
      expect(e('(2 + 3'), isNull);
      expect(e('2 + 3)'), isNull);
      expect(e('()'), isNull);
    });
    test('malformed numbers', () {
      expect(e('1.2.3'), isNull);
      expect(e('5 + 1.2.3'), isNull);
    });
    test('division by zero', () {
      expect(e('5/0'), isNull);
      expect(e('5/(2-2)'), isNull);
    });
    test('deep nesting does not overflow the stack', () {
      expect(e('${'(' * 500}1${')' * 500}'), isNull);
    });
  });
}
