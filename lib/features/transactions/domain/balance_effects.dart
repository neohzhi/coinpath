import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// How one transaction changes account balances, in integer minor units.
///
/// The single source of truth: the in-memory state, the in-memory repository
/// and the SQLite repository all apply exactly these deltas, so they cannot
/// disagree about what a transaction does to a balance.
///
///  * income   -> +amount on the account
///  * expense  -> -amount on the account
///  * transfer -> -amount on the source, +amount on the destination
///
/// [reverse] gives the opposite effect (used when editing/deleting).
Map<String, int> balanceDeltasMinor(
  TransactionItem tx, {
  bool reverse = false,
}) {
  final amount = Money.toMinor(tx.amount) * (reverse ? -1 : 1);
  final out = <String, int>{};
  void add(String id, int d) => out[id] = (out[id] ?? 0) + d;

  switch (tx.type) {
    case TransactionType.income:
      add(tx.accountId, amount);
    case TransactionType.expense:
      add(tx.accountId, -amount);
    case TransactionType.transfer:
      add(tx.accountId, -amount);
      if (tx.toAccountId != null) add(tx.toAccountId!, amount);
  }
  return out;
}

/// Net effect of several transactions (zero entries removed).
Map<String, int> combineDeltas(Iterable<Map<String, int>> parts) {
  final out = <String, int>{};
  for (final m in parts) {
    m.forEach((k, v) => out[k] = (out[k] ?? 0) + v);
  }
  out.removeWhere((_, v) => v == 0);
  return out;
}
