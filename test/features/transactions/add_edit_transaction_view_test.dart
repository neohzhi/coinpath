import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';

import '../../support/in_memory_ledger_repository.dart';

Future<InMemoryLedgerRepository> _seedTwoAccounts({
  TransactionItem? existingTx,
}) async {
  final repo = InMemoryLedgerRepository();
  await AppBootstrap.load(repo, firstRunSeed: true);
  await repo.upsertAccount(
    const Account(
      id: 'acc_bank',
      name: 'Bank',
      type: AccountType.bank,
      balance: 500,
      colorValue: 0xFF1E88E5,
      iconCode: 0,
    ),
  );
  if (existingTx != null) {
    await repo.insertTransactions([existingTx]);
  }
  return repo;
}

Future<void> _pumpForm(
  WidgetTester tester,
  InMemoryLedgerRepository repo, {
  TransactionItem? edit,
  double textScale = 1.0,
  TargetPlatform? platform,
}) async {
  final data = await AppBootstrap.load(repo);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);

  final baseTheme = AppTheme.lightTheme();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: platform == null
            ? baseTheme
            : baseTheme.copyWith(platform: platform),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      AddEditTransactionView(transactionToEdit: edit),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

class _FailingReplaceRepository extends InMemoryLedgerRepository {
  @override
  Future<void> replaceTransaction(
    TransactionItem previous,
    TransactionItem next,
  ) async {
    throw StateError('Simulated disk write failure');
  }
}

