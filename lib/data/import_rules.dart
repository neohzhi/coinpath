/// What any imported file must satisfy, shared by CSV import and backup restore.
///
/// The limits are far above anything typed by hand: they exist to stop values
/// that break screens or totals, not to police real data.
class ImportRules {
  ImportRules._();

  static const int minYear = 1900;
  static const int maxYear = 2100;

  /// Longest title, name, tag, person or place in a CSV file.
  static const int maxLabelLength = 500;

  /// Longest text of any kind (notes; every string in a backup).
  static const int maxTextLength = 10000;
  static const int maxTags = 50;

  static final _iso = RegExp(
    r'^(\d{4})-?(\d\d)-?(\d\d)(?:[ T](\d\d)(?::?(\d\d)(?::?(\d\d))?)?.*)?$',
  );

  /// An ISO date that really exists and is in range, or null. Unlike
  /// [DateTime.tryParse], `2026-13-45` is not rolled over into 2027.
  static DateTime? parseIsoDate(String text) {
    final m = _iso.firstMatch(text);
    final parsed = DateTime.tryParse(text);
    if (m == null || parsed == null) return null;
    final year = int.parse(m[1]!);
    final month = int.parse(m[2]!);
    final day = int.parse(m[3]!);
    final real = DateTime.utc(year, month, day);
    if (real.month != month || real.day != day) return null;
    if (int.parse(m[4] ?? '0') > 23 ||
        int.parse(m[5] ?? '0') > 59 ||
        int.parse(m[6] ?? '0') > 59) {
      return null;
    }
    if (year < minYear || year > maxYear) return null;
    return parsed.isUtc ? parsed.toLocal() : parsed;
  }
}
