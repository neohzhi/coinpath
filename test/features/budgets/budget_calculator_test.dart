import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/budgets/domain/budget_calculator.dart';

TransactionItem exp(
  double amount,
  DateTime date, {
  String cat = 'food',
  TransactionType type = TransactionType.expense,
}) => TransactionItem(
  id: '${date.microsecondsSinceEpoch}$amount$cat',
  title: 't',
  amount: amount,
  type: type,
  accountId: 'a',
  categoryId: cat,
  date: date,
);

Budget monthly({
  double limit = 500,
  bool rollover = true,
  double opening = 0,
  DateTime? created,
  List<String> cats = const ['food'],
}) => Budget(
  id: 'b',
  name: 'Food',
  limitAmount: limit,
  categoryIds: cats,
  rolloverEnabled: rollover,
  rolloverAmount: opening,
  createdAt: created ?? DateTime(2026, 1, 10),
);

void main() {
  final now = DateTime(2026, 11, 15, 12);

  group('period boundaries', () {
    test('monthly / yearly / daily', () {
      expect(
        BudgetCalculator.periodStart(BudgetPeriod.monthly, now),
        DateTime(2026, 11, 1),
      );
      expect(
        BudgetCalculator.nextPeriodStart(
          BudgetPeriod.monthly,
          DateTime(2026, 12, 1),
        ),
        DateTime(2027, 1, 1),
      );
      expect(
        BudgetCalculator.periodStart(BudgetPeriod.yearly, now),
        DateTime(2026, 1, 1),
      );
      expect(
        BudgetCalculator.periodStart(BudgetPeriod.daily, now),
        DateTime(2026, 11, 15),
      );
    });
    test('weeks start on Monday, including across a month boundary', () {
      // 2026-11-15 is a Sunday -> week started Monday 2026-11-09
      expect(
        BudgetCalculator.periodStart(BudgetPeriod.weekly, now),
        DateTime(2026, 11, 9),
      );
      // Wednesday 2026-12-02 -> Monday 2026-11-30
      expect(
        BudgetCalculator.periodStart(
          BudgetPeriod.weekly,
          DateTime(2026, 12, 2),
        ),
        DateTime(2026, 11, 30),
      );
      expect(
        BudgetCalculator.nextPeriodStart(
          BudgetPeriod.weekly,
          DateTime(2026, 11, 30),
        ),
        DateTime(2026, 12, 7),
      );
    });
  });

  group('spent', () {
    test('only expenses in matching categories inside the current period', () {
      final tx = [
        exp(100, DateTime(2026, 11, 2)),
        exp(50, DateTime(2026, 11, 14), cat: 'food'),
        exp(999, DateTime(2026, 11, 3), cat: 'other'), // other category
        exp(
          40,
          DateTime(2026, 11, 4),
          type: TransactionType.income,
        ), // income ignored
        exp(70, DateTime(2026, 10, 31, 23, 59)), // previous month
        exp(
          80,
          DateTime(2026, 12, 1),
        ), // future period must not count (old code counted it)
      ];
      final s = BudgetCalculator.status(monthly(rollover: false), tx, now: now);
      expect(s.spent, 150.0);
      expect(s.limit, 500.0);
      expect(s.remaining, 350.0);
    });
    test('empty category list means all categories', () {
      final tx = [
        exp(10, DateTime(2026, 11, 2), cat: 'a'),
        exp(20, DateTime(2026, 11, 3), cat: 'b'),
      ];
      expect(
        BudgetCalculator.status(
          monthly(cats: const [], rollover: false),
          tx,
          now: now,
        ).spent,
        30.0,
      );
    });
    test('transaction exactly at period start is included', () {
      final tx = [exp(10, DateTime(2026, 11, 1))];
      expect(
        BudgetCalculator.status(monthly(rollover: false), tx, now: now).spent,
        10.0,
      );
    });
  });

  group('automatic rollover', () {
    test('unspent money carries into the next period', () {
      // created Sep: Sep spent 400 (carry 100), Oct spent 450 (carry 100+500-450=150)
      final tx = [
        exp(400, DateTime(2026, 9, 5)),
        exp(450, DateTime(2026, 10, 5)),
        exp(100, DateTime(2026, 11, 5)),
      ];
      final s = BudgetCalculator.status(
        monthly(created: DateTime(2026, 9, 1)),
        tx,
        now: now,
      );
      expect(s.carriedOver, 150.0);
      expect(s.limit, 650.0);
      expect(s.spent, 100.0);
      expect(s.remaining, 550.0);
    });
    test('overspending reduces the next limit', () {
      final tx = [exp(700, DateTime(2026, 10, 5))];
      final s = BudgetCalculator.status(
        monthly(created: DateTime(2026, 10, 1)),
        tx,
        now: now,
      );
      expect(s.carriedOver, -200.0);
      expect(s.limit, 300.0);
    });
    test('opening rollover entered by the user is honoured', () {
      final s = BudgetCalculator.status(
        monthly(opening: 42.5, created: DateTime(2026, 11, 1)),
        const [],
        now: now,
      );
      expect(s.carriedOver, 42.5);
      expect(s.limit, 542.5);
    });
    test('opening rollover carries through empty periods', () {
      // created Sep with +50 opening, nothing spent:
      //   after Sep: 500 + 50  = 550
      //   after Oct: 500 + 550 = 1050  -> carried into Nov, so Nov limit = 1550
      final s = BudgetCalculator.status(
        monthly(opening: 50, created: DateTime(2026, 9, 1)),
        const [],
        now: now,
      );
      expect(s.carriedOver, 1050.0);
      expect(s.limit, 1550.0);
    });
    test('disabled rollover ignores history and opening balance', () {
      final tx = [exp(10, DateTime(2026, 10, 5))];
      final s = BudgetCalculator.status(
        monthly(rollover: false, opening: 99, created: DateTime(2026, 1, 1)),
        tx,
        now: now,
      );
      expect(s.carriedOver, 0.0);
      expect(s.limit, 500.0);
    });
    test('very old daily budget stays bounded', () {
      final s = BudgetCalculator.status(
        Budget(
          id: 'd',
          name: 'd',
          limitAmount: 10,
          categoryIds: const [],
          period: BudgetPeriod.daily,
          createdAt: DateTime(2000, 1, 1),
        ),
        const [],
        now: now,
      );
      // 120 history days * 10 = 1200 carried
      expect(s.carriedOver, 1200.0);
    });
  });

  group('status flags', () {
    test('near / over / progress', () {
      final near = BudgetCalculator.status(monthly(rollover: false), [
        exp(420, DateTime(2026, 11, 2)),
      ], now: now);
      expect(near.isNear, isTrue);
      expect(near.isOver, isFalse);
      final over = BudgetCalculator.status(monthly(rollover: false), [
        exp(520, DateTime(2026, 11, 2)),
      ], now: now);
      expect(over.isOver, isTrue);
      expect(over.progress, 1.0);
      final fresh = BudgetCalculator.status(
        monthly(rollover: false),
        const [],
        now: now,
      );
      expect(fresh.progress, 0.0);

      final negLimit = BudgetCalculator.status(
        monthly(rollover: true, opening: -600, created: now),
        const [],
        now: now,
      );
      expect(negLimit.isOver, isTrue);
      expect(negLimit.progress, 1.0);
      expect(negLimit.usageRatio, 1.2);
      expect(negLimit.percentUsed, 120);

      final zeroLimit = BudgetCalculator.status(
        monthly(rollover: true, opening: -500, created: now),
        const [],
        now: now,
      );
      expect(zeroLimit.isOver, isFalse);
      expect(zeroLimit.usageRatio, 1.0);
      expect(zeroLimit.percentUsed, 100);

      final negWithSpend = BudgetCalculator.status(
        monthly(rollover: true, opening: -600, created: now),
        [exp(150, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(negWithSpend.isOver, isTrue);
      expect(negWithSpend.usageRatio, 1.5);
      expect(negWithSpend.percentUsed, 150);

      final zeroBaseFresh = BudgetCalculator.status(
        monthly(limit: 0, rollover: false),
        const [],
        now: now,
      );
      expect(zeroBaseFresh.usageRatio, 0.0);
      expect(zeroBaseFresh.percentUsed, 0);

      final zeroBaseOver = BudgetCalculator.status(
        monthly(limit: 0, rollover: false),
        [exp(10, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(zeroBaseOver.isOver, isTrue);
      expect(zeroBaseOver.usageRatio, 1.0);
      expect(zeroBaseOver.percentUsed, 100);

      final negSpent = BudgetCalculator.status(
        monthly(limit: 100, rollover: false),
        [exp(-20, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(negSpent.usageRatio, 0.0);
      expect(negSpent.percentUsed, 0);
    });

    test('usageRatio and percentUsed remain uncapped when overspent', () {
      final healthy = BudgetCalculator.status(monthly(rollover: false), [
        exp(250, DateTime(2026, 11, 2)),
      ], now: now);
      expect(healthy.usageRatio, 0.5);
      expect(healthy.percentUsed, 50);

      final near = BudgetCalculator.status(monthly(rollover: false), [
        exp(420, DateTime(2026, 11, 2)),
      ], now: now);
      expect(near.isNear, isTrue);
      expect(near.percentUsed, 84);

      final over = BudgetCalculator.status(monthly(rollover: false), [
        exp(625, DateTime(2026, 11, 2)),
      ], now: now);
      expect(over.isOver, isTrue);
      expect(over.progress, 1.0);
      expect(over.usageRatio, 1.25);
      expect(over.percentUsed, 125);

      final fresh = BudgetCalculator.status(
        monthly(rollover: false),
        const [],
        now: now,
      );
      expect(fresh.percentUsed, 0);
      expect(fresh.usageRatio, 0.0);
    });
  });
}
