import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/utils/money_entry.dart';

/// How amounts are shown: currency plus privacy mode. The app and the
/// home-screen widgets both format through this, so they cannot disagree.
class MoneyFormat {
  const MoneyFormat({
    required this.code,
    required this.symbol,
    this.hidden = false,
  });

  static const mask = '••••••';
  static const _zeroDecimal = {'JPY', 'KRW', 'VND', 'IDR', 'CLP'};

  final String code;
  final String symbol;

  /// Privacy mode.
  final bool hidden;

  int get decimals => _zeroDecimal.contains(code) ? 0 : 2;

  String format(
    double amount, {
    bool hideInPrivacy = true,
    bool showSymbol = true,
  }) {
    if (hideInPrivacy && hidden) return mask;
    final body = Money.formatGrouped(amount, decimals: decimals);
    final scaled = amount.abs() * MoneyEntry.scale(decimals);
    final isNonZero = scaled.isFinite && scaled.round() != 0;
    final sign = amount < 0 && isNonZero ? '-' : '';
    return showSymbol ? '$sign$symbol$body' : '$sign$body';
  }
}
