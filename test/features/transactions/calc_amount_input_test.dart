import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/amount_expression.dart';
import 'package:coinpath/features/transactions/presentation/widgets/amount_expression_controller.dart';
import 'package:coinpath/features/transactions/presentation/widgets/calc_amount_input.dart';

import '../../support/money_input_harness.dart';

void main() {
  group('CalcAmountInput (wallet-style calculator)', () {
    Future<AmountExpressionController> pumpCalc(
      WidgetTester tester, {
      List<double>? reported,
    }) async {
      final c = AmountExpressionController();
      await pumpMoneyInput(
        tester,
        CalcAmountInput(
          controller: c,
          currencySymbol: r'$',
          onAmountChanged: (v) => reported?.add(v),
        ),
      );
      return c;
    }

    Future<void> type(
      WidgetTester tester,
      AmountExpressionController c,
      String digits,
    ) async {
      for (final k in digits.split('')) {
        await pressKey(tester, c, k);
      }
    }

    testWidgets('12.50 + 3.00 = 15.50', (tester) async {
      final reported = <double>[];
      final c = await pumpCalc(tester, reported: reported);
      await type(tester, c, '1250');
      expect(c.text, '12.50');

      await tester.tap(find.text('+'));
      await tester.pump();
      expect(c.text, '0.00'); // ready for the next number
      expect(find.text('12.50 +'), findsOneWidget);

      await type(tester, c, '300');
      expect(c.total, 15.5);
      expect(find.textContaining('15.50'), findsWidgets);
      expect(reported.last, 15.5);

      await tester.tap(find.text('='));
      await tester.pump();
      expect(c.text, '15.50');
      expect(c.hasExpression, isFalse);
    });

    testWidgets('multiplication uses normal precedence', (tester) async {
      final c = await pumpCalc(tester);
      await type(tester, c, '200');
      await tester.tap(find.text('+'));
      await tester.pump();
      await type(tester, c, '300');
      await tester.tap(find.text('\u00D7'));
      await tester.pump();
      await type(tester, c, '400');
      expect(c.total, 14.0); // 2 + 3 x 4
    });

    testWidgets(
      'division by zero is reported as invalid and reports 0 to the form',
      (tester) async {
        final reported = <double>[];
        final c = await pumpCalc(tester, reported: reported);
        await type(tester, c, '500');
        await tester.tap(find.text('\u00F7'));
        await tester.pump();
        expect(c.total, isNull); // 5 / 0.00
        expect(find.text('Invalid calculation'), findsOneWidget);
        expect(reported.last, 0.0);
      },
    );

    testWidgets('undo puts the last number back', (tester) async {
      final c = await pumpCalc(tester);
      await type(tester, c, '1250');
      await tester.tap(find.text('+'));
      await tester.pump();
      await tester.tap(find.byTooltip('Remove the last step'));
      await tester.pump();
      expect(c.text, '12.50');
      expect(c.hasExpression, isFalse);
    });

    testWidgets(
      'tapping a different operator right after one just switches it',
      (tester) async {
        final c = await pumpCalc(tester);
        await type(tester, c, '1000');
        await tester.tap(find.text('+'));
        await tester.tap(find.text('\u2212'));
        await tester.pump();
        expect(c.expression.terms.length, 1);
        expect(c.expression.terms.single.op, CalcOp.subtract);
      },
    );

    testWidgets('quick-add chips add to the number being typed', (
      tester,
    ) async {
      final c = await pumpCalc(tester);
      await type(tester, c, '60'); // 0.60
      await tester.tap(find.text('+10'));
      await tester.pump();
      expect(c.text, '10.60');
    });

    testWidgets(
      'setting an amount from outside (a template) discards a calculation',
      (tester) async {
        final c = await pumpCalc(tester);
        await type(tester, c, '500');
        await tester.tap(find.text('+'));
        await tester.pump();
        c.setAmount(7.25);
        await tester.pump();
        expect(c.hasExpression, isFalse);
        expect(c.text, '7.25');
      },
    );

    testWidgets(
      'negative result and overflow equals() do not corrupt or lock field',
      (tester) async {
        final c = await pumpCalc(tester);
        await type(tester, c, '1000'); // 10.00
        await tester.tap(find.text('\u2212'));
        await tester.pump();
        await type(tester, c, '2500'); // 25.00
        expect(c.equals(), isFalse);
        expect(c.hasExpression, isTrue);

        c.reset();
        c.setAmount(9999999999.99);
        await tester.pump();
        c.addAmount(500); // would overflow 12 digits: ignored
        await tester.pump();
        expect(c.text, '9,999,999,999.99');
      },
    );

    testWidgets(
      'quick-add chips preserve active calculation, negative result formats cleanly, and equals notifies once',
      (tester) async {
        final c = await pumpCalc(tester);
        var notifications = 0;
        c.addListener(() => notifications++);

        await type(tester, c, '2500'); // 25.00
        notifications = 0;
        await tester.tap(find.text('+'));
        await tester.pump();
        expect(notifications, 1);

        await tester.tap(find.text('+10'));
        await tester.pump();
        expect(c.hasExpression, isTrue);
        expect(c.total, 35.0);

        // equals() when result equals displayed text still notifies listeners
        c.reset();
        await type(tester, c, '1000'); // 10.00
        await tester.tap(find.text('\u2212'));
        await tester.pump();
        await type(tester, c, '500'); // 5.00
        notifications = 0;
        expect(c.equals(), isTrue);
        await tester.pump();
        expect(c.hasExpression, isFalse);
        expect(c.text, '5.00');
        expect(notifications, 1);

        // Negative result formats sign before currency symbol and disables '='
        c.reset();
        await type(tester, c, '1000'); // 10.00
        await tester.tap(find.text('\u2212'));
        await tester.pump();
        await type(tester, c, '2500'); // 25.00
        await tester.pump();
        expect(find.text(r'-$15.00'), findsOneWidget);
        expect(find.text(r'$-15.00'), findsNothing);
        final eqChip = tester.widget<ActionChip>(
          find.widgetWithText(ActionChip, '='),
        );
        expect(eqChip.onPressed, isNull);
      },
    );
  });
}
