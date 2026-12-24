import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/goals/domain/goal.dart';

class _H {
  _H(this.container, this.repo);
  final ProviderContainer container;
  final InMemoryLedgerRepository repo;
  AppController get ctl => container.read(appControllerProvider.notifier);
  AppData get data => container.read(appControllerProvider);

  /// What a fresh app launch would show: reload everything from the repository.
  Future<AppData> restart() => AppBootstrap.load(repo);
}

Future<_H> _boot() async {
  final repo = InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);
  return _H(container, repo);
}

Account account(String id) => Account(
  id: id,
  name: id,
  type: AccountType.bank,
  balance: 0,
  colorValue: 0xFF000000,
  iconCode: 0,
);

Budget budget(String id) => Budget(
  id: id,
  name: id,
  limitAmount: 100,
  categoryIds: const [],
  createdAt: DateTime(2026, 1, 1),
);

SavingsGoal goal(String id) => SavingsGoal(
  id: id,
  name: id,
  targetAmount: 100,
  currentAmount: 0,
  targetDate: DateTime(2027, 1, 1),
  colorValue: 0xFF000000,
  iconCode: 0,
);

List<String> ids(Iterable<dynamic> items) => [
  for (final i in items) i.id as String,
];

void main() {
  group('account order', () {
    test('reordering moves the account and survives a restart', () async {
      final h = await _boot();
      await h.ctl.addAccount(account('a1'));
      await h.ctl.addAccount(account('a2'));
      expect(ids(h.data.accounts), ['acc_cash', 'a1', 'a2']);

      await h.ctl.reorderAccounts(2, 0);

      expect(ids(h.data.accounts), ['a2', 'acc_cash', 'a1']);
      expect(ids((await h.restart()).accounts), ['a2', 'acc_cash', 'a1']);
    });

    test(
      'an account added after reordering goes to the end, also after a restart',
      () async {
        final h = await _boot();
        await h.ctl.addAccount(account('a1'));
        await h.ctl.reorderAccounts(1, 0);
        await h.ctl.addAccount(account('a2'));

        expect(ids(h.data.accounts), ['a1', 'acc_cash', 'a2']);
        expect(ids((await h.restart()).accounts), ['a1', 'acc_cash', 'a2']);
      },
    );

    test(
      'moving to the same place, or from an invalid index, changes nothing',
      () async {
        final h = await _boot();
        await h.ctl.addAccount(account('a1'));
        final before = h.data.accounts;

        await h.ctl.reorderAccounts(1, 1);
        await h.ctl.reorderAccounts(7, 0);
        await h.ctl.reorderAccounts(-1, 0);

        expect(identical(h.data.accounts, before), isTrue);
      },
    );

    test('undoing a delete puts the account back where it was', () async {
      final h = await _boot();
      await h.ctl.addAccount(account('a1'));
      await h.ctl.addAccount(account('a2'));
      await h.ctl.reorderAccounts(2, 0); // a2, acc_cash, a1

      final position = h.data.accounts.indexWhere((a) => a.id == 'acc_cash');
      final removed = h.data.accounts[position];
      expect(await h.ctl.deleteAccount('acc_cash'), isNull);
      await h.ctl.addAccount(removed, index: position);

      expect(ids(h.data.accounts), ['a2', 'acc_cash', 'a1']);
      expect(ids((await h.restart()).accounts), ['a2', 'acc_cash', 'a1']);
    });
  });

  group('budget order', () {
    test('reordering survives a restart; new budgets are appended', () async {
      final h = await _boot();
      await h.ctl.addBudget(budget('b1'));
      await h.ctl.addBudget(budget('b2'));
      await h.ctl.addBudget(budget('b3'));

      await h.ctl.reorderBudgets(0, 2);
      expect(ids(h.data.budgets), ['b2', 'b3', 'b1']);

      await h.ctl.addBudget(budget('b4'));
      expect(ids((await h.restart()).budgets), ['b2', 'b3', 'b1', 'b4']);
    });

    test('undoing a delete restores the position', () async {
      final h = await _boot();
      for (final id in ['b1', 'b2', 'b3']) {
        await h.ctl.addBudget(budget(id));
      }
      final removed = h.data.budgets[1];
      await h.ctl.deleteBudget('b2');
      await h.ctl.addBudget(removed, index: 1);

      expect(ids(h.data.budgets), ['b1', 'b2', 'b3']);
      expect(ids((await h.restart()).budgets), ['b1', 'b2', 'b3']);
    });
  });

  group('goal order', () {
    test('reordering survives a restart', () async {
      final h = await _boot();
      for (final id in ['g1', 'g2', 'g3']) {
        await h.ctl.addGoal(goal(id));
      }

      await h.ctl.reorderGoals(2, 0);

      expect(ids(h.data.goals), ['g3', 'g1', 'g2']);
      expect(ids((await h.restart()).goals), ['g3', 'g1', 'g2']);
    });
  });

  group('category order', () {
    List<String> idsIn(AppData d, {required bool income}) =>
        ids(d.categories.where((c) => c.isIncome == income));

    test('reordering one group keeps the other group untouched and survives a restart', () async {
      final h = await _boot();
      final expenseBefore = idsIn(h.data, income: false);
      final incomeBefore = idsIn(h.data, income: true);
      expect(expenseBefore.length, greaterThan(2));

      await h.ctl.reorderCategories(isIncome: false, oldIndex: 0, newIndex: 2);

      final expected = [...expenseBefore];
      expected.insert(2, expected.removeAt(0)); // first item ends up third
      expect(idsIn(h.data, income: false), expected);
      expect(idsIn(h.data, income: true), incomeBefore);

      final reloaded = await h.restart();
      expect(idsIn(reloaded, income: false), expected);
      expect(idsIn(reloaded, income: true), incomeBefore);
    });

    test('a moved-to-the-end category stays last for its group', () async {
      final h = await _boot();
      final expenseBefore = idsIn(h.data, income: false);

      await h.ctl.reorderCategories(
        isIncome: false,
        oldIndex: 0,
        newIndex: expenseBefore.length - 1,
      );

      expect(idsIn(h.data, income: false).last, expenseBefore.first);
    });

    test('an invalid move changes nothing', () async {
      final h = await _boot();
      final before = h.data.categories;

      await h.ctl.reorderCategories(isIncome: false, oldIndex: 99, newIndex: 0);
      await h.ctl.reorderCategories(isIncome: true, oldIndex: 0, newIndex: 0);

      expect(identical(h.data.categories, before), isTrue);
    });
  });
}
