import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

void main() {
  const utcIso = '2026-06-15T12:00:00Z';

  test(
    'domain model fromJson factories normalize UTC timestamps to local time',
    () {
      final budget = Budget.fromJson({
        'id': 'b1',
        'name': 'Food',
        'limitAmount': 100,
        'createdAt': utcIso,
      });
      expect(budget.createdAt.isUtc, isFalse);

      final goal = SavingsGoal.fromJson({
        'id': 'g1',
        'name': 'Trip',
        'targetAmount': 500,
        'currentAmount': 50,
        'targetDate': utcIso,
        'contributions': [
          {'id': 'gc1', 'amount': 50, 'date': utcIso},
        ],
      });
      expect(goal.targetDate.isUtc, isFalse);
      expect(goal.contributions.single.date.isUtc, isFalse);

      final loan = LoanItem.fromJson({
        'id': 'l1',
        'contactName': 'Sam',
        'amount': 100,
        'remainingAmount': 50,
        'type': 'lent',
        'dueDate': utcIso,
        'payments': [
          {'id': 'lp1', 'amount': 50, 'date': utcIso},
        ],
      });
      expect(loan.dueDate!.isUtc, isFalse);
      expect(loan.payments.single.date.isUtc, isFalse);

      final split = BillSplit.fromJson({
        'id': 'bs1',
        'title': 'Dinner',
        'totalAmount': 60,
        'createdAt': utcIso,
      });
      expect(split.createdAt.isUtc, isFalse);

      final asset = AssetItem.fromJson({
        'id': 'a1',
        'name': 'Stock',
        'value': 1000,
        'type': 'stocks',
        'updatedAt': utcIso,
      });
      expect(asset.updatedAt.isUtc, isFalse);

      final transaction = TransactionItem.fromJson({
        'id': 't1',
        'title': 'Coffee',
        'amount': 5,
        'type': 'expense',
        'accountId': 'acc_cash',
        'categoryId': 'cat_food',
        'date': utcIso,
      });
      expect(transaction.date.isUtc, isFalse);

      final subscription = Subscription.fromJson({
        'id': 's1',
        'name': 'Stream',
        'amount': 10,
        'cycle': 'monthly',
        'billingDay': 15,
        'categoryId': 'cat_food',
        'accountId': 'acc_cash',
        'lastPaidDate': utcIso,
      });
      expect(subscription.lastPaidDate!.isUtc, isFalse);
    },
  );
}
