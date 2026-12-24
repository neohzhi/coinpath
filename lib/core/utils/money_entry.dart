/// "Cash register" money entry: digits shift in from the right, so typing
/// `6` shows `0.06` and then `0` shows `0.60`. Pure Dart (no Flutter), so it is
/// unit-tested.
///
/// The UI side is `MoneyField` (core/widgets/money_field.dart); this class holds
/// the rules so every money field in the app behaves identically.
class MoneyEntry {
  MoneyEntry._();

  /// Most significant digits accepted (with 2 decimals: 9,999,999,999.99).
  static const int maxDigits = 12;

  /// Largest magnitude in minor units accepted for entry / calculator results.
  static const int maxMinor = 999999999999;

  /// 10^[decimals] (0 decimals -> 1, 2 -> 100).
  static int scale(int decimals) {
    var s = 1;
    for (var i = 0; i < decimals; i++) {
      s *= 10;
    }
    return s;
  }

  /// 0-9 for decimal digits in any common script (ASCII, Arabic-Indic, Persian,
  /// full-width), otherwise -1. Keyboards in some locales type non-ASCII digits.
  static int _digit(int c) {
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    if (c >= 0x0660 && c <= 0x0669) return c - 0x0660;
    if (c >= 0x06F0 && c <= 0x06F9) return c - 0x06F0;
    if (c >= 0xFF10 && c <= 0xFF19) return c - 0xFF10;
    return -1;
  }

  static bool _isMinus(int c) => c == 0x2D || c == 0x2212 || c == 0xFF0D;

  static String _significantDigits(String text) {
    final buf = StringBuffer();
    for (final c in text.codeUnits) {
      final d = _digit(c);
      if (d >= 0) buf.write(d);
    }
    return buf.toString().replaceFirst(RegExp(r'^0+'), '');
  }

  /// Number of significant digits in [text] (leading zeros ignored).
  static int digitCount(String text) => _significantDigits(text).length;

  static int? _digitsAsMinor(String text, {int maxLen = 18}) {
    final digits = _significantDigits(text);
    if (digits.length > maxLen) return null;
    return digits.isEmpty ? 0 : int.parse(digits);
  }

  /// Every digit in [text] as minor units, or `null` when there are more than
  /// [maxDigits] significant digits.
  static int? minorOf(String text) => _digitsAsMinor(text, maxLen: maxDigits);

  /// Odd number of minus signs = negative. Typing "-" again flips it back.
  static bool isNegative(String text) {
    var n = 0;
    for (final c in text.codeUnits) {
      if (_isMinus(c)) n++;
    }
    return n.isOdd;
  }

  /// 123456 -> "1,234.56" (decimals: 2), 1234 -> "1,234" (decimals: 0).
  static String format(
    int minor, {
    int decimals = 2,
    bool negative = false,
    bool grouping = true,
  }) {
    final s = scale(decimals);
    final whole = minor ~/ s;
    final frac = minor % s;
    var w = whole.toString();
    if (grouping) w = _group(w);
    final body = decimals == 0
        ? w
        : '$w.${frac.toString().padLeft(decimals, '0')}';
    return negative ? '-$body' : body;
  }

  static String _group(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }

  /// Turns whatever the keyboard produced into the text to show.
  ///
  /// Returns `null` when the edit must be rejected (too many digits); the caller
  /// keeps the previous text. Everything except digits and minus signs is
  /// ignored, so pasted "RM 1,234.56" cannot corrupt the field.
  ///
  /// [optional]: a zero value shows as an empty box (meaning "no value") rather
  /// than "0.00".
  static String? reformat(
    String raw, {
    int decimals = 2,
    bool allowNegative = false,
    bool optional = false,
    bool grouping = true,
  }) {
    final minor = minorOf(raw);
    if (minor == null) return null;
    final negative = allowNegative && isNegative(raw);
    if (optional && minor == 0 && !negative) return '';
    return format(
      minor,
      decimals: decimals,
      negative: negative,
      grouping: grouping,
    );
  }

  /// The amount a shown text represents (e.g. "-1,234.56" -> -1234.56), or
  /// `null` when the text is empty. Reads up to 18 digits so imported >12-digit
  /// balances are not silently zeroed out when opened for editing.
  static double? toAmount(String text, {int decimals = 2}) {
    if (text.trim().isEmpty) return null;
    final minor = _digitsAsMinor(text, maxLen: 18);
    if (minor == null || minor == 0) return 0.0; // never -0.0
    final v = minor / scale(decimals);
    return isNegative(text) ? -v : v;
  }

  /// The text for an amount, as the field would show it after typing it.
  static String textFor(
    double? amount, {
    int decimals = 2,
    bool optional = false,
    bool grouping = true,
  }) {
    if (amount == null || !amount.isFinite) {
      return optional ? '' : format(0, decimals: decimals, grouping: grouping);
    }
    final scaled = amount.abs() * scale(decimals);
    if (!scaled.isFinite) {
      return optional ? '' : format(0, decimals: decimals, grouping: grouping);
    }
    final minor = scaled.round();
    if (optional && minor == 0) return '';
    return format(
      minor,
      decimals: decimals,
      negative: amount < 0 && minor != 0,
      grouping: grouping,
    );
  }
}
