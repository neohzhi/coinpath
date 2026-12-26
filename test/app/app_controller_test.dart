import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/utils/money.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

TransactionItem tx(
  String id,
  double amount, {
  String account = 'acc_cash',
  String category = 'cat_food',
  TransactionType type = TransactionType.expense,
}) => TransactionItem(
  id: id,
  title: id,
  amount: amount,
  type: type,
  accountId: account,
  categoryId: category,
  date: DateTime(2026, 11, 1),
);

/// Repository whose transaction inserts always fail (simulates a disk error).
class _FailingRepo extends InMemoryLedgerRepository {
  @override
  Future<void> insertTransactions(List<TransactionItem> items) =>
      throw StateError('disk full');
}

/// Fails the first transaction insert only.
class _FailOnceRepo extends InMemoryLedgerRepository {
  var _failed = false;

  @override
  Future<void> insertTransactions(List<TransactionItem> items) {
    if (_failed) return super.insertTransactions(items);
    _failed = true;
    throw StateError('disk full');
  }
}

class _FailingSettingsRepo extends InMemoryLedgerRepository {
  @override
  Future<void> setSetting(String key, String value) =>
      throw StateError('disk full');
}

class _FailingDocsRepo extends InMemoryLedgerRepository {
  bool fail = false;

  @override
  Future<void> upsertDocs(
    DocKind kind,
    Map<String, Map<String, dynamic>> docs,
  ) => fail ? throw StateError('disk full') : super.upsertDocs(kind, docs);
}

class Harness {
  Harness(this.container, this.repo);
  final ProviderContainer container;
  final LedgerRepository repo;
  T read<T>(ProviderListenable<T> p) => container.read(p);
  AppController get ctl => container.read(appControllerProvider.notifier);
  AppData get data => container.read(appControllerProvider);
}

Future<Harness> boot([LedgerRepository? repository]) async {
  final repo = repository ?? InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  var n = 0;
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
      idGeneratorProvider.overrideWithValue(() => 'id${++n}'),
    ],
  );
  addTearDown(container.dispose);
  return Harness(container, repo);
}

Future<double> diskBalance(LedgerRepository r, String id) async =>
    (await r.loadData()).accounts.firstWhere((a) => a.id == id).balance;

