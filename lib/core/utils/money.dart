/// Money helpers shared by every screen and service.
///
/// Pure Dart (no Flutter imports) so it can be unit-tested directly.
class Money {
  Money._();

  /// Rounds to [decimals] decimal places (half away from zero), normalizing
  /// `-0.0` to `0.0` and guarding non-finite/overflowing inputs.
  static double roundTo(double value, int decimals) {
    if (!value.isFinite) return 0.0;
    var scale = 1;
    for (var i = 0; i < decimals; i++) {
      scale *= 10;
    }
    final scaled = value * scale;
    if (!scaled.isFinite) return 0.0;
    final r = scaled.roundToDouble() / scale;
    return r == 0 ? 0.0 : r;
  }

  /// Rounds to 2 decimals (half away from zero). Applied wherever balances are
  /// mutated so binary floating-point noise (0.1 + 0.2) never accumulates.
  static double round2(double value) => roundTo(value, 2);

  /// Integer minor units (cents). All persisted money is stored this way so SQL
  /// `SUM` / `+` are exact and there is no floating-point drift on disk.
  static int toMinor(double value) {
    final scaled = value * 100;
    if (!scaled.isFinite || scaled.abs() > 9e18) return 0;
    return scaled.round();
  }

  static double fromMinor(int minor) => minor / 100;

  /// "1,234,567.89" (or "1,234,568" with 0 decimals). Pure Dart, no `intl`, so
  /// state logic can be tested without Flutter. Sign is NOT included.
  static String formatGrouped(double value, {int decimals = 2}) {
    if (!value.isFinite) {
      return decimals > 0 ? '0.${'0' * decimals}' : '0';
    }
    final fixed = value.abs().toStringAsFixed(decimals);
    if (fixed.contains('e') || fixed.contains('E')) return fixed;
    final parts = fixed.split('.');
    final digits = parts[0];
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    if (decimals <= 0) return out.toString();
    final frac = parts.length > 1 ? parts[1] : ''.padRight(decimals, '0');
    return '$out.$frac';
  }

  // Matches a currency symbol (e.g. $, €, ¥, £, ₫) or short 1–3 letter code
  // (e.g. RM, USD, EUR, CA$, R$, Fr., zł), never prose like "Order" or "Room".
  static final _currencyAffix = RegExp(
    r'^(?:(?:\p{Sc}|[A-Za-z]{1,3}\$|[A-Za-z]{1,2}\.|\p{L}{1,3}))?$',
    unicode: true,
  );

