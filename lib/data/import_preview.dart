import 'dart:ui' show Locale;

import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
  static String? warningFor(List<String> headers, {AppLocalizations? l10n}) {
    final loc = l10n ?? lookupSafeAppLocalizations(const Locale('en'));
    if (headers.any(_foreign.contains)) {
      return loc.csvWarnInvoiceList;
    }
    const ledger = {
      'type',
      'account',
      'accountname',
      'category',
      'categoryname',
    };
    if (!headers.any(ledger.contains)) {
      return loc.csvWarnMissingColumns;
    }
    return null;
  }
}