void main() {
  group('AppBootstrap', () {
    test(
      'fresh install: one empty account, default categories, no demo data',
      () async {
        final h = await boot();
        expect(h.data.accounts.length, 1);
        expect(h.data.accounts.single.balance, 0.0);
        expect(
          h.data.categories.any((c) => c.id == SeedData.otherExpenseId),
          isTrue,
        );
        expect(h.data.transactions, isEmpty);
      },
    );

    test('settings are loaded into AppData', () async {
      final repo = InMemoryLedgerRepository();
      await repo.setSetting(SettingKeys.currency, 'MYR');
      await repo.setSetting(SettingKeys.currencySymbol, 'RM');
      await repo.setSetting(SettingKeys.themeMode, 'dark');
      await repo.setSetting(SettingKeys.privacyMode, 'true');
      final d = await AppBootstrap.load(repo, firstRunSeed: true);
      expect(d.currency, 'MYR');
      expect(d.currencySymbol, 'RM');
      expect(d.themeMode, AppThemeMode.dark);
      expect(d.isPrivacyMode, isTrue);
    });
  });

  group('AppData immutability', () {
    test('collections are read-only', () async {
      final h = await boot();
      expect(
        () => h.data.accounts.add(h.data.accounts.first),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('only the collections that changed get a new instance (what makes select() cheap)', () async {
      final h = await boot();
      final before = h.data;
      await h.ctl.addTransaction(tx('a', 5));
      final after = h.data;
      expect(identical(before.categories, after.categories), isTrue);
      expect(identical(before.budgets, after.budgets), isTrue);
      expect(identical(before.transactions, after.transactions), isFalse);
      expect(identical(before.accounts, after.accounts), isFalse);
    });
  });

  group('transactions', () {
    test('memory and disk agree after add, update and delete', () async {
      final h = await boot();
      await h.ctl.addTransaction(tx('a', 50));
      expect(h.data.accounts.single.balance, -50.0);
      expect(await diskBalance(h.repo, 'acc_cash'), -50.0);

      await h.ctl.updateTransaction(tx('a', 20));
      expect(h.data.accounts.single.balance, -20.0);
      expect(await diskBalance(h.repo, 'acc_cash'), -20.0);

      await h.ctl.deleteTransaction('a');
      expect(h.data.accounts.single.balance, 0.0);
      expect(await diskBalance(h.repo, 'acc_cash'), 0.0);
    });

    test('empty ids get generated ids; bulk add writes every row', () async {
      final h = await boot();
      await h.ctl.addTransactions([tx('', 1), tx('', 2), tx('', 3)]);
      expect((await h.repo.loadData()).transactions.map((t) => t.id).toSet(), {
        'id1',
        'id2',
        'id3',
      });
      expect(h.data.accounts.single.balance, -6.0);
    });

    test('transfers move money and conserve the total', () async {
      final h = await boot();
      await h.ctl.addAccount(
        const Account(
          id: 'b',
          name: 'B',
          type: AccountType.bank,
          balance: 100,
          colorValue: 1,
          iconCode: 2,
        ),
      );
      await h.ctl.addTransaction(
        TransactionItem(
          id: 't',
          title: 't',
          amount: 30,
          type: TransactionType.transfer,
          accountId: 'acc_cash',
          toAccountId: 'b',
          categoryId: 'cat_food',
          date: DateTime(2026, 11, 1),
        ),
      );
      expect(h.data.accounts.byId('acc_cash')!.balance, -30.0);
      expect(h.data.accounts.byId('b')!.balance, 130.0);
      expect(h.read(totalBalanceProvider), 100.0);
    });

    test(
      'a failed write re-syncs memory from disk (no phantom data)',
      () async {
        final h = await boot(_FailingRepo());
        await h.ctl.addTransaction(tx('a', 50));
        expect(h.data.transactions, isEmpty);
        expect(h.data.accounts.single.balance, 0.0);
        expect(h.container.read(saveFailureProvider), 1);
      },
    );

    test('a re-sync keeps writes that were queued behind a failure', () async {
      final h = await boot(_FailOnceRepo());
      final lost = h.ctl.addTransaction(tx('a', 50));
      final kept = h.ctl.addTransaction(tx('b', 20));
      await Future.wait([lost, kept]);
      expect(h.data.transactions.map((t) => t.id), ['b']);
      expect(h.data.accounts.single.balance, -20.0);
    });

    test('a failed setting write is reverted and reported', () async {
      final h = await boot(_FailingSettingsRepo());
      h.ctl.togglePrivacyMode();
      await pumpEventQueue();
      expect(h.data.isPrivacyMode, isFalse);
      expect(h.container.read(saveFailureProvider), 1);
    });

    test('logging a template reports a failed save', () async {
      final h = await boot(_FailingRepo());
      final account = h.data.accounts.single.id;
      await h.ctl.addTemplate(
        TransactionTemplate(
          id: '',
          name: 'Coffee',
          title: 'Coffee',
          amount: 5,
          type: TransactionType.expense,
          accountId: account,
          categoryId: 'cat_food',
        ),
      );
      final result = await h.ctl.logTemplate(h.data.templates.single.id);
      expect(result.ok, isFalse);
      expect(h.data.transactions, isEmpty);
    });

    test('a failed template reorder leaves the saved order', () async {
      final repo = _FailingDocsRepo();
      final h = await boot(repo);
      for (final name in ['A', 'B']) {
        await h.ctl.addTemplate(
          TransactionTemplate(
            id: '',
            name: name,
            title: name,
            amount: 1,
            type: TransactionType.expense,
            accountId: h.data.accounts.single.id,
            categoryId: 'cat_food',
          ),
        );
      }
      repo.fail = true;
      await h.ctl.reorderTemplates(0, 1);
      expect(h.data.templates.map((t) => t.name), ['A', 'B']);
    });
  });

  group('referential rules', () {
    test('deleting an account that has transactions is refused', () async {
      final h = await boot();
      await h.ctl.addAccount(
        const Account(
          id: 'b',
          name: 'B',
          type: AccountType.bank,
          balance: 0,
          colorValue: 1,
          iconCode: 2,
        ),
      );
      await h.ctl.addTransaction(tx('a', 5, account: 'b'));
      expect(await h.ctl.deleteAccount('b'), isNotNull);
      expect(h.data.accounts.length, 2);
    });

    test('the last account cannot be deleted', () async {
      final h = await boot();
      expect(await h.ctl.deleteAccount('acc_cash'), isNotNull);
    });

    test('deleting a category moves its transactions to "Other", in memory and on disk', () async {
      final h = await boot();
      await h.ctl.addTransaction(tx('a', 5, category: 'cat_food'));
      expect(await h.ctl.deleteCategory('cat_food'), isNull);
      expect(h.data.transactions.single.categoryId, SeedData.otherExpenseId);
      expect(
        (await h.repo.loadData()).transactions.single.categoryId,
        SeedData.otherExpenseId,
      );
    });

    test('the catch-all category cannot be deleted', () async {
      final h = await boot();
      expect(await h.ctl.deleteCategory(SeedData.otherExpenseId), isNotNull);
    });
  });

  group('backup, restore, reset', () {
    test('restore replaces data, bad files change nothing, and undo brings the old data back', () async {
      final h = await boot();
      await h.ctl.addTransaction(tx('keep', 10));
      final backup = h.ctl.exportBackup();
      await h.ctl.addTransaction(tx('later', 5));

      expect(await h.ctl.restoreBackup('not json'), isNotNull);
      expect(h.data.transactions.length, 2);

      expect(await h.ctl.restoreBackup(backup), isNull);
      expect(h.data.transactions.map((t) => t.id), ['keep']);
      expect(h.data.hasUndoSnapshot, isTrue);

      expect(await h.ctl.undoLastRestore(), isTrue);
      expect(h.data.transactions.length, 2);
    });

    test(
      'reset clears data, keeps the app usable, and can be undone',
      () async {
        final h = await boot();
        await h.ctl.addTransaction(tx('a', 5));
        await h.ctl.resetAll();
        expect(h.data.transactions, isEmpty);
        expect(h.data.accounts.length, 1);
        expect(await h.ctl.undoLastRestore(), isTrue);
        expect(h.data.transactions.length, 1);
      },
    );
  });

  group('settings & formatting', () {
    test('settings persist through the repository', () async {
      final h = await boot();
      h.ctl.setCurrency('MYR', 'RM');
      h.ctl.togglePrivacyMode();
      h.ctl.setThemeMode(AppThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      final saved = await h.repo.loadSettings();
      expect(saved[SettingKeys.currency], 'MYR');
      expect(saved[SettingKeys.privacyMode], 'true');
      expect(saved[SettingKeys.themeMode], 'dark');
      expect(h.data.themeMode, AppThemeMode.dark);
    });

    test(
      'formatAmount: grouping, sign, symbol, privacy, zero-decimal currencies',
      () async {
        final h = await boot();
        expect(h.read(moneyProvider).format(1234567.891), '\$1,234,567.89');
        expect(h.read(moneyProvider).format(-5), '-\$5.00');
        expect(h.read(moneyProvider).format(0.004), '\$0.00');
        expect(
          h.read(moneyProvider).format(1234.5, showSymbol: false),
          '1,234.50',
        );
        h.ctl.setCurrency('JPY', '¥');
        expect(h.read(moneyProvider).format(1234567), '¥1,234,567');
        h.ctl.togglePrivacyMode();
        expect(h.read(moneyProvider).format(5), '••••••');
        expect(h.read(moneyProvider).format(5, hideInPrivacy: false), '¥5');
      },
    );

    test(
      'currencyDecimals follows the currency (money fields use it)',
      () async {
        final h = await boot();
        expect(h.read(moneyProvider).decimals, 2);
        h.ctl.setCurrency('JPY', '¥');
        expect(h.read(moneyProvider).decimals, 0);
        h.ctl.setCurrency('MYR', 'RM');
        expect(h.read(moneyProvider).decimals, 2);
      },
    );

    test('Money.formatGrouped edge cases', () {
      expect(Money.formatGrouped(0), '0.00');
      expect(Money.formatGrouped(999.999), '1,000.00');
      expect(Money.formatGrouped(100), '100.00');
      expect(Money.formatGrouped(1000), '1,000.00');
      expect(Money.formatGrouped(12345, decimals: 0), '12,345');
    });
  });

  group('derived values', () {
    test('monthly totals, month sums and net worth', () async {
      final h = await boot();
      final now = DateTime.now();
      await h.ctl.addTransactions([
        TransactionItem(
          id: 'i',
          title: 'pay',
          amount: 100,
          type: TransactionType.income,
          accountId: 'acc_cash',
          categoryId: 'cat_salary',
          date: now,
        ),
        TransactionItem(
          id: 'e',
          title: 'food',
          amount: 30,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: now,
        ),
      ]);
      expect(
        h.data.transactions.monthTotal(TransactionType.income, DateTime.now()),
        100.0,
      );
      expect(
        h.data.transactions.monthTotal(TransactionType.expense, DateTime.now()),
        30.0,
      );
      expect(h.read(netWorthProvider), 70.0);
      final last = h.data.transactions.monthlyTotals(now: DateTime.now()).last;
      expect(last.income, 100.0);
      expect(last.expense, 30.0);
    });

    test('frequent payees are case-insensitive and ranked', () async {
      final h = await boot();
      await h.ctl.addTransactions([
        TransactionItem(
          id: '',
          title: 'Tea',
          amount: 1,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime(2026, 1, 1),
        ),
        TransactionItem(
          id: '',
          title: 'Coffee',
          amount: 1,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime(2026, 1, 1),
        ),
        TransactionItem(
          id: '',
          title: 'coffee',
          amount: 1,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime(2026, 1, 2),
        ),
      ]);
      expect(
        h.read(frequentPayeesProvider).map((s) => s.toLowerCase()),
        equals(['coffee', 'tea']),
      );
    });

    test(
      'undoLastRestore reverts currency back to USD on fresh install',
      () async {
        final h = await boot();
        final foreign = BackupData(
          accounts: h.data.accounts,
          categories: h.data.categories,
          currency: 'EUR',
          currencySymbol: '€',
        );
        final encoded = BackupCodec.encode(foreign);
        expect(await h.ctl.restoreBackup(encoded), isNull);
        expect(h.data.currency, 'EUR');

        expect(await h.ctl.undoLastRestore(), isTrue);
        expect(h.data.currency, 'USD');
        expect(h.data.currencySymbol, r'$');
      },
    );

    test(
      'undoLastRestore keeps unreadable snapshot instead of silently deleting it and returns false',
      () async {
        final h = await boot();
        await h.repo.setSetting(SettingKeys.preRestoreSnapshot, '{bad json');
        expect(await h.ctl.undoLastRestore(), isFalse);
        expect(
          await h.repo.getSetting(SettingKeys.preRestoreSnapshot),
          '{bad json',
        );
      },
    );

    test(
      'addTransaction deduplicates matching id without doubling balance',
      () async {
        final h = await boot();
        final item = tx('dup_1', 25);
        await h.ctl.addTransaction(item);
        await h.ctl.addTransaction(item);
        expect(h.data.transactions.where((t) => t.id == 'dup_1'), hasLength(1));
        expect(h.data.accounts.byId('acc_cash')!.balance, -25.0);
      },
    );

    test('deleteGoal removes goal and addGoal restores it at index', () async {
      final h = await boot();
      final g1 = SavingsGoal(
        id: 'g1',
        name: 'First',
        targetAmount: 100,
        currentAmount: 0,
        targetDate: DateTime(2027, 1, 1),
        colorValue: 0xFF00897B,
        iconCode: 0,
      );
      final g2 = g1.copyWith(id: 'g2', name: 'Second');
      await h.ctl.addGoal(g1);
      await h.ctl.addGoal(g2);
      await h.ctl.deleteGoal('g1');
      expect(h.data.goals.map((g) => g.id), ['g2']);
      await h.ctl.addGoal(g1, index: 0);
      expect(h.data.goals.map((g) => g.id), ['g1', 'g2']);
    });

    test(
      'logSubscriptionPayment validates refs, updates lastPaidDate, and undo reverts both',
      () async {
        final h = await boot();
        const badAccount = Subscription(
          id: 'sub_bad_acc',
          name: 'Ghost',
          amount: 12,
          cycle: BillingCycle.monthly,
          billingDay: 10,
          categoryId: 'cat_food',
          accountId: 'missing_acc',
        );
        await h.ctl.addSubscription(badAccount);
        final badAccRes = await h.ctl.logSubscriptionPayment(badAccount);
        expect(badAccRes.ok, isFalse);
        expect(h.data.transactions, isEmpty);

        const badCat = Subscription(
          id: 'sub_bad_cat',
          name: 'SalarySub',
          amount: 12,
          cycle: BillingCycle.monthly,
          billingDay: 10,
          categoryId: 'cat_salary',
          accountId: 'acc_cash',
        );
        await h.ctl.addSubscription(badCat);
        final badCatRes = await h.ctl.logSubscriptionPayment(badCat);
        expect(badCatRes.ok, isFalse);
        expect(h.data.transactions, isEmpty);

        const valid = Subscription(
          id: 'sub_ok',
          name: 'Music',
          amount: 15,
          cycle: BillingCycle.monthly,
          billingDay: 10,
          categoryId: 'cat_food',
          accountId: 'acc_cash',
          iconName: 'music',
        );
        await h.ctl.addSubscription(valid);
        final okRes = await h.ctl.logSubscriptionPayment(valid);
        expect(okRes.ok, isTrue);
        final logged = okRes.transaction!;
        expect(h.data.transactions.where((t) => t.id == logged.id), hasLength(1));
        final updatedSub = h.data.subscriptions.firstWhere(
          (s) => s.id == 'sub_ok',
        );
        expect(updatedSub.lastPaidDate, logged.date);
        expect(updatedSub.iconName, 'music');

        await h.ctl.undoSubscriptionPayment(
          logged.id,
          okRes.previousSubscription!,
        );
        expect(h.data.transactions.where((t) => t.id == logged.id), isEmpty);
        final revertedSub = h.data.subscriptions.firstWhere(
          (s) => s.id == 'sub_ok',
        );
        expect(revertedSub.lastPaidDate, isNull);
      },
    );

    test(
      'logSubscriptionPayment returns failure and does not mark paid when insert fails',
      () async {
        final h = await boot(_FailingRepo());
        const valid = Subscription(
          id: 'sub_fail',
          name: 'Cloud',
          amount: 9,
          cycle: BillingCycle.monthly,
          billingDay: 5,
          categoryId: 'cat_food',
          accountId: 'acc_cash',
        );
        await h.ctl.addSubscription(valid);
        final res = await h.ctl.logSubscriptionPayment(valid);
        expect(res.ok, isFalse);
        final sub = h.data.subscriptions.firstWhere((s) => s.id == 'sub_fail');
        expect(sub.lastPaidDate, isNull);
      },
    );
  });
}
