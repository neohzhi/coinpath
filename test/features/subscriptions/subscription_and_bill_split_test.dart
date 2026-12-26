import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/core/utils/money.dart';

Subscription sub({
  required int day,
  BillingCycle cycle = BillingCycle.monthly,
  int? month,
}) => Subscription(
  id: 's',
  name: 'n',
  amount: 10,
  cycle: cycle,
  billingDay: day,
  billingMonth: month,
  categoryId: 'c',
  accountId: 'a',
);

void main() {
  group('Subscription.nextBillingDate', () {
    test(
      'today is the billing day -> due today (old code said next month)',
      () {
        final now = DateTime(2026, 11, 15, 15, 30);
        expect(sub(day: 15).nextBillingDateFrom(now), DateTime(2026, 11, 15));
        expect(sub(day: 15).daysUntilRenewalFrom(now), 0);
      },
    );
    test('day already passed rolls to next month, across year end', () {
      expect(
        sub(day: 5).nextBillingDateFrom(DateTime(2026, 12, 20)),
        DateTime(2027, 1, 5),
      );
    });
    test('day 31 uses the real last day of short months (old code clamped everything to 28)', () {
      expect(
        sub(day: 31).nextBillingDateFrom(DateTime(2026, 2, 10)),
        DateTime(2026, 2, 28),
      );
      expect(
        sub(day: 31).nextBillingDateFrom(DateTime(2028, 2, 10)),
        DateTime(2028, 2, 29),
      );
      expect(
        sub(day: 31).nextBillingDateFrom(DateTime(2026, 4, 10)),
        DateTime(2026, 4, 30),
      );
      expect(
        sub(day: 30).nextBillingDateFrom(DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );
    });
    test('yearly uses its billing month', () {
      final y = sub(day: 10, cycle: BillingCycle.yearly, month: 3);
      expect(
        y.nextBillingDateFrom(DateTime(2026, 11, 3)),
        DateTime(2027, 3, 10),
      );
      expect(
        y.nextBillingDateFrom(DateTime(2026, 1, 3)),
        DateTime(2026, 3, 10),
      );
      expect(
        y.nextBillingDateFrom(DateTime(2026, 3, 10)),
        DateTime(2026, 3, 10),
      );
    });
    test('legacy yearly without a month falls back to the current month', () {
      expect(
        sub(
          day: 20,
          cycle: BillingCycle.yearly,
        ).nextBillingDateFrom(DateTime(2026, 11, 3)),
        DateTime(2026, 11, 20),
      );
    });
    test('day count is DST-safe', () {
      // US DST ends 2026-11-01; local-midnight differences are 25h across it.
      final s = sub(day: 2);
      expect(s.daysUntilRenewalFrom(DateTime(2026, 10, 31, 10)), 2);
    });
    test('json round trip keeps billingMonth; legacy json still loads', () {
      final y = sub(day: 10, cycle: BillingCycle.yearly, month: 6);
      expect(Subscription.fromJson(y.toJson()).billingMonth, 6);
      final legacy = Subscription.fromJson({
        'id': 's',
        'name': 'n',
        'amount': 5,
        'cycle': 'yearly',
        'billingDay': 3,
        'categoryId': 'c',
        'accountId': 'a',
      });
      expect(legacy.billingMonth, isNull);
      expect(legacy.lastPaidDate, isNull);
    });
    test('lastPaidDate tracks paid cycle, advances next due date, and decodes UTC to local', () {
      final paidMonthly = sub(day: 15).copyWith(
        lastPaidDate: DateTime(2026, 11, 10),
      );
      expect(paidMonthly.isPaidForCurrentCycle(DateTime(2026, 11, 12)), isTrue);
      expect(
        paidMonthly.nextBillingDateFrom(DateTime(2026, 11, 12)),
        DateTime(2026, 12, 15),
      );
      expect(
        paidMonthly.isPaidForCurrentCycle(DateTime(2026, 11, 16)),
        isFalse,
      );
      expect(
        paidMonthly.copyWith(clearLastPaidDate: true).lastPaidDate,
        isNull,
      );

      final paidYearly = sub(
        day: 10,
        cycle: BillingCycle.yearly,
        month: 3,
      ).copyWith(lastPaidDate: DateTime(2026, 3, 5));
      expect(paidYearly.isPaidForCurrentCycle(DateTime(2026, 3, 8)), isTrue);
      expect(
        paidYearly.nextBillingDateFrom(DateTime(2026, 3, 8)),
        DateTime(2027, 3, 10),
      );
      expect(paidYearly.isPaidForCurrentCycle(DateTime(2026, 3, 11)), isFalse);

      final decodedUtc = Subscription.fromJson({
        'id': 's',
        'name': 'n',
        'amount': 10,
        'cycle': 'monthly',
        'billingDay': 15,
        'categoryId': 'c',
        'accountId': 'a',
        'lastPaidDate': '2026-06-15T12:00:00Z',
      });
      expect(decodedUtc.lastPaidDate, isNotNull);
      expect(decodedUtc.lastPaidDate!.isUtc, isFalse);
    });
  });

  group('BillSplit', () {
    test('uneven split sums exactly and can be fully collected', () {
      final shares = Money.splitEvenly(100, 3);
      final split = BillSplit(
        id: 'b',
        title: 'Dinner',
        totalAmount: 100,
        createdAt: DateTime(2026, 1, 1),
        participants: [
          for (var i = 0; i < 3; i++)
            BillParticipant(
              id: '$i',
              name: 'p$i',
              amountOwed: shares[i],
              hasPaid: true,
            ),
        ],
      );
      expect(split.totalCollected, 100.0);
      expect(
        split.totalCollected,
        split.totalAmount,
      ); // nothing left to collect
    });
  });
}