void main() {
  testWidgets(
    'backing out of an untouched existing expense with 2 accounts does not prompt discard',
    (tester) async {
      final tx = TransactionItem(
        id: 't1',
        title: 'Coffee',
        amount: 4.5,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: DateTime(2026, 11, 1, 9, 0),
      );
      final repo = await _seedTwoAccounts(existingTx: tx);
      await _pumpForm(tester, repo, edit: tx);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    },
  );

  testWidgets(
    'typing only Title on a new transaction triggers Discard Changes on back',
    (tester) async {
      final repo = await _seedTwoAccounts();
      await _pumpForm(tester, repo);

      await tester.enterText(find.byType(TextField).at(1), 'Groceries');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
    },
  );

  testWidgets(
    'rapid multi-entry clears person, place, tags, and attachment flag',
    (tester) async {
      final repo = await _seedTwoAccounts();
      await _pumpForm(tester, repo);

      // Amount 10.00
      await tester.enterText(find.byType(TextField).first, '1000');
      // Title
      await tester.enterText(find.byType(TextField).at(1), 'First');

      // Expand additional details
      await tester.ensureVisible(
        find.text('Additional details (person, place, tags, notes)'),
      );
      await tester.tap(
        find.text('Additional details (person, place, tags, notes)'),
      );
      await tester.pumpAndSettle();

      final personField = find.widgetWithText(TextField, 'Person (e.g. Alex)');
      final placeField = find.widgetWithText(TextField, 'Place (e.g. Airport)');
      final tagField = find.widgetWithText(
        TextField,
        'Add tag (e.g. work, vacation)',
      );
      await tester.enterText(personField, 'Alex');
      await tester.enterText(placeField, 'Cafe');
      await tester.enterText(tagField, 'Work');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('I kept the receipt'));
      await tester.tap(find.text('I kept the receipt'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );

      // Enable rapid multi-entry and save
      await tester.ensureVisible(find.text('Rapid multi-entry mode'));
      await tester.tap(find.text('Rapid multi-entry mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log & add another'));
      await tester.pumpAndSettle();

      expect(find.text('#Work'), findsNothing);
      final personText = tester.widget<TextField>(personField).controller!.text;
      final placeText = tester.widget<TextField>(placeField).controller!.text;
      expect(personText, isEmpty);
      expect(placeText, isEmpty);
      final attachSwitch = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(attachSwitch.value, isFalse);
    },
  );

  testWidgets(
    'date and time pickers expose SemanticsAction.tap to screen readers',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final repo = await _seedTwoAccounts();
        await _pumpForm(tester, repo);

        final dateNode = tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Transaction date,')),
        );
        final timeNode = tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Transaction time,')),
        );
        expect(
          dateNode.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(
          timeNode.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets(
    'blank title defaults to category for expenses and Transfer to <Account> for transfers',
    (tester) async {
      final repo = await _seedTwoAccounts();
      await _pumpForm(tester, repo);

      // Save expense with blank title
      await tester.enterText(find.byType(TextField).first, '1500');
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();

      final savedAfterExpense = (await repo.loadData()).transactions;
      expect(savedAfterExpense, hasLength(1));
      expect(savedAfterExpense.first.title, 'Food & Dining');

      // Reopen, switch to Transfer, save with blank title
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '2500');
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();

      final savedAfterTransfer = (await repo.loadData()).transactions;
      expect(savedAfterTransfer, hasLength(2));
      expect(
        savedAfterTransfer.any((t) => t.title == 'Transfer to Bank'),
        isTrue,
      );
    },
  );

  testWidgets(
    'Save button is pinned and amount validation renders inline with next action',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      await AppBootstrap.load(repo, firstRunSeed: true); // only 1 account
      await _pumpForm(tester, repo);

      // Pinned save button is visible immediately without scrolling
      expect(find.text('Save transaction').hitTestable(), findsOneWidget);

      // Amount field uses TextInputAction.next
      final amountField = tester.widget<TextField>(
        find.byType(TextField).first,
      );
      expect(amountField.textInputAction, TextInputAction.next);

      // Saving with 0 shows inline error under amount field
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter an amount greater than 0'),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);

      // Switching to Transfer with 1 account shows inline hint
      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      expect(
        find.text('Add a second account to record transfers between accounts.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'delete dialog uses adaptive CupertinoDestructiveAction on iOS and accurate Undo copy',
    (tester) async {
      final tx = TransactionItem(
        id: 't_del',
        title: 'Coffee',
        amount: 4.5,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: DateTime(2026, 11, 1, 9, 0),
      );
      final repo = await _seedTwoAccounts(existingTx: tx);
      await _pumpForm(tester, repo, edit: tx, platform: TargetPlatform.iOS);

      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This will remove the transaction and update your account balances. You can undo briefly from the notice below.',
        ),
        findsOneWidget,
      );
      final destructiveActions = tester
          .widgetList<CupertinoDialogAction>(find.byType(CupertinoDialogAction))
          .where((a) => a.isDestructiveAction);
      expect(destructiveActions, hasLength(1));
    },
  );

  testWidgets('form has no overflow at 2.0x text scale on 360x780 phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final repo = await _seedTwoAccounts();
    await _pumpForm(tester, repo, textScale: 2.0);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.text('Additional details (person, place, tags, notes)'),
    );
    await tester.tap(
      find.text('Additional details (person, place, tags, notes)'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('preserves selected category per transaction type', (
    tester,
  ) async {
    final repo = await _seedTwoAccounts();
    await _pumpForm(tester, repo);

    await tester.ensureVisible(find.text('Shopping'));
    await tester.tap(find.text('Shopping'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Income'));
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    final incomeChip = find.text('Freelance & Side Hustle');
    await tester.ensureVisible(incomeChip);
    await tester.tap(incomeChip);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Transfer'));
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Expense'));
    await tester.tap(find.text('Expense'));
    await tester.pumpAndSettle();

    final shoppingChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Shopping'),
    );
    expect(shoppingChip.selected, isTrue);

    await tester.ensureVisible(find.text('Income'));
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    final freelanceChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Freelance & Side Hustle'),
    );
    expect(freelanceChip.selected, isTrue);
  });

  testWidgets(
    'caps inline category chips and opens virtualized picker when more than 16 categories exist',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      await AppBootstrap.load(repo, firstRunSeed: true);
      for (var i = 0; i < 12; i++) {
        await repo.upsertCategory(
          Category(
            id: 'cat_custom_$i',
            name: 'Custom $i',
            iconCode: Icons.category.codePoint,
            colorValue: 0xFF00897B,
            isIncome: false,
          ),
        );
      }
      await _pumpForm(tester, repo);

      expect(find.byType(ChoiceChip), findsNWidgets(15));
      final allBtn = find.descendant(
        of: find.byType(ActionChip),
        matching: find.textContaining(RegExp(r'^All categories \(\d+\)$')),
      );
      expect(allBtn, findsOneWidget);

      await tester.ensureVisible(allBtn);
      await tester.tap(allBtn);
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.text('Custom 11'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(find.text('Custom 11'));
      await tester.pumpAndSettle();

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Custom 11'),
      );
      expect(chip.selected, isTrue);
    },
  );

  testWidgets('autofocuses amount field for new transactions', (tester) async {
    final repo = await _seedTwoAccounts();
    await _pumpForm(tester, repo);

    final newAmountField = tester.widget<TextField>(
      find.byType(TextField).first,
    );
    expect(newAmountField.autofocus, isTrue);
  });

  testWidgets('does not autofocus amount field when editing', (tester) async {
    final tx = TransactionItem(
      id: 't_auto',
      title: 'Lunch',
      amount: 12,
      type: TransactionType.expense,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      date: DateTime(2026, 11, 1, 12, 0),
    );
    final repo = await _seedTwoAccounts(existingTx: tx);
    await _pumpForm(tester, repo, edit: tx);

    final editAmountField = tester.widget<TextField>(
      find.byType(TextField).first,
    );
    expect(editAmountField.autofocus, isFalse);
  });

  testWidgets('edit transaction stays on form when persistence fails', (
    tester,
  ) async {
    final tx = TransactionItem(
      id: 't_fail',
      title: 'Original',
      amount: 10,
      type: TransactionType.expense,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      date: DateTime(2026, 11, 1, 12, 0),
    );
    final repo = _FailingReplaceRepository();
    await AppBootstrap.load(repo, firstRunSeed: true);
    await repo.upsertAccount(
      const Account(
        id: 'acc_bank',
        name: 'Bank',
        type: AccountType.bank,
        balance: 500,
        colorValue: 0xFF1E88E5,
        iconCode: 0,
      ),
    );
    await repo.insertTransactions([tx]);

    await _pumpForm(tester, repo, edit: tx);
    await tester.enterText(find.byType(TextField).at(1), 'Updated');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.byType(AddEditTransactionView), findsOneWidget);
    expect(find.text('Edit transaction'), findsOneWidget);
  });
}
