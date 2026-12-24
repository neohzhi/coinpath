import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/amount_expression.dart';

AmountExpression expr(List<(double, CalcOp)> parts) {
  var e = const AmountExpression();
  for (final p in parts) {
    e = e.push(p.$1, p.$2);
  }
  return e;
}

void main() {
  group('evaluate', () {
    test('no terms: just the current number', () {
      expect(const AmountExpression().evaluate(12.5), 12.5);
    });
    test('addition and subtraction', () {
      expect(expr([(12.5, CalcOp.add)]).evaluate(3), 15.5);
      expect(expr([(100, CalcOp.subtract)]).evaluate(25.5), 74.5);
    });
    test('multiplication and division', () {
      expect(expr([(12.5, CalcOp.multiply)]).evaluate(3), 37.5);
      expect(expr([(10, CalcOp.divide)]).evaluate(4), 2.5);
    });
    test('usual precedence: 2 + 3 x 4 = 14, not 20', () {
      expect(expr([(2, CalcOp.add), (3, CalcOp.multiply)]).evaluate(4), 14.0);
      expect(
        expr([(10, CalcOp.subtract), (6, CalcOp.divide)]).evaluate(3),
        8.0,
      );
    });
    test('division by zero is invalid, not infinity', () {
      expect(expr([(5, CalcOp.divide)]).evaluate(0), isNull);
    });
    test('results are rounded to cents (10 / 3)', () {
      expect(expr([(10, CalcOp.divide)]).evaluate(3), 3.33);
    });
    test('float noise is removed (0.1 + 0.2)', () {
      expect(expr([(0.1, CalcOp.add)]).evaluate(0.2), 0.3);
    });
    test('currencies without cents still evaluate', () {
      expect(expr([(1000, CalcOp.add)]).evaluate(250, decimals: 0), 1250.0);
      expect(expr([(100, CalcOp.divide)]).evaluate(3, decimals: 0), 33.0);
    });
    test('overflowing result returns null instead of locking the field', () {
      expect(expr([(100000000, CalcOp.multiply)]).evaluate(1000000), isNull);
    });
    test('a pending operator with 0 typed yet leaves the total unchanged', () {
      expect(expr([(12.5, CalcOp.add)]).evaluate(0), 12.5);
    });
  });

  group('editing', () {
    test('replacing the last operator keeps the number', () {
      final e = expr([(12.5, CalcOp.add)]).replaceLastOperator(CalcOp.multiply);
      expect(e.terms.single.value, 12.5);
      expect(e.terms.single.op, CalcOp.multiply);
      expect(
        const AmountExpression().replaceLastOperator(CalcOp.add).isEmpty,
        isTrue,
      );
    });
    test('withoutLast removes one step', () {
      final e = expr([(1, CalcOp.add), (2, CalcOp.add)]);
      expect(e.withoutLast.terms.length, 1);
      expect(e.withoutLast.withoutLast.isEmpty, isTrue);
      expect(const AmountExpression().withoutLast.isEmpty, isTrue);
    });
    test('it is immutable', () {
      final a = expr([(1, CalcOp.add)]);
      a.push(2, CalcOp.add);
      expect(a.terms.length, 1);
    });
  });

  group('describe', () {
    test('shown with symbols, spoken with words', () {
      final e = expr([(12.5, CalcOp.add), (3, CalcOp.multiply)]);
      String f(double v) => v.toStringAsFixed(2);
      expect(e.describe(f), '12.50 + 3.00 \u00D7');
      expect(e.describeSpoken(f), '12.50 plus 3.00 times');
    });
  });
}
