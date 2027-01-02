import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/analytics/presentation/analytics_view.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/goals/presentation/goals_view.dart';
import 'package:coinpath/features/settings/presentation/settings_view.dart';
import 'package:coinpath/features/tags/presentation/tags_view.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

import '../../support/in_memory_ledger_repository.dart';

class _FailingDocRepo extends InMemoryLedgerRepository {
  bool failDocs = false;

  @override
  Future<void> upsertDoc(
    DocKind kind,
    String id,
    Map<String, dynamic> json,
  ) async {
    if (failDocs) throw Exception('disk full');
    return super.upsertDoc(kind, id, json);
  }
}

void main() {
  testWidgets(
    'SettingsView currency picker shows sheet header and checkmark on selected currency',
    (tester) async {
      final repo = InMemoryLedgerRepository();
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
            home: const SettingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Primary currency'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Primary currency'), findsAtLeastNWidgets(2));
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

  testWidgets(
    'GoalsView keeps add-funds dialog open and emits no success notice on write failure',
    (tester) async {
      final repo = _FailingDocRepo();
      final data = await AppBootstrap.load(repo, firstRunSeed: true);
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(data),
        ],
      );
      addTearDown(container.dispose);

      final goal = SavingsGoal(
        id: 'g_fail',
        name: 'Laptop',
        targetAmount: 1000,
        currentAmount: 100,
        targetDate: DateTime.now().add(const Duration(days: 60)),
        colorValue: 0xFFD81B60,
        iconCode: Icons.laptop.codePoint,
      );
      await container.read(appControllerProvider.notifier).addGoal(goal);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme(),
            home: const GoalsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add funds'));
      await tester.pumpAndSettle();

      repo.failDocs = true;
      await tester.enterText(
        find.widgetWithText(TextField, 'Amount to add'),
        '50',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Add funds'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('Added'), findsNothing);
    },
  );

  testWidgets(
    'TagsView removes raw pin emoji on Places tab and uses EmptyState when empty',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      await AppBootstrap.load(repo, firstRunSeed: true);
      await repo.insertTransactions([
        TransactionItem(
          id: 'p1',
          title: 'Coffee',
          amount: 5.5,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime.now(),
          place: 'Central Station',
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
            home: const TagsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);

      await tester.tap(find.text('Places (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Central Station'), findsOneWidget);
      expect(find.textContaining('📍'), findsNothing);
      expect(find.text('1 transaction'), findsOneWidget);
    },
  );
}
