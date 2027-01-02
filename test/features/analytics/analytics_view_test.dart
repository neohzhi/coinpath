import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/analytics/presentation/analytics_view.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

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
    'uses bar swatches instead of Icons.circle and virtualizes spending categories',
    (tester) async {
      final now = DateTime.now();
      final container = await _makeContainer(
        transactions: [
          TransactionItem(
            id: 'a1',
            title: 'Salary',
            amount: 2000,
            type: TransactionType.income,
            accountId: 'acc_cash',
            categoryId: 'cat_salary',
            date: now,
          ),
          TransactionItem(
            id: 'a2',
            title: 'Dinner',
            amount: 80,
            type: TransactionType.expense,
            accountId: 'acc_cash',
            categoryId: 'cat_food',
            date: now,
          ),
          TransactionItem(
            id: 'a3',
            title: 'Metro',
            amount: 20,
            type: TransactionType.expense,
            accountId: 'acc_cash',
            categoryId: 'cat_transport',
            date: now,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const AnalyticsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.circle), findsNothing);
      expect(find.byType(CustomScrollView), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('Food & Dining'),
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      expect(find.text('Food & Dining'), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('Transport & Fuel'),
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      expect(find.text('Transport & Fuel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AnalyticsView keeps single PDF export control and stacks summary cleanly at 2.0x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);

      final repo = InMemoryLedgerRepository();
      await AppBootstrap.load(repo, firstRunSeed: true);
      await repo.insertTransactions([
        TransactionItem(
          id: 't1',
          title: 'Lunch',
          amount: 143.15,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime.now(),
        ),
      ]);
      final data = await AppBootstrap.load(repo);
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
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: const AnalyticsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
