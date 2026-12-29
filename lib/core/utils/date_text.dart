import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;
import 'package:intl/intl.dart';

import 'package:coinpath/l10n/locale_config.dart';

/// Dates and times formatted with an explicit locale tag (or the device locale
/// when omitted) and the phone's 12/24-hour clock setting for times.
///
/// Locale data for every language must be loaded once at start-up with
/// `initializeDateFormatting()` (see `main()`). Without it, or for a language
/// Intl has no data for, formats fall back to US English instead of throwing.
class DateText {
  DateText._();

  static final Map<String, String> _localeCache = {};
  static final Map<(String, String), DateFormat> _formatCache = {};

  static DateFormat _format(String skeleton, String? locale) {
    final name = locale == null ? deviceLocale() : resolveLocale(locale);
    return _formatCache.putIfAbsent((name, skeleton), () {
      switch (skeleton) {
        case 'yMMMd':
          return DateFormat.yMMMd(name);
        case 'yMMMMd':
          return DateFormat.yMMMMd(name);
        case 'yMMMM':
          return DateFormat.yMMMM(name);
        case 'MMMd':
          return DateFormat.MMMd(name);
        case 'MMM':
          return DateFormat.MMM(name);
        case 'MMMM':
          return DateFormat.MMMM(name);
        case 'Hm':
          return DateFormat.Hm(name);
        default:
          return DateFormat.jm(name);
      }
    });
  }

  /// An Intl locale name with date data for the phone's current language, or
  /// `en_US` when there is none.
  static String deviceLocale() =>
      resolveLocale(PlatformDispatcher.instance.locale.toString());

  /// Maps a platform or BCP-47 locale such as `ms-MY`, `zh-Hans`, or
  /// `zh_Hant_TW` to the closest locale Intl has date data for, or `en_US`.
  static String resolveLocale(String platformLocale) {
    final normalized = intlLocaleTag(platformLocale);
    final cached = _localeCache[normalized];
    if (cached != null) return cached;
    try {
      if (DateFormat.localeExists(normalized)) {
        _localeCache[normalized] = normalized;
        return normalized;
      }
      final resolved =
          Intl.verifiedLocale(
            normalized,
            DateFormat.localeExists,
            onFailure: (_) => 'en_US',
          ) ??
          'en_US';
      // Only cache fallbacks once date formatting data is actually initialized.
      if (DateFormat.localeExists(resolved)) {
        _localeCache[normalized] = resolved;
      }
      return resolved;
    } catch (_) {
      return 'en_US';
    }
  }

  /// "Nov 2, 2026"
  static String date(DateTime value, {String? locale}) =>
      _format('yMMMd', locale).format(value);

  /// "November 2, 2026"
  static String longDate(DateTime value, {String? locale}) =>
      _format('yMMMMd', locale).format(value);

  /// "November 2026"
  static String yearMonth(DateTime value, {String? locale}) =>
      _format('yMMMM', locale).format(value);

  /// "Nov 2": a date without its year, for lists where the year is obvious.
  static String shortDate(DateTime value, {String? locale}) =>
      _format('MMMd', locale).format(value);

  /// "Nov"
  static String monthShort(DateTime value, {String? locale}) =>
      _format('MMM', locale).format(value);

  /// "November"
  static String monthLong(DateTime value, {String? locale}) =>
      _format('MMMM', locale).format(value);

  /// A time of day: "14:05" with a 24-hour clock, otherwise in the language's
  /// usual 12-hour form ("2:05 PM").
  static String timeOf(
    DateTime value, {
    required bool use24Hour,
    String? locale,
  }) => _format(use24Hour ? 'Hm' : 'jm', locale).format(value);

  /// [timeOf] using the phone's 24-hour setting, the one the system time picker
  /// follows.
  static String time(BuildContext context, DateTime value, {String? locale}) =>
      timeOf(
        value,
        use24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
        locale: locale,
      );
}
