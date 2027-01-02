import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/goals/presentation/add_edit_goal_view.dart';
import 'package:coinpath/features/goals/presentation/goals_view.dart';

import '../../support/in_memory_ledger_repository.dart';

Future<ProviderContainer> _pump(WidgetTester tester, Widget home) async {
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
      child: MaterialApp(theme: AppTheme.lightTheme(), home: home),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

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
  test('default fallback icon codes resolve to real Material icons', () {
    final asset = AssetItem.fromJson({
      'id': 'a1',
      'name': 'Stock',
      'value': 100,
      'type': 'stocks',
      'updatedAt': DateTime(2026, 1, 1).toIso8601String(),
    });
    expect(AppIcons.resolve(asset.iconCode), Icons.trending_up);

    final goal = SavingsGoal.fromJson({
      'id': 'g1',
      'name': 'Fund',
      'targetAmount': 1000,
      'currentAmount': 100,
      'targetDate': DateTime(2027, 1, 1).toIso8601String(),
    });
    expect(AppIcons.resolve(goal.iconCode), Icons.savings);

    final account = Account.fromJson({
      'id': 'acc1',
      'name': 'Bank',
      'type': 'bank',
      'balance': 50,
    });
    expect(AppIcons.resolve(account.iconCode), Icons.account_balance);
  });

  test('SavingsGoal.daysLeftFrom uses calendar days without time skew', () {
    final goal = SavingsGoal(
      id: 'g1',
      name: 'Trip',
      targetAmount: 100,
      currentAmount: 0,
      targetDate: DateTime(2026, 12, 25),
      colorValue: 0xFF00897B,
      iconCode: Icons.savings.codePoint,
    );
    expect(goal.daysLeftFrom(DateTime(2026, 12, 24, 23, 59)), 1);
    expect(goal.daysLeftFrom(DateTime(2026, 12, 25, 0, 1)), 0);
    expect(goal.daysLeftFrom(DateTime(2026, 12, 26, 0, 1)), -1);
  });

  testWidgets(
    'editing a goal due today or in the past opens date picker safely',
    (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final past = today.subtract(const Duration(days: 5));

      for (final target in [today, past]) {
        final goal = SavingsGoal(
          id: 'g1',
          name: 'Emergency',
          targetAmount: 500,
          currentAmount: 100,
          targetDate: target,
          colorValue: 0xFF00897B,
          iconCode: Icons.flight_takeoff.codePoint,
        );
        await _pump(tester, AddEditGoalView(goalToEdit: goal));
        await tester.tap(find.byIcon(Icons.calendar_month));
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('editing a goal preserves its icon and allows delete', (
    tester,
  ) async {
    final goal = SavingsGoal(
      id: 'g1',
      name: 'Trip',
      targetAmount: 500,
      currentAmount: 100,
      targetDate: DateTime.now().add(const Duration(days: 30)),
      colorValue: 0xFF00897B,
      iconCode: Icons.flight_takeoff.codePoint,
    );
    final container = await _pump(tester, const GoalsView());
    await container.read(appControllerProvider.notifier).addGoal(goal);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit goal'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(
      container.read(goalsProvider).single.iconCode,
      Icons.flight_takeoff.codePoint,
    );

    await tester.tap(find.byTooltip('Edit goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(container.read(goalsProvider), isEmpty);
  });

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
}
