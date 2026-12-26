import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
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
}) async {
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

      expect(find.text('Discard Changes?'), findsNothing);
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

      expect(find.text('Discard Changes?'), findsOneWidget);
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
        find.text('Additional Details (Person, Place, Tags, Notes)'),
      );
      await tester.tap(
        find.text('Additional Details (Person, Place, Tags, Notes)'),
      );
      await tester.pumpAndSettle();

      final personField = find.widgetWithText(
        TextField,
        'Person (e.g. Alex)',
      );
      final placeField = find.widgetWithText(
        TextField,
        'Place (e.g. Airport)',
      );
      final tagField = find.widgetWithText(
        TextField,
        'Add Tag (e.g. Work, Vacation)',
      );
      await tester.enterText(personField, 'Alex');
      await tester.enterText(placeField, 'Cafe');
      await tester.enterText(tagField, 'Work');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Has Attachment / Receipt'));
      await tester.tap(find.text('Has Attachment / Receipt'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );

      // Enable rapid multi-entry and save
      await tester.ensureVisible(find.text('Rapid Multi-Entry Mode'));
      await tester.tap(find.text('Rapid Multi-Entry Mode'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Log & Add Another'));
      await tester.tap(find.text('Log & Add Another'));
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
}
