import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// What an import would add, for the confirmation screen.
class ImportPreview {
  ImportPreview(this.transactions);

  final List<TransactionItem> transactions;

  double total(TransactionType type) => Money.round2(
    transactions
        .where((t) => t.type == type)
        .fold(0.0, (sum, t) => sum + t.amount),
  );

  DateTime get first =>
      transactions.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);

  DateTime get last =>
      transactions.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b);

  /// Header words typical of invoice, order and price lists.
  static const _foreign = {
    'invoice',
    'invoiceno',
    'invoicenumber',
    'duedate',
    'customer',
    'client',
    'quantity',
    'qty',
    'unitprice',
    'sku',
    'orderid',
  };

  /// A warning when the column names suggest this is not a list of
  /// transactions, or `null`. [headers] are normalised column names.
  static String? warningFor(List<String> headers) {
    if (headers.any(_foreign.contains)) {
      return 'This looks like an invoice or order list, not your transactions. '
          'Check the rows below before importing.';
    }
    const ledger = {
      'type',
      'account',
      'accountname',
      'category',
      'categoryname',
    };
    if (!headers.any(ledger.contains)) {
      return 'This file has no Type, Account or Category column. '
          'Check that these are your transactions.';
    }
    return null;
  }
}
