import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/features/transactions/presentation/widgets/transaction_tile.dart';

import '../../support/in_memory_ledger_repository.dart';

Future<ProviderContainer> _makeContainer({
  List<TransactionItem> transactions = const [],
}) async {
  final repo = InMemoryLedgerRepository();
  await AppBootstrap.load(repo, firstRunSeed: true);
  if (transactions.isNotEmpty) {
    await repo.insertTransactions(transactions);
  }
  final data = await AppBootstrap.load(repo);
  return ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
}

void main() {
  testWidgets(
    'groups rows by Today/Yesterday/Date and exposes receipt, person, and place to screen readers',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day, 10, 30);
        final yesterday = DateTime(now.year, now.month, now.day - 1, 14, 0);
        final older = DateTime(now.year, now.month, now.day - 5, 9, 0);

        final container = await _makeContainer(
          transactions: [
            TransactionItem(
              id: 'tx_today',
              title: 'Groceries',
              amount: 42.5,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_groceries',
              date: today,
              hasAttachment: true,
              person: 'Alex',
              place: 'Supermarket',
            ),
            TransactionItem(
              id: 'tx_yday',
              title: 'Coffee',
              amount: 5.0,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_food',
              date: yesterday,
            ),
            TransactionItem(
              id: 'tx_old',
              title: 'Bus',
              amount: 2.0,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_transport',
              date: older,
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: const TransactionsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Yesterday'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            RegExp(r'Groceries.*receipt kept.*with Alex.*at Supermarket'),
          ),
          findsOneWidget,
        );
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets('empty state exposes direct Add transaction CTA', (tester) async {
    final container = await _makeContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const TransactionsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Your income, expenses, and transfers will appear here.'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, 'Add transaction'),
      findsOneWidget,
    );
  });

  testWidgets(
    'TransactionTile uses secondary theme color for status icons and omits middle dots',
    (tester) async {
      final now = DateTime.now();
      final tx = TransactionItem(
        id: 'tx_status',
        title: 'Internet bill',
        amount: 60,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_utilities',
        date: now,
        hasAttachment: true,
        isRecurring: true,
        person: 'Sam',
        place: 'Home',
      );
      final container = await _makeContainer(transactions: [tx]);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: Scaffold(body: TransactionTile(transaction: tx)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
      expect(avatar.backgroundColor!.a, lessThan(1.0));
      final attachIcon = tester.widget<Icon>(find.byIcon(Icons.attach_file));
      final repeatIcon = tester.widget<Icon>(find.byIcon(Icons.repeat));
      expect(attachIcon.color, AppColors.lightTextSecondary);
      expect(repeatIcon.color, AppColors.lightTextSecondary);
      expect(find.text('\u2022'), findsNothing);
      expect(find.text('@Sam'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    },
  );

  testWidgets('transfer TransactionTile renders amount without a plus sign', (
    tester,
  ) async {
    final tx = TransactionItem(
      id: 'tx_transfer',
      title: 'Move to savings',
      amount: 500,
      type: TransactionType.transfer,
      accountId: 'acc_cash',
      toAccountId: 'acc_cash',
      categoryId: 'cat_other',
      date: DateTime(2027, 1, 1, 9, 50),
    );
    final container = await _makeContainer(transactions: [tx]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(body: TransactionTile(transaction: tx)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(r'$500.00'), findsOneWidget);
    expect(find.text(r'+$500.00'), findsNothing);
  });

  testWidgets('TransactionsView uses AppBar add action and omits FAB on iOS', (
    tester,
  ) async {
    final container = await _makeContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme().copyWith(platform: TargetPlatform.iOS),
          home: const TransactionsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Add transaction'),
      ),
      findsOneWidget,
    );
  });
}
