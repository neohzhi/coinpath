import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/balance_effects.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

TransactionItem t(TransactionType type, double amount, {String? to}) =>
    TransactionItem(
      id: 'x',
      title: 'x',
      amount: amount,
      type: type,
      accountId: 'a',
      toAccountId: to,
      categoryId: 'c',
      date: DateTime(2026, 1, 1),
    );

void main() {
  test('income / expense / transfer effects in minor units', () {
    expect(balanceDeltasMinor(t(TransactionType.income, 12.34)), {'a': 1234});
    expect(balanceDeltasMinor(t(TransactionType.expense, 12.34)), {'a': -1234});
    expect(balanceDeltasMinor(t(TransactionType.transfer, 5, to: 'b')), {
      'a': -500,
      'b': 500,
    });
  });
  test('reverse is the exact opposite', () {
    final tx = t(TransactionType.transfer, 5.55, to: 'b');
    expect(
      combineDeltas([
        balanceDeltasMinor(tx),
        balanceDeltasMinor(tx, reverse: true),
      ]),
      isEmpty,
    );
  });
  test('0.1 + 0.2 style amounts are exact in minor units', () {
    expect(
      balanceDeltasMinor(t(TransactionType.income, 0.1))['a']! +
          balanceDeltasMinor(t(TransactionType.income, 0.2))['a']!,
      30,
    );
  });
  test(
    'transfer without a destination only debits (matches legacy behaviour)',
    () {
      expect(balanceDeltasMinor(t(TransactionType.transfer, 5)), {'a': -500});
    },
  );
}
