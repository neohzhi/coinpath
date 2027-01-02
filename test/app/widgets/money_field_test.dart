import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/widgets/money_field.dart';

import '../../support/money_input_harness.dart';

/// Presses backspace: the last character of the shown text disappears.
Future<void> _backspace(WidgetTester tester, MoneyEditingController c) async {
  await tester.enterText(
    find.byType(TextField).first,
    c.text.substring(0, c.text.length - 1),
  );
  await tester.pump();
}

void main() {
  group('MoneyField', () {
    testWidgets('starts at 0.00 and digits enter from the right', (
      tester,
    ) async {
      final c = MoneyEditingController();
      await pumpMoneyInput(tester, MoneyField(controller: c, label: 'Amount'));
      expect(c.text, '0.00');

      await pressKey(tester, c, '6');
      expect(c.text, '0.06');
      await pressKey(tester, c, '0');
      expect(c.text, '0.60'); // "60" -> 0.60
      expect(c.amount, 0.6);

      await _backspace(tester, c);
      expect(c.text, '0.06');
    });

    testWidgets('typing 3 shows 0.03', (tester) async {
      final c = MoneyEditingController();
      await pumpMoneyInput(tester, MoneyField(controller: c));
      await pressKey(tester, c, '3');
      expect(c.text, '0.03');
    });

    testWidgets('large numbers get thousands separators', (tester) async {
      final c = MoneyEditingController();
      await pumpMoneyInput(tester, MoneyField(controller: c));
      for (final k in '123456'.split('')) {
        await pressKey(tester, c, k);
      }
      expect(c.text, '1,234.56');
      expect(c.amount, 1234.56);
    });

    testWidgets('the currency symbol comes from settings', (tester) async {
      await pumpMoneyInput(
        tester,
        MoneyField(controller: MoneyEditingController()),
        currency: 'MYR',
        currencySymbol: 'RM',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.prefixText,
        'RM ',
      );
    });

    testWidgets('currencies without cents have no decimals', (tester) async {
      final c = MoneyEditingController(decimals: 0);
      await pumpMoneyInput(
        tester,
        MoneyField(controller: c),
        currency: 'JPY',
        currencySymbol: '¥',
      );
      expect(c.text, '0');
      await pressKey(tester, c, '5');
      await pressKey(tester, c, '0');
      expect(c.text, '50');
    });

    testWidgets(
      'optional: empty with a grey 0.00 hint, and a clear button once filled',
      (tester) async {
        final c = MoneyEditingController(optional: true);
        await pumpMoneyInput(
          tester,
          MoneyField(controller: c, label: 'Minimum'),
        );
        expect(c.text, '');
        expect(c.amount, isNull);
        expect(find.byTooltip('Clear Minimum'), findsNothing);

        await pressKey(tester, c, '5');
        expect(c.text, '0.05');
        await tester.tap(find.byTooltip('Clear Minimum'));
        await tester.pump();
        expect(c.text, '');
        expect(c.amount, isNull);
      },
    );

    testWidgets('signed: the +/- button and the minus key both work', (
      tester,
    ) async {
      final c = MoneyEditingController(allowNegative: true);
      await pumpMoneyInput(tester, MoneyField(controller: c, label: 'Balance'));
      await pressKey(tester, c, '5');
      await pressKey(tester, c, '0');
      expect(c.text, '0.50');

      await tester.tap(find.byTooltip('Make negative'));
      await tester.pump();
      expect(c.text, '-0.50');
      expect(c.amount, -0.5);

      await tester.tap(find.byTooltip('Make positive'));
      await tester.pump();
      expect(c.text, '0.50');

      await pressKey(tester, c, '-');
      expect(c.text, '-0.50');
    });

    testWidgets('a 13th digit is ignored', (tester) async {
      final c = MoneyEditingController();
      await pumpMoneyInput(tester, MoneyField(controller: c));
      for (final k in '999999999999'.split('')) {
        await pressKey(tester, c, k);
      }
      final full = c.text;
      await pressKey(tester, c, '1');
      expect(c.text, full);
    });

    testWidgets('it has an accessible label', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpMoneyInput(
          tester,
          MoneyField(
            controller: MoneyEditingController(),
            label: 'Spending limit',
          ),
        );
        expect(find.bySemanticsLabel(RegExp('Spending limit')), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });
}
