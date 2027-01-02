import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/budgets/presentation/budgets_view.dart';
import 'package:coinpath/features/home/presentation/home_view.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

import '../../support/in_memory_ledger_repository.dart';

Future<ProviderContainer> _makeContainer({
  List<Account> extraAccounts = const [],
  List<AssetItem> assets = const [],
  List<LoanItem> loans = const [],
  List<TransactionItem> transactions = const [],
  List<Budget> budgets = const [],
}) async {
  final repo = InMemoryLedgerRepository();
  await AppBootstrap.load(repo, firstRunSeed: true);
  for (final a in extraAccounts) {
    await repo.upsertAccount(a);
  }
  for (final a in assets) {
    await repo.upsertDoc(DocKind.assets, a.id, a.toJson());
  }
  for (final l in loans) {
    await repo.upsertDoc(DocKind.loans, l.id, l.toJson());
  }
  if (transactions.isNotEmpty) {
    await repo.insertTransactions(transactions);
  }
  for (final b in budgets) {
    await repo.upsertBudget(b);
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
    'shows uncapped budget %, Over/Near limit badges, and semantic headers at 2.0x text scale',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        final now = DateTime.now();
        final container = await _makeContainer(
          transactions: [
            TransactionItem(
              id: 't1',
              title: 'Rent',
              amount: 125,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_utilities',
              date: now,
            ),
            TransactionItem(
              id: 't2',
              title: 'Snack',
              amount: 85,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_food',
              date: now,
            ),
          ],
          budgets: [
            Budget(
              id: 'b_over',
              name: 'Utilities',
              limitAmount: 100,
              categoryIds: const ['cat_utilities'],
              rolloverEnabled: false,
              createdAt: now,
            ),
            Budget(
              id: 'b_near',
              name: 'Food',
              limitAmount: 100,
              categoryIds: const ['cat_food'],
              rolloverEnabled: false,
              createdAt: now,
            ),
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
              home: const HomeView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('125%'), findsOneWidget);
        expect(find.text('Over limit'), findsOneWidget);
        expect(find.text('85%'), findsOneWidget);
        expect(find.text('Near limit'), findsOneWidget);

        expect(
          tester
              .getSemantics(find.text('Budget health'))
              .getSemanticsData()
              .flagsCollection
              .isHeader,
          isTrue,
        );
        expect(
          tester
              .getSemantics(find.text('Recent transactions'))
              .getSemanticsData()
              .flagsCollection
              .isHeader,
          isTrue,
        );

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets('empty recent transactions shows direct Add transaction CTA', (
    tester,
  ) async {
    final container = await _makeContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const HomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No transactions yet. Record your first expense or income to get started.',
      ),
      findsOneWidget,
    );
    expect(find.text('Add transaction'), findsOneWidget);
  });

  testWidgets(
    'hides estimated net worth strip on first run and shows it with 2 accounts or an asset',
    (tester) async {
      final singleContainer = await _makeContainer();
      addTearDown(singleContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: singleContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated net worth'), findsNothing);

      final multiContainer = await _makeContainer(
        extraAccounts: const [
          Account(
            id: 'acc_bank',
            name: 'Bank',
            type: AccountType.bank,
            balance: 250,
            colorValue: 0xFF1E88E5,
            iconCode: 0,
          ),
        ],
      );
      addTearDown(multiContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: multiContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated net worth'), findsOneWidget);

      final assetContainer = await _makeContainer(
        assets: [
          AssetItem(
            id: 'asset_1',
            name: 'Gold coin',
            type: AssetType.gold,
            value: 1000,
            iconCode: Icons.trending_up.codePoint,
            colorValue: 0xFF00897B,
            updatedAt: DateTime(2026, 1, 1),
          ),
        ],
      );
      addTearDown(assetContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: assetContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated net worth'), findsOneWidget);
    },
  );

  testWidgets(
    'hides estimated net worth strip for settled loans only and shows for active loans',
    (tester) async {
      final settledContainer = await _makeContainer(
        loans: const [
          LoanItem(
            id: 'l_settled',
            contactName: 'Alex',
            amount: 100,
            remainingAmount: 0,
            type: LoanType.lent,
            isSettled: true,
          ),
        ],
      );
      addTearDown(settledContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: settledContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated net worth'), findsNothing);

      final activeContainer = await _makeContainer(
        loans: const [
          LoanItem(
            id: 'l_active',
            contactName: 'Alex',
            amount: 100,
            remainingAmount: 80,
            type: LoanType.lent,
          ),
        ],
      );
      addTearDown(activeContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: activeContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated net worth'), findsOneWidget);
    },
  );

  testWidgets(
    'BudgetsView and HomeView count carried-in overspend toward usage percentage',
    (tester) async {
      final now = DateTime.now();
      final container = await _makeContainer(
        budgets: [
          Budget(
            id: 'b_grocery',
            name: 'Grocery',
            limitAmount: 5.0,
            categoryIds: const ['cat_groceries'],
            rolloverEnabled: true,
            rolloverAmount: -1.5,
            createdAt: now,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const BudgetsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('30%'), findsOneWidget);
      expect(find.text(r'$1.50'), findsOneWidget);
      expect(find.text(r'$3.50'), findsOneWidget);
      expect(find.text(r'$5.00'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const HomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('30%'), findsOneWidget);
      expect(find.text(r'Spent: $1.50'), findsOneWidget);
      expect(find.text(r'Limit: $5.00'), findsOneWidget);
    },
  );

  test('AppTheme sets explicit statusBarIconBrightness on AppBarTheme', () {
    expect(
      AppTheme.lightTheme()
          .appBarTheme
          .systemOverlayStyle
          ?.statusBarIconBrightness,
      Brightness.dark,
    );
    expect(
      AppTheme.darkTheme()
          .appBarTheme
          .systemOverlayStyle
          ?.statusBarIconBrightness,
      Brightness.light,
    );
  });

  testWidgets(
    'tapping a Home budget card navigates to Budgets and net worth navigates to Analytics',
    (tester) async {
      final now = DateTime.now();
      final container = await _makeContainer(
        extraAccounts: const [
          Account(
            id: 'acc_bank',
            name: 'Bank',
            type: AccountType.bank,
            balance: 250,
            colorValue: 0xFF1E88E5,
            iconCode: 0,
          ),
        ],
        budgets: [
          Budget(
            id: 'b_food',
            name: 'Food',
            limitAmount: 100,
            categoryIds: const ['cat_food'],
            rolloverEnabled: false,
            createdAt: now,
          ),
        ],
      );
      addTearDown(container.dispose);

      final navigated = <int>[];
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: HomeView(onNavigateTab: navigated.add),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(navigated, [2]);

      await tester.ensureVisible(find.text('Estimated net worth'));
      await tester.tap(find.text('Estimated net worth'));
      await tester.pumpAndSettle();
      expect(navigated, [2, 3]);
    },
  );
}
