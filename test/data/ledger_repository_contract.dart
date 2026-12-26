import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

Account acc(String id, [double balance = 0]) => Account(
  id: id,
  name: id,
  type: AccountType.bank,
  balance: balance,
  colorValue: 1,
  iconCode: 2,
);

Category cat(String id, {bool income = false}) =>
    Category(id: id, name: id, iconCode: 1, colorValue: 2, isIncome: income);

TransactionItem tx(
  String id,
  double amount, {
  TransactionType type = TransactionType.expense,
  String account = 'a',
  String? to,
  String category = 'food',
  DateTime? date,
}) => TransactionItem(
  id: id,
  title: id,
  amount: amount,
  type: type,
  accountId: account,
  toAccountId: to,
  categoryId: category,
  date: date ?? DateTime(2026, 11, 1, 12),
  tags: const ['t1', 't2'],
  person: 'P',
  isRecurring: true,
);

Future<void> expectFails(Future<void> Function() f, [String? why]) =>
    expectLater(f, throwsA(anything), reason: why);

Future<double> balance(LedgerRepository r, String id) async =>
    (await r.loadData()).accounts.firstWhere((a) => a.id == id).balance;

/// Behaviour every LedgerRepository must have. Run it against each
/// implementation (in-memory, Drift).
void runLedgerRepositoryContract(
  String name,
  Future<LedgerRepository> Function() create,
) {
  Future<LedgerRepository> seeded() async {
    final r = await create();
    await r.upsertAccount(acc('a', 100));
    await r.upsertAccount(acc('b', 50));
    await r.upsertCategory(cat('food'));
    await r.upsertCategory(cat('other'));
    return r;
  }

  group('$name contract', () {
    test('income and expense change the balance; fields round-trip', () async {
      final r = await seeded();
      await r.insertTransactions([
        tx('t1', 25.5),
        tx('t2', 10, type: TransactionType.income),
      ]);
      expect(await balance(r, 'a'), 84.5); // 100 - 25.5 + 10
      final loaded = (await r.loadData()).transactions.firstWhere(
        (t) => t.id == 't1',
      );
      expect(loaded.amount, 25.5);
      expect(loaded.tags, ['t1', 't2']);
      expect(loaded.person, 'P');
      expect(loaded.isRecurring, isTrue);
      expect(loaded.type, TransactionType.expense);
    });

    test(
      'a transfer moves money between accounts and conserves the total',
      () async {
        final r = await seeded();
        await r.insertTransactions([
          tx('t', 30, type: TransactionType.transfer, to: 'b'),
        ]);
        expect(await balance(r, 'a'), 70.0);
        expect(await balance(r, 'b'), 80.0);
      },
    );

    test(
      'replaceTransaction reverses the old effect and applies the new one',
      () async {
        final r = await seeded();
        final original = tx('t', 30);
        await r.insertTransactions([original]);
        await r.replaceTransaction(
          original,
          tx('t', 10, account: 'b', type: TransactionType.income),
        );
        expect(await balance(r, 'a'), 100.0); // restored
        expect(await balance(r, 'b'), 60.0); // +10
      },
    );

    test('removeTransaction restores the balance', () async {
      final r = await seeded();
      final t = tx('t', 40);
      await r.insertTransactions([t]);
      await r.removeTransaction(t);
      expect(await balance(r, 'a'), 100.0);
      expect((await r.loadData()).transactions, isEmpty);
    });

    test('removeTransaction on missing row does not alter balance', () async {
      final r = await seeded();
      await r.removeTransaction(tx('ghost', 40));
      expect(await balance(r, 'a'), 100.0);
    });

    test(
      'replaceTransaction on missing row throws and leaves DB untouched',
      () async {
        final r = await seeded();
        await expectFails(
          () => r.replaceTransaction(tx('missing', 10), tx('missing', 20)),
        );
        expect((await r.loadData()).transactions, isEmpty);
        expect(await balance(r, 'a'), 100.0);
      },
    );

    test(
      'replaceTransaction computes delta from stored row, not stale previous',
      () async {
        final r = await seeded();
        await r.insertTransactions([tx('t', 30)]); // stored: -30 -> bal 70
        // Pass a stale previous claiming amount 50 instead of 30.
        await r.replaceTransaction(tx('t', 50), tx('t', 10));
        expect(await balance(r, 'a'), 90.0); // 100 - 10, not 100 - 30 + 50 - 10
      },
    );

    test('inserting for a missing account fails and changes nothing', () async {
      final r = await seeded();
      await expectFails(
        () => r.insertTransactions([tx('t', 5, account: 'ghost')]),
      );
      expect((await r.loadData()).transactions, isEmpty);
      expect(await balance(r, 'a'), 100.0);
    });

    test('a batch with one bad row is all-or-nothing', () async {
      final r = await seeded();
      await expectFails(
        () =>
            r.insertTransactions([tx('ok', 5), tx('bad', 5, account: 'ghost')]),
      );
      expect((await r.loadData()).transactions, isEmpty);
      expect(await balance(r, 'a'), 100.0);
    });

    test('money is exact: 1000 x 0.10 adds to exactly 100.00', () async {
      final r = await create();
      await r.upsertAccount(acc('a', 0));
      await r.upsertCategory(cat('food'));
      await r.insertTransactions([
        for (var i = 0; i < 1000; i++)
          tx('t$i', 0.10, type: TransactionType.income),
      ]);
      expect(await balance(r, 'a'), 100.0);
    });

    test(
      'an account with transactions cannot be deleted; an unused one can',
      () async {
        final r = await seeded();
        await r.insertTransactions([tx('t', 5)]);
        await expectFails(() => r.deleteAccount('a'));
        await r.deleteAccount('b');
        expect((await r.loadData()).accounts.map((a) => a.id), ['a']);
      },
    );

    test(
      'mergeCategory moves transactions, subscriptions, templates and budgets',
      () async {
        final r = await seeded();
        await r.insertTransactions([tx('t', 5, category: 'food')]);
        await r.upsertDoc(
          DocKind.subscriptions,
          's',
          const Subscription(
            id: 's',
            name: 'n',
            amount: 1,
            cycle: BillingCycle.monthly,
            billingDay: 1,
            categoryId: 'food',
            accountId: 'a',
          ).toJson(),
        );
        await r.upsertDoc(
          DocKind.templates,
          'tp',
          const TransactionTemplate(
            id: 'tp',
            name: 'n',
            title: 't',
            amount: 1,
            type: TransactionType.expense,
            accountId: 'a',
            categoryId: 'food',
          ).toJson(),
        );
        await r.upsertBudget(
          Budget(
            id: 'b',
            name: 'b',
            limitAmount: 10,
            categoryIds: const ['food', 'other'],
            createdAt: DateTime(2026, 1, 1),
          ),
        );

        await r.mergeCategory(fromId: 'food', intoId: 'other');
        final d = await r.loadData();
        expect(d.categories.map((c) => c.id), ['other']);
        expect(d.transactions.single.categoryId, 'other');
        expect(d.subscriptions.single.categoryId, 'other');
        expect(d.templates.single.categoryId, 'other');
        expect(d.budgets.single.categoryIds, [
          'other',
        ]); // de-duplicated, never emptied
      },
    );

    test('mergeCategory creates the target when asked', () async {
      final r = await seeded();
      await r.mergeCategory(
        fromId: 'food',
        intoId: 'cat_other',
        ensureTarget: cat('cat_other'),
      );
      expect((await r.loadData()).categories.map((c) => c.id).toSet(), {
        'other',
        'cat_other',
      });
    });

    test(
      'mergeCategory into a missing target fails and keeps the source',
      () async {
        final r = await seeded();
        await expectFails(
          () => r.mergeCategory(fromId: 'food', intoId: 'nope'),
        );
        expect((await r.loadData()).categories.map((c) => c.id).toSet(), {
          'food',
          'other',
        });
      },
    );

    test('document collections upsert, update and delete', () async {
      final r = await create();
      final goal = SavingsGoal(
        id: 'g',
        name: 'Trip',
        targetAmount: 100,
        currentAmount: 10,
        targetDate: DateTime(2027, 1, 1),
        colorValue: 1,
        iconCode: 2,
      );
      await r.upsertDoc(DocKind.goals, 'g', goal.toJson());
      await r.upsertDoc(
        DocKind.goals,
        'g',
        goal.copyWith(currentAmount: 20).toJson(),
      );
      var goals = (await r.loadData()).goals;
      expect(goals.length, 1);
      expect(goals.single.currentAmount, 20.0);
      await r.deleteDoc(DocKind.goals, 'g');
      goals = (await r.loadData()).goals;
      expect(goals, isEmpty);
    });

    test('settings round trip', () async {
      final r = await create();
      await r.setSetting(SettingKeys.currency, 'MYR');
      await r.setSetting(SettingKeys.currency, 'EUR');
      expect((await r.loadSettings())[SettingKeys.currency], 'EUR');
    });

    test('replaceAll replaces everything and carries the currency', () async {
      final r = await seeded();
      await r.insertTransactions([tx('old', 5)]);
      await r.replaceAll(
        BackupData(
          accounts: [acc('x', 7)],
          categories: [cat('c')],
          transactions: [tx('new', 1, account: 'x', category: 'c')],
          currency: 'MYR',
          currencySymbol: 'RM',
        ),
      );
      final d = await r.loadData();
      expect(d.accounts.map((a) => a.id), ['x']);
      expect(d.transactions.map((t) => t.id), ['new']);
      expect(d.accounts.single.balance, 7.0); // stored balance is taken as-is
      expect(d.currency, 'MYR');
    });

    test(
      'replaceAll with inconsistent data fails and leaves existing data intact',
      () async {
        final r = await seeded();
        await r.insertTransactions([tx('keep', 5)]);
        await expectFails(
          () => r.replaceAll(
            BackupData(
              accounts: [acc('x')],
              transactions: [tx('bad', 1, account: 'ghost')],
            ),
          ),
        );
        final d = await r.loadData();
        expect(d.transactions.map((t) => t.id), ['keep']);
        expect(d.accounts.map((a) => a.id).toSet(), {'a', 'b'});
      },
    );

    test(
      'clearData removes financial data and order keys but keeps settings',
      () async {
        final r = await seeded();
        await r.setSetting(SettingKeys.themeMode, 'dark');
        await r.setSetting(SettingKeys.accountOrder, '["a","b"]');
        await r.setSetting(SettingKeys.categoryOrder, '["food"]');
        await r.insertTransactions([tx('t', 5)]);
        await r.clearData();
        final d = await r.loadData();
        expect(d.accounts, isEmpty);
        expect(d.transactions, isEmpty);
        final settings = await r.loadSettings();
        expect(settings[SettingKeys.themeMode], 'dark');
        expect(settings[SettingKeys.accountOrder], isNull);
        expect(settings[SettingKeys.categoryOrder], isNull);
      },
    );
  });
}
