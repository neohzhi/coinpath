import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// What happened in one account during one calendar month.
///
/// The Total card excludes transfers (they net to zero across accounts), but for
/// a single account a transfer IS money moving in or out, so [moneyIn] and
/// [moneyOut] include them.
class AccountMonthSummary {
  const AccountMonthSummary({
    this.income = 0,
    this.expense = 0,
    this.transfersIn = 0,
    this.transfersOut = 0,
    this.count = 0,
  });

  final double income;
  final double expense;
  final double transfersIn;
  final double transfersOut;

  /// Number of transactions touching the account this month.
  final int count;

  double get moneyIn => Money.round2(income + transfersIn);
  double get moneyOut => Money.round2(expense + transfersOut);
  double get net => Money.round2(moneyIn - moneyOut);
}

/// Summarises [accountId] for the calendar month containing [now].
AccountMonthSummary summarizeAccountMonth(
  String accountId,
  Iterable<TransactionItem> transactions,
  DateTime now,
) {
  var income = 0,
      expense = 0,
      tIn = 0,
      tOut = 0,
      count = 0; // in cents: exact sums
  for (final t in transactions) {
    if (t.date.year != now.year || t.date.month != now.month) continue;
    final cents = Money.toMinor(t.amount);
    switch (t.type) {
      case TransactionType.income:
        if (t.accountId == accountId) {
          income += cents;
          count++;
        }
      case TransactionType.expense:
        if (t.accountId == accountId) {
          expense += cents;
          count++;
        }
      case TransactionType.transfer:
        if (t.accountId == accountId) {
          tOut += cents;
          count++;
        }
        if (t.toAccountId == accountId && t.toAccountId != t.accountId) {
          tIn += cents;
          count++;
        }
    }
  }
  return AccountMonthSummary(
    income: Money.fromMinor(income),
    expense: Money.fromMinor(expense),
    transfersIn: Money.fromMinor(tIn),
    transfersOut: Money.fromMinor(tOut),
    count: count,
  );
}
