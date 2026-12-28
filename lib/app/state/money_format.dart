import 'package:intl/intl.dart';

import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// How amounts are shown: currency plus privacy mode and optional display locale.
/// Currency [code] and [symbol] are strictly independent of [locale].
class MoneyFormat {
  const MoneyFormat({
    required this.code,
    required this.symbol,
    this.hidden = false,
    this.locale,
  });

  static const mask = '••••••';
  static const _zeroDecimal = {'JPY', 'KRW', 'VND', 'IDR', 'CLP'};
  static final Map<(String, int), NumberFormat> _formatCache = {};

  final String code;
  final String symbol;

  /// Privacy mode.
  final bool hidden;

  /// Optional BCP-47 display locale tag controlling grouping/number formatting
  /// only. Never mutates [code] or [symbol].
  final String? locale;

  int get decimals => _zeroDecimal.contains(code) ? 0 : 2;

  String format(
    double amount, {
    bool hideInPrivacy = true,
    bool showSymbol = true,
  }) {
    if (hideInPrivacy && hidden) return mask;
    final body = _formatUnsignedBody(amount);
    final scaled = amount.abs() * MoneyEntry.scale(decimals);
    final isNonZero = scaled.isFinite && scaled.round() != 0;
    final sign = amount < 0 && isNonZero ? '-' : '';
    return showSymbol ? '$sign$symbol$body' : '$sign$body';
  }

  String _formatUnsignedBody(double amount) {
    final tag = locale;
    if (tag == null || !amount.isFinite || amount.abs() >= 1e15) {
      return Money.formatGrouped(amount, decimals: decimals);
    }
    try {
      final normalized = intlLocaleTag(tag);
      final verified =
          Intl.verifiedLocale(
            normalized,
            NumberFormat.localeExists,
            onFailure: (_) => 'en',
          ) ??
          'en';
      final fmt = _formatCache.putIfAbsent((verified, decimals), () {
        final nf = NumberFormat.decimalPattern(verified)
          ..minimumFractionDigits = decimals
          ..maximumFractionDigits = decimals;
        return nf;
      });
      return fmt.format(amount.abs());
    } catch (_) {
      return Money.formatGrouped(amount, decimals: decimals);
    }
  }
}
