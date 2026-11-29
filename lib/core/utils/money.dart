/// Money helpers shared by every screen and service.
///
/// Pure Dart (no Flutter imports) so it can be unit-tested directly.
class Money {
  Money._();

  /// Rounds to 2 decimals (half away from zero). Applied wherever balances are
  /// mutated so binary floating-point noise (0.1 + 0.2) never accumulates.
  static double round2(double value) {
    if (value.isNaN || value.isInfinite) return 0.0;
    return (value * 100).roundToDouble() / 100;
  }

  /// Integer minor units (cents). All persisted money is stored this way so SQL
  /// `SUM` / `+` are exact and there is no floating-point drift on disk.
  static int toMinor(double value) =>
      value.isFinite ? (value * 100).round() : 0;

  static double fromMinor(int minor) => minor / 100;

  /// "1,234,567.89" (or "1,234,568" with 0 decimals). Pure Dart, no `intl`, so
  /// state logic can be tested without Flutter. Sign is NOT included.
  static String formatGrouped(double value, {int decimals = 2}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final digits = parts[0];
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return decimals > 0 ? '$out.${parts[1]}' : out.toString();
  }

  /// Parses user-typed money, tolerating both decimal conventions.
  ///
  /// Returns `null` for anything that is not clearly a number — callers must
  /// show a validation message instead of silently treating it as 0.
  ///
  /// Accepted: `1250.50`, `1250,50`, `1,250.50`, `1.250,50`, `1 250,50`,
  /// `$5`, `RM 12`, `-3.2`, `(45.00)` (accounting negative).
  ///
  /// Rule for a single separator: `.` is always a decimal point; `,` is a
  /// thousands separator only when followed by exactly three digits after
  /// 1–3 leading digits (`1,234`), otherwise it is a decimal comma (`12,5`).
  static double? parse(String? input) {
    if (input == null) return null;
    var s = input.trim().replaceAll('\u2212', '-');
    if (s.isEmpty) return null;

    var negative = false;
    if (s.startsWith('(') && s.endsWith(')')) {
      negative = true;
      s = s.substring(1, s.length - 1);
    }
    s = s.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '');
    if (s.startsWith('-')) {
      negative = !negative;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }

    // Allow a currency symbol / code before or after the digits, nothing else.
    final match = RegExp(r'^[^\d.,\-+]*([\d.,]+)[^\d.,\-+]*$').firstMatch(s);
    if (match == null) return null;
    final value = parseUnsigned(match.group(1)!);
    if (value == null) return null;
    return negative ? -value : value;
  }

  /// Parses a bare numeric token (digits with optional `.`/`,`), no sign or
  /// symbols. Used by the calculator and by [parse].
  static double? parseUnsigned(String token) {
    final canonical = _canonical(token);
    if (canonical == null) return null;
    final v = double.tryParse(canonical);
    if (v == null || !v.isFinite) return null;
    return v;
  }

  static String? _canonical(String s) {
    if (s.isEmpty || !RegExp(r'^[\d.,]+$').hasMatch(s)) return null;
    final dots = '.'.allMatches(s).length;
    final commas = ','.allMatches(s).length;
    if (dots == 0 && commas == 0) return s;

    String intPart;
    String frac = '';

    if (dots > 0 && commas > 0) {
      // Whichever separator comes last is the decimal mark, and it must
      // appear exactly once; the other one is thousands grouping.
      final decimalIsDot = s.lastIndexOf('.') > s.lastIndexOf(',');
      final dec = decimalIsDot ? '.' : ',';
      final grp = decimalIsDot ? ',' : '.';
      if (dec.allMatches(s).length != 1) return null;
      final idx = s.lastIndexOf(dec);
      intPart = s.substring(0, idx);
      frac = s.substring(idx + 1);
      if (!_isGrouped(intPart, grp)) return null;
      intPart = intPart.replaceAll(grp, '');
    } else {
      final sep = dots > 0 ? '.' : ',';
      final count = dots + commas;
      if (count > 1) {
        if (!_isGrouped(s, sep)) return null;
        return s.replaceAll(sep, '');
      }
      final idx = s.indexOf(sep);
      intPart = s.substring(0, idx);
      frac = s.substring(idx + 1);
      if (sep == ',' &&
          frac.length == 3 &&
          intPart.isNotEmpty &&
          intPart.length <= 3 &&
          intPart != '0') {
        return '$intPart$frac'; // "1,234" -> 1234
      }
    }
    if (intPart.isEmpty) intPart = '0';
    return frac.isEmpty ? intPart : '$intPart.$frac';
  }

  static bool _isGrouped(String s, String sep) {
    return RegExp('^\\d{1,3}(${RegExp.escape(sep)}\\d{3})+\$').hasMatch(s);
  }

  /// Splits [total] into [parts] shares that add up to exactly [total].
  /// Leftover cents go to the first shares (100 / 3 -> 33.34, 33.33, 33.33).
  static List<double> splitEvenly(double total, int parts) {
    if (parts <= 0) return const [];
    final cents = (total.abs() * 100).round();
    final base = cents ~/ parts;
    final remainder = cents - base * parts;
    final sign = total < 0 ? -1 : 1;
    return List<double>.generate(
      parts,
      (i) => sign * (base + (i < remainder ? 1 : 0)) / 100,
    );
  }
}
