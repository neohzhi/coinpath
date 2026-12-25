import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// A payment read from a notification, waiting for the user to review it.
class CapturedExpense {
  const CapturedExpense({
    required this.id,
    this.appId = '',
    required this.app,
    required this.amount,
    required this.currency,
    required this.time,
    this.merchant,
    this.needsAppApproval = false,
  });

  final String id;
  final String appId;
  final String app;
  final double amount;

  /// ISO code, or `$` when the notification did not say which dollar.
  final String currency;
  final DateTime time;
  final String? merchant;

  /// True for the first payment detected from a newly discovered app, before
  /// the user has chosen to allow or ignore that app.
  final bool needsAppApproval;

  String get title => merchant ?? app;

  factory CapturedExpense.fromMap(Map<Object?, Object?> map) => CapturedExpense(
    id: map['id']! as String,
    appId: (map['appId'] as String?) ?? '',
    app: map['app']! as String,
    amount: (map['amountMinor']! as int) / 100,
    currency: map['currency']! as String,
    time: DateTime.fromMillisecondsSinceEpoch(map['time']! as int),
    merchant: map['merchant'] as String?,
    needsAppApproval: map['needsAppApproval'] == true,
  );

  /// Whether the amount can be used as is in a ledger kept in [code].
  bool matchesCurrency(String code) =>
      currency == code ||
      (currency == r'$' && const {'USD', 'SGD', 'AUD', 'CAD'}.contains(code));

  /// A same-day expense of the same amount: possibly typed in already, or
  /// announced by both the bank and the wallet.
  bool looksRecorded(Iterable<TransactionItem> transactions) =>
      transactions.any(
        (t) =>
            t.type == TransactionType.expense &&
            (t.amount - amount).abs() < 0.005 &&
            t.date.year == time.year &&
            t.date.month == time.month &&
            t.date.day == time.day,
      );
}

/// An app that has posted payment notifications; captured only when [allowed].
class CaptureApp {
  const CaptureApp({
    required this.id,
    required this.name,
    required this.allowed,
  });

  final String id;
  final String name;
  final bool allowed;

  factory CaptureApp.fromMap(Map<Object?, Object?> map) => CaptureApp(
    id: map['id']! as String,
    name: map['name']! as String,
    allowed: map['allowed']! as bool,
  );
}
