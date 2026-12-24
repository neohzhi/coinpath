// Widget tests for the Templates screen. Run with: flutter test
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';

class _Env {
  _Env(this.container);
  final ProviderContainer container;
  AppData get data => container.read(appControllerProvider);
  AppController get ctl => container.read(appControllerProvider.notifier);
}

Future<_Env> _pump(WidgetTester tester) async {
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
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: const TemplatesView(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Env(container);
}

Future<void> _seed(_Env env, List<String> names) async {
  for (final n in names) {
    await env.ctl.saveTemplate(
      TransactionTemplate(
        id: '',
        name: n,
        title: n,
        amount: 5,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
      ),
    );
  }
}

void main() {
  testWidgets('empty state explains templates and offers to create one', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('No templates yet'), findsOneWidget);
    expect(find.text('Create a template'), findsOneWidget);
  });

  testWidgets('creating a template through the editor', (tester) async {
    final env = await _pump(tester);
    await tester.tap(find.text('Create a template'));
    await tester.pumpAndSettle();

    // Saving an empty form shows inline errors and saves nothing.
    await tester.tap(find.text('Save template'));
    await tester.pumpAndSettle();
    expect(find.text('Give the template a name'), findsOneWidget);
    expect(env.data.templates, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextField, 'Template name'),
      'Coffee',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Amount'),
      '4,50',
    ); // decimal comma
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food & Dining').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save template'));
    await tester.pumpAndSettle();

    expect(env.data.templates.single.name, 'Coffee');
    expect(env.data.templates.single.amount, 4.5);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('"Log now" creates a transaction and Undo removes it', (
    tester,
  ) async {
    final env = await _pump(tester);
    await _seed(env, ['Coffee']);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Log "Coffee" now'));
    await tester.pumpAndSettle();
    expect(env.data.transactions.length, 1);
    expect(env.data.accounts.byId('acc_cash')!.balance, -5.0);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(env.data.transactions, isEmpty);
    expect(env.data.accounts.byId('acc_cash')!.balance, 0.0);
  });

  testWidgets('delete asks first, and Undo brings the template back', (
    tester,
  ) async {
    final env = await _pump(tester);
    await _seed(env, ['Coffee', 'Lunch']);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions for Coffee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete template?'), findsOneWidget);
    expect(env.data.templates.length, 2); // nothing happens until confirmed

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(env.data.templates.map((t) => t.name), ['Lunch']);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(env.data.templates.map((t) => t.name), ['Coffee', 'Lunch']);
  });

  testWidgets(
    'a template whose account was deleted is flagged and cannot be logged',
    (tester) async {
      final env = await _pump(tester);
      await env.ctl.addTemplate(
        const TransactionTemplate(
          id: 'old',
          name: 'Old',
          title: 'Old',
          amount: 5,
          type: TransactionType.expense,
          accountId: 'gone',
          categoryId: 'cat_food',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fix this template'), findsOneWidget);
      expect(find.textContaining('Log "Old" now'), findsNothing);
    },
  );

  testWidgets('duplicate adds a uniquely named copy', (tester) async {
    final env = await _pump(tester);
    await _seed(env, ['Coffee']);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions for Coffee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(env.data.templates.map((t) => t.name), ['Coffee', 'Coffee copy']);
  });

  testWidgets(
    'tapping a broken template in TemplateSelectorSheet opens editor, not onSelected',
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
      await container
          .read(appControllerProvider.notifier)
          .addTemplate(
            const TransactionTemplate(
              id: 'broken_1',
              name: 'Broken Coffee',
              title: 'Coffee',
              amount: 5,
              type: TransactionType.expense,
              accountId: 'deleted_acc',
              categoryId: 'cat_food',
            ),
          );
      var selectedCalled = false;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: Scaffold(
              body: TemplateSelectorSheet(
                onSelected: (_) => selectedCalled = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Broken Coffee'));
      await tester.pumpAndSettle();
      expect(selectedCalled, isFalse);
      expect(find.text('Edit template'), findsOneWidget);
    },
  );
}
