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

    test('carried-in overspend counts toward effectiveSpent, progress, and percentUsed', () {
      // Base 5, overspent last period 1.50, spent 0 this period -> 1.50 / 5.00 = 30%
      final s0 = BudgetCalculator.status(
        monthly(limit: 5, rollover: true, opening: -1.5, created: now),
        const [],
        now: now,
      );
      expect(s0.carriedInOverspend, 1.5);
      expect(s0.effectiveSpent, 1.5);
      expect(s0.totalLimit, 5.0);
      expect(s0.limit, 3.5);
      expect(s0.remaining, 3.5);
      expect(s0.progress, 0.3);
      expect(s0.usageRatio, 0.3);
      expect(s0.percentUsed, 30);
      expect(s0.isNear, isFalse);
      expect(s0.isOver, isFalse);

      // Spend 2.50 -> 4.00 / 5.00 = 80% (near limit)
      final sNear = BudgetCalculator.status(
        monthly(limit: 5, rollover: true, opening: -1.5, created: now),
        [exp(2.5, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(sNear.effectiveSpent, 4.0);
      expect(sNear.remaining, 1.0);
      expect(sNear.progress, 0.8);
      expect(sNear.percentUsed, 80);
      expect(sNear.isNear, isTrue);
      expect(sNear.isOver, isFalse);

      // Spend 3.50 -> 5.00 / 5.00 = 100% (exact exhaustion, not over)
      final sExact = BudgetCalculator.status(
        monthly(limit: 5, rollover: true, opening: -1.5, created: now),
        [exp(3.5, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(sExact.effectiveSpent, 5.0);
      expect(sExact.remaining, 0.0);
      expect(sExact.progress, 1.0);
      expect(sExact.percentUsed, 100);
      expect(sExact.isNear, isTrue);
      expect(sExact.isOver, isFalse);

      // Spend 4.00 -> 5.50 / 5.00 = 110% (over limit)
      final sOver = BudgetCalculator.status(
        monthly(limit: 5, rollover: true, opening: -1.5, created: now),
        [exp(4.0, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(sOver.effectiveSpent, 5.5);
      expect(sOver.remaining, -0.5);
      expect(sOver.progress, 1.0);
      expect(sOver.usageRatio, 1.1);
      expect(sOver.percentUsed, 110);
      expect(sOver.isNear, isFalse);
      expect(sOver.isOver, isTrue);
    });

    test('overspend alone triggers near, exact 100%, and over states', () {
      final near = BudgetCalculator.status(
        monthly(limit: 5, rollover: true, opening: -4.0, created: now),
        const [],
        now: now,
      );
      expect(near.isNear, isTrue);
      expect(near.isOver, isFalse);
      expect(near.progress, 0.8);
      expect(near.percentUsed, 80);

      final exact = BudgetCalculator.status(
        monthly(limit: 500, rollover: true, opening: -500, created: now),
        const [],
        now: now,
      );
      expect(exact.isNear, isTrue);
      expect(exact.isOver, isFalse);
      expect(exact.progress, 1.0);
      expect(exact.percentUsed, 100);

      final over = BudgetCalculator.status(
        monthly(limit: 500, rollover: true, opening: -600, created: now),
        const [],
        now: now,
      );
      expect(over.isOver, isTrue);
      expect(over.isNear, isFalse);
      expect(over.progress, 1.0);
      expect(over.percentUsed, 120);
    });

    test('positive rollover increases totalLimit and leaves effectiveSpent == spent', () {
      final s = BudgetCalculator.status(
        monthly(limit: 500, rollover: true, opening: 150, created: now),
        [exp(130, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(s.carriedInOverspend, 0.0);
      expect(s.totalLimit, 650.0);
      expect(s.effectiveSpent, 130.0);
      expect(s.remaining, 520.0);
      expect(s.percentUsed, 20);
      expect(s.progress, 0.2);
    });

    test('floating-point precision and 99.9% rounding guards', () {
      // 0.10 + 0.20 == 0.30000000000000004 in IEEE 754
      final exactThird = BudgetCalculator.status(
        monthly(limit: 0.30, rollover: false),
        [exp(0.10, DateTime(2026, 11, 2)), exp(0.20, DateTime(2026, 11, 3))],
        now: now,
      );
      expect(exactThird.remaining, 0.0);
      expect(exactThird.isOver, isFalse);
      expect(exactThird.percentUsed, 100);

      // 3.0 * 0.8 == 2.4000000000000004 in IEEE 754
      final nearEdge = BudgetCalculator.status(
        monthly(limit: 3.00, rollover: false),
        [exp(2.40, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(nearEdge.isNear, isTrue);
      expect(nearEdge.percentUsed, 80);

      final belowNear = BudgetCalculator.status(
        monthly(limit: 3.00, rollover: false),
        [exp(2.39, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(belowNear.isNear, isFalse);

      // 999 / 1000 = 99.9% rounds to 100, but remaining > 0 caps display at 99%
      final almostFull = BudgetCalculator.status(
        monthly(limit: 1000, rollover: false),
        [exp(999, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(almostFull.remaining, 1.0);
      expect(almostFull.isOver, isFalse);
      expect(almostFull.isNear, isTrue);
      expect(almostFull.percentUsed, 99);
    });

    test('zero and negative baseLimit edge cases', () {
      final zeroNegCarry = BudgetCalculator.status(
        monthly(limit: 0, rollover: true, opening: -10, created: now),
        const [],
        now: now,
      );
      expect(zeroNegCarry.isOver, isTrue);
      expect(zeroNegCarry.progress, 1.0);
      expect(zeroNegCarry.percentUsed, 100);
      expect(zeroNegCarry.remaining, -10.0);

      final zeroPosCarry = BudgetCalculator.status(
        monthly(limit: 0, rollover: true, opening: 50, created: now),
        [exp(40, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(zeroPosCarry.totalLimit, 50.0);
      expect(zeroPosCarry.percentUsed, 80);
      expect(zeroPosCarry.isNear, isTrue);
      expect(zeroPosCarry.isOver, isFalse);

      final negBase = BudgetCalculator.status(
        monthly(limit: -100, rollover: false),
        const [],
        now: now,
      );
      expect(negBase.isOver, isTrue);
      expect(negBase.progress, 1.0);
      expect(negBase.percentUsed, 100);
    });

    test('negative spent (refunds) interacting with negative rollover', () {
      final partial = BudgetCalculator.status(
        monthly(limit: 100, rollover: true, opening: -50, created: now),
        [exp(-20, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(partial.effectiveSpent, 30.0);
      expect(partial.remaining, 70.0);
      expect(partial.percentUsed, 30);

      final exceedsCarry = BudgetCalculator.status(
        monthly(limit: 100, rollover: true, opening: -50, created: now),
        [exp(-60, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(exceedsCarry.effectiveSpent, -10.0);
      expect(exceedsCarry.usageRatio, 0.0);
      expect(exceedsCarry.progress, 0.0);
      expect(exceedsCarry.percentUsed, 0);
      expect(exceedsCarry.remaining, 110.0);

      final rescuesDeficit = BudgetCalculator.status(
        monthly(limit: 100, rollover: true, opening: -150, created: now),
        [exp(-60, DateTime(2026, 11, 2))],
        now: now,
      );
      expect(rescuesDeficit.effectiveSpent, 90.0);
      expect(rescuesDeficit.remaining, 10.0);
      expect(rescuesDeficit.isOver, isFalse);
      expect(rescuesDeficit.isNear, isTrue);
      expect(rescuesDeficit.percentUsed, 90);
    });

    test('non-finite and extreme finite value guards', () {
      final nonFinite = BudgetStatus(
        spent: double.nan,
        baseLimit: double.infinity,
        carriedOver: double.negativeInfinity,
        periodStart: DateTime(2026, 11, 1),
        periodEnd: DateTime(2026, 12, 1),
      );
      expect(nonFinite.effectiveSpent, 0.0);
      expect(nonFinite.totalLimit, 0.0);
      expect(nonFinite.remaining, 0.0);
      expect(nonFinite.usageRatio, 0.0);
      expect(nonFinite.progress, 0.0);
      expect(nonFinite.percentUsed, 0);
      expect(nonFinite.isOver, isFalse);
      expect(nonFinite.isNear, isFalse);

      final withBadTx = BudgetCalculator.status(
        monthly(limit: 100, rollover: true, created: DateTime(2026, 10, 1)),
        [
          exp(double.nan, DateTime(2026, 10, 5)),
          exp(double.infinity, DateTime(2026, 11, 2)),
          exp(25, DateTime(2026, 11, 3)),
        ],
        now: now,
      );
      expect(withBadTx.spent, 25.0);
      expect(withBadTx.carriedOver, 100.0);

      final extreme = BudgetStatus(
        spent: 8e14,
        baseLimit: 1e15,
        carriedOver: 0,
        periodStart: DateTime(2026, 11, 1),
        periodEnd: DateTime(2026, 12, 1),
      );
      expect(extreme.isNear, isTrue);
      expect(extreme.isOver, isFalse);
      expect(extreme.percentUsed, 80);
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