  /// Parses user-typed money, tolerating both decimal conventions.
  ///
  /// Returns `null` for anything that is not clearly a number — callers must
  /// show a validation message instead of silently treating it as 0.
  ///
  /// Accepted: `1250.50`, `1250,50`, `1,250.50`, `1.250,50`, `1 250,50`,
  /// `$5`, `RM 12`, `-3.2`, `$-45.00`, `RM -12.50`, `45.00-`, `(45.00)`.
  ///
  /// Rule for a single separator: `.` is always a decimal point; `,` is a
  /// thousands separator only when followed by exactly three digits after
  /// 1–3 leading digits (`1,234`), otherwise it is a decimal comma (`12,5`).
  /// Normalizes non-ASCII decimal digits (Arabic-Indic, Persian, full-width,
  /// Tamil) and localized punctuation so locale-specific keyboards never corrupt
  /// amounts or throw `FormatException`.
  static String _normalizeLocalizedDigits(String input) {
    final out = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        out.writeCharCode(0x30 + (rune - 0x0660)); // Arabic-Indic
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        out.writeCharCode(0x30 + (rune - 0x06F0)); // Persian
      } else if (rune >= 0x0BE6 && rune <= 0x0BEF) {
        out.writeCharCode(0x30 + (rune - 0x0BE6)); // Tamil
      } else if (rune >= 0xFF10 && rune <= 0xFF19) {
        out.writeCharCode(0x30 + (rune - 0xFF10)); // Full-width
      } else if (rune == 0x2212 || rune == 0xFF0D) {
        out.write('-');
      } else if (rune == 0xFF0E || rune == 0x066B) {
        out.write('.');
      } else if (rune == 0xFF0C || rune == 0x066C) {
        out.write(',');
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  static double? parse(String? input) {
    if (input == null) return null;
    var s = _normalizeLocalizedDigits(input.trim());
    if (s.isEmpty) return null;

    var parenNeg = false;
    if (s.startsWith('(') && s.endsWith(')')) {
      parenNeg = true;
      s = s.substring(1, s.length - 1);
    }
    s = s.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '');
    if (s.isEmpty) return null;

    var negative = parenNeg;
    var sawSign = parenNeg;

    if (!sawSign && (s.startsWith('-') || s.startsWith('+'))) {
      negative = s.startsWith('-');
      sawSign = true;
      s = s.substring(1);
    } else if (!sawSign && s.endsWith('-')) {
      negative = true;
      sawSign = true;
      s = s.substring(0, s.length - 1);
    }

    // Separate optional currency prefix/suffix around the numeric core,
    // allowing a single infix sign after a currency prefix (e.g. "RM-12.50").
    final match = RegExp(r'^([^\d.,\-+]*)([\-+])?([\d.,]+)([^\d.,\-+]*)$')
        .firstMatch(s);
    if (match == null) return null;

    final prefix = match.group(1)!;
    final infixSign = match.group(2);
    final digits = match.group(3)!;
    final suffix = match.group(4)!;

    if (infixSign != null) {
      if (sawSign) return null; // reject "--5", "(-45.00)", "+RM-5"
      negative = infixSign == '-';
    }
    if (!_currencyAffix.hasMatch(prefix) || !_currencyAffix.hasMatch(suffix)) {
      return null;
    }

    final value = parseUnsigned(digits);
    if (value == null) return null;
    if (value == 0) return 0.0; // never -0.0
    return negative ? -value : value;
  }

  /// Parses a bare numeric token (digits with optional `.`/`,`), no sign or
  /// symbols. Used by the calculator and by [parse].
  static double? parseUnsigned(String token) {
    final canonical = _canonical(_normalizeLocalizedDigits(token));
    if (canonical == null) return null;
    final v = double.tryParse(canonical);
    if (v == null || !v.isFinite) return null;
    return v;
  }

  static String? _canonical(String s) {
    if (s.isEmpty ||
        !RegExp(r'^[\d.,]+$').hasMatch(s) ||
        !RegExp(r'\d').hasMatch(s)) {
      return null;
    }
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
    final standard = RegExp('^\\d{1,3}(${RegExp.escape(sep)}\\d{3})+\$')
        .hasMatch(s);
    if (standard) return true;
    // Accept Indian/Tamil grouping (e.g. "1,23,456" or "12,34,567") for commas.
    if (sep == ',') {
      return RegExp(r'^\d{1,2}(,\d{2})*,\d{3}$').hasMatch(s);
    }
    return false;
  }

  /// Splits [total] into [parts] shares that add up to exactly [total] at
  /// [decimals] precision. Leftover minor units go to the first shares
  /// (100 / 3 -> 33.34, 33.33, 33.33 at 2 decimals; 34, 33, 33 at 0 decimals).
  static List<double> splitEvenly(double total, int parts, {int decimals = 2}) {
    if (parts <= 0 || !total.isFinite) return const [];
    var scale = 1;
    for (var i = 0; i < decimals; i++) {
      scale *= 10;
    }
    final scaled = total.abs() * scale;
    if (!scaled.isFinite || scaled > 9e18) return const [];
    final units = scaled.round();
    final base = units ~/ parts;
    final remainder = units - base * parts;
    final sign = total < 0 ? -1 : 1;
    return List<double>.generate(parts, (i) {
      final v = sign * (base + (i < remainder ? 1 : 0)) / scale;
      return v == 0 ? 0.0 : v;
    });
  }
}
