import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../support/in_memory_ledger_repository.dart';

Future<void> _pumpCurrency(
  WidgetTester tester,
  Widget child, {
  String currency = 'USD',
  String symbol = r'$',
}) async {
  final repo = InMemoryLedgerRepository();
  await repo.setSetting('currency', currency);
  await repo.setSetting('currency_symbol', symbol);
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('MoneyFormat.format', () {
    test('retains negative sign and respects zero-decimal threshold', () {
      const usd = MoneyFormat(code: 'USD', symbol: r'$');
      expect(usd.format(-640.5), r'-$640.50');
      expect(usd.format(-0.004), r'$0.00');
      expect(usd.format(-0.006), r'-$0.01');

      const jpy = MoneyFormat(code: 'JPY', symbol: '¥');
      expect(jpy.format(-0.4), '¥0');
      expect(jpy.format(-0.6), '-¥1');
      expect(jpy.format(-1250), '-¥1,250');
    });
  });

  group('CurrencyText', () {
    testWidgets(
      'keeps minus sign on negative balances when showSign is false',
      (tester) async {
        await _pumpCurrency(tester, const CurrencyText(amount: -640.5));
        expect(find.text(r'-$640.50'), findsOneWidget);
      },
    );

    testWidgets(
      'does not emit minus sign for sub-cent zero when showSign is true',
      (tester) async {
        await _pumpCurrency(
          tester,
          const CurrencyText(amount: -0.001, showSign: true),
        );
        expect(find.text(r'$0.00'), findsOneWidget);
      },
    );

    testWidgets(
      'does not emit minus sign for sub-unit JPY when showSign is false',
      (tester) async {
        await _pumpCurrency(
          tester,
          const CurrencyText(amount: -0.4),
          currency: 'JPY',
          symbol: '¥',
        );
        expect(find.text('¥0'), findsOneWidget);
      },
    );
  });
}
