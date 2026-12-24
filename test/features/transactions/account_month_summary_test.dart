import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/account_month_summary.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

final now = DateTime(2026, 11, 11);

TransactionItem t(
  double amount,
  TransactionType type,
  String account,
  DateTime date, {
  String? to,
}) => TransactionItem(
  id: '${date.microsecondsSinceEpoch}$amount$account',
  title: 't',
  amount: amount,
  type: type,
  accountId: account,
  toAccountId: to,
  categoryId: 'c',
  date: date,
);

void main() {
  group('summarizeAccountMonth', () {
    test('income and expense for the account only', () {
      final s = summarizeAccountMonth('a', [
        t(100, TransactionType.income, 'a', DateTime(2026, 11, 2)),
        t(30, TransactionType.expense, 'a', DateTime(2026, 11, 3)),
        t(
          999,
          TransactionType.expense,
          'b',
          DateTime(2026, 11, 3),
        ), // other account
      ], now);
      expect(s.income, 100.0);
      expect(s.expense, 30.0);
      expect(s.moneyIn, 100.0);
      expect(s.moneyOut, 30.0);
      expect(s.net, 70.0);
      expect(s.count, 2);
    });

    test('transfers count as money out of the source and money in to the destination', () {
      final tr = t(
        50,
        TransactionType.transfer,
        'a',
        DateTime(2026, 11, 5),
        to: 'b',
      );
      final a = summarizeAccountMonth('a', [tr], now);
      final b = summarizeAccountMonth('b', [tr], now);
      expect(a.moneyOut, 50.0);
      expect(a.moneyIn, 0.0);
      expect(b.moneyIn, 50.0);
      expect(b.moneyOut, 0.0);
      expect(a.count, 1);
      expect(b.count, 1);
      expect(summarizeAccountMonth('c', [tr], now).count, 0);
    });

    test('a transfer to itself is not double counted', () {
      final s = summarizeAccountMonth('a', [
        t(10, TransactionType.transfer, 'a', DateTime(2026, 11, 5), to: 'a'),
      ], now);
      expect(s.count, 1);
      expect(s.transfersIn, 0.0);
    });

    test('only the current calendar month counts (both edges, and the same month last year)', () {
      final s = summarizeAccountMonth('a', [
        t(1, TransactionType.expense, 'a', DateTime(2026, 11, 1)),
        t(2, TransactionType.expense, 'a', DateTime(2026, 11, 30, 23, 59)),
        t(4, TransactionType.expense, 'a', DateTime(2026, 10, 31, 23, 59)),
        t(8, TransactionType.expense, 'a', DateTime(2026, 12, 1)),
        t(16, TransactionType.expense, 'a', DateTime(2025, 11, 15)),
      ], now);
      expect(s.expense, 3.0);
      expect(s.count, 2);
    });

    test('sums are exact (0.1 + 0.2 style amounts)', () {
      final s = summarizeAccountMonth('a', [
        t(0.1, TransactionType.income, 'a', DateTime(2026, 11, 2)),
        t(0.2, TransactionType.income, 'a', DateTime(2026, 11, 3)),
      ], now);
      expect(s.income, 0.3);
    });

    test('no transactions', () {
      final s = summarizeAccountMonth('a', const [], now);
      expect(s.moneyIn, 0.0);
      expect(s.count, 0);
    });
  });
}
