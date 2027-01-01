// Widget tests for the Activity screen's filter. Run with: flutter test
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);

  TransactionItem tx(
    String title,
    double amount,
    TransactionType type,
    String category,
  ) => TransactionItem(
    id: '',
    title: title,
    amount: amount,
    type: type,
    accountId: 'acc_cash',
    categoryId: category,
    date: DateTime(2026, 11, 14),
  );
  await container.read(appControllerProvider.notifier).addTransactions([
    tx('Coffee', 5, TransactionType.expense, 'cat_food'),
    tx('Lunch', 20, TransactionType.expense, 'cat_food'),
    tx('Bus', 3, TransactionType.expense, 'cat_transport'),
    tx('Salary', 1000, TransactionType.income, 'cat_salary'),
  ]);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const TransactionsView(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.filter_alt_outlined));
  await tester.pumpAndSettle();
}

Future<void> _apply(WidgetTester tester) async {
  await tester.tap(find.byType(FilledButton).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the floating button is + Add transaction and the filter funnel sits beside search',
    (tester) async {
      await _pump(tester);
      expect(find.text('Filter'), findsNothing); // no text label
      expect(
        find.byIcon(Icons.filter_alt_outlined),
        findsOneWidget,
      ); // funnel, not the "adjust" sliders icon
      expect(find.byIcon(Icons.tune), findsNothing);
      expect(
        find.byTooltip('Open filters'),
        findsOneWidget,
      ); // still labelled for screen readers
      expect(find.byTooltip('Add transaction'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FloatingActionButton),
          matching: find.byIcon(Icons.add),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.add),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.filter_alt_outlined),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('the sheet shows a live result count', (tester) async {
    await _pump(tester);
    await _openSheet(tester);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Show 4 results'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Income'));
    await tester.pumpAndSettle();
    expect(find.text('Show 1 result'), findsOneWidget);
  });

  testWidgets(
    'applying a filter narrows the list, shows a removable chip and a badge',
    (tester) async {
      await _pump(tester);
      await _openSheet(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Expense'));
      await tester.pumpAndSettle();
      await _apply(tester);

      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('Salary'), findsNothing);
      expect(find.text('3 results'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'Expense'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(IconButton), matching: find.text('1')),
        findsOneWidget,
      ); // the badge on the Filter button beside search

      // Removing the chip restores everything.
      await tester.tap(find.byTooltip('Remove filter: Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Salary'), findsOneWidget);
      expect(find.text('4 results'), findsOneWidget);
    },
  );

  testWidgets('dismissing the sheet discards changes', (tester) async {
    await _pump(tester);
    await _openSheet(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Income'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close without applying'));
    await tester.pumpAndSettle();
    expect(find.text('4 results'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Income'), findsNothing);
  });

  testWidgets('Reset in the sheet clears the draft', (tester) async {
    await _pump(tester);
    await _openSheet(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Income'));
    await tester.pumpAndSettle();
    expect(find.text('Show 1 result'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Show 4 results'), findsOneWidget);
  });

  testWidgets('amount range: invalid input blocks Apply with a clear message', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    // Wallet-style entry: digits fill from the right, so 5000 is 50.00 and 1000 is 10.00.
    await tester.enterText(find.widgetWithText(TextField, 'Minimum'), '5000');
    await tester.enterText(find.widgetWithText(TextField, 'Maximum'), '1000');
    await tester.pumpAndSettle();
    expect(find.text('Minimum is higher than maximum'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton).last);
    expect(button.onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, 'Maximum'),
      '200000',
    ); // 2,000.00: 50..2000 fixes it
    await tester.pumpAndSettle();
    expect(find.text('Minimum is higher than maximum'), findsNothing);
    expect(
      find.text('Show 1 result'),
      findsOneWidget,
    ); // only Salary (1000) is between 50 and 2000
  });

  testWidgets('an amount range filters correctly (wallet-style entry)', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Minimum'),
      '400',
    ); // 4.00
    await tester.enterText(
      find.widgetWithText(TextField, 'Maximum'),
      '2500',
    ); // 25.00
    await tester.pumpAndSettle();
    expect(
      find.text('Show 2 results'),
      findsOneWidget,
    ); // Coffee 5 and Lunch 20
    await _apply(tester);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Bus'), findsNothing);
  });

  testWidgets('no matches shows a helpful empty state with a way out', (
    tester,
  ) async {
    await _pump(tester);
    await _openSheet(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches these filters yet.'), findsOneWidget);
    await _apply(tester);
    expect(find.text('No matching transactions'), findsOneWidget);

    await tester.tap(find.text('Clear search and filters'));
    await tester.pumpAndSettle();
    expect(find.text('4 results'), findsOneWidget);
  });

  testWidgets(
    'the sheet has no overflow and meets tap-target guidelines at 2x text',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await _pump(tester, textScale: 2.0);
        await _openSheet(tester);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets(
    'cancelling filter sheet during search debounce still applies typed query',
    (tester) async {
      await _pump(tester);
      await tester.enterText(find.byType(TextField).first, 'Coffee');
      // Open filter sheet before the 150ms search debounce fires, then cancel it.
      await _openSheet(tester);
      Navigator.of(tester.element(find.text('Show 1 result'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsWidgets);
      expect(find.text('Lunch'), findsNothing);
      expect(find.text('1 result'), findsOneWidget);
    },
  );
}
