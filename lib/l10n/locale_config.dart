import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/widgets.dart'
    show BuildContext, Localizations, WidgetsBindingObserver;

import 'package:coinpath/l10n/app_localizations.dart';

/// Canonical supported locales with explicit Chinese script subtags.
const List<Locale> kSupportedLocales = <Locale>[
  Locale('en'),
  Locale('ms'),
  Locale('ta'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
];

/// Display metadata for a selectable language option (no country flags).
class LocaleOption {
  const LocaleOption({
    required this.locale,
    required this.endonym,
    required this.shortCode,
  });

  final Locale locale;
  final String endonym;
  final String shortCode;
}

/// Canonical picker options in native endonyms without country flags.
const List<LocaleOption> kLocaleOptions = <LocaleOption>[
  LocaleOption(locale: Locale('en'), endonym: 'English', shortCode: 'EN'),
  LocaleOption(locale: Locale('ms'), endonym: 'Bahasa Melayu', shortCode: 'MS'),
  LocaleOption(locale: Locale('ta'), endonym: 'தமிழ்', shortCode: 'TA'),
  LocaleOption(
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    endonym: '简体中文',
    shortCode: '简',
  ),
  LocaleOption(
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    endonym: '繁體中文',
    shortCode: '繁',
  ),
];

/// Matches a single device [Locale] to one of [kSupportedLocales], or `null`
/// if unsupported.
Locale? tryMatchSupportedLocale(Locale locale) {
  final lang = locale.languageCode.toLowerCase();
  final script = locale.scriptCode?.toLowerCase();
  final country = locale.countryCode?.toUpperCase();

  if (lang == 'zh') {
    const traditionalRegions = {'TW', 'HK', 'MO'};
    final isTraditional =
        script == 'hant' ||
        (script == null && traditionalRegions.contains(country));
    return isTraditional
        ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
        : const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  }

  for (final supported in kSupportedLocales) {
    if (supported.languageCode == lang) return supported;
  }
  return null;
}

/// Script-aware `MaterialApp.localeListResolutionCallback`.
///
/// Examples:
/// - `zh_MY`, `zh_SG`, `zh_CN`, `zh_Hans_TW` -> `zh_Hans`
/// - `zh_TW`, `zh_HK`, `zh_MO`, `zh_Hant_CN` -> `zh_Hant`
/// - `ms_SG`, `ms_MY` -> `ms`
/// - `en_MY`, `en_GB`, `en_US` -> `en`
/// - `ta_SG`, `ta_MY`, `ta_IN` -> `ta`
/// - `fr_FR`, `[]`, `null` -> `en`
Locale resolveAppLocaleList(
  List<Locale>? locales,
  Iterable<Locale> supportedLocales,
) {
  if (locales != null) {
    for (final locale in locales) {
      final matched = tryMatchSupportedLocale(locale);
      if (matched != null) return matched;
    }
  }
  return const Locale('en');
}

/// Parses persisted storage into a canonical supported [Locale], or `null`
/// (System Default) for missing, wrong-type, legacy, or corrupt values.
/// Never throws.
Locale? tryParseStoredLocale(Object? raw) {
  if (raw is! String) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final normalized = trimmed.replaceAll('_', '-').toLowerCase();
  for (final supported in kSupportedLocales) {
    if (supported.toLanguageTag().toLowerCase() == normalized) {
      return supported;
    }
  }
  if (normalized == 'zh') {
    return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  }
  if (normalized == 'zhhant') {
    return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
  }
  return null;
}

/// Context-free [AppLocalizations] lookup for background tasks, tests, and
/// fallback lookups. Never throws on regional or unsupported locales.
AppLocalizations lookupSafeAppLocalizations(Locale? locale) {
  final resolved = resolveAppLocaleList(
    locale == null ? null : <Locale>[locale],
    kSupportedLocales,
  );
  return lookupAppLocalizations(resolved);
}

/// Maps BCP-47 tags (including Chinese script subtags) to locale names that
/// `intl` 0.20.x ships date and number symbol data for.
///
/// `intl` includes `en`, `ms`, `ta`, `zh`, `zh_CN`, `zh_HK`, and `zh_TW`, but
/// not `zh_Hans` or `zh_Hant`.
String intlLocaleTag(String languageTag) {
  final normalized = languageTag.trim().replaceAll('-', '_');
  final lower = normalized.toLowerCase();
  if (lower == 'zh_hant' || lower.startsWith('zh_hant_')) return 'zh_TW';
  if (lower == 'zh_hans' || lower.startsWith('zh_hans_')) return 'zh_CN';
  return normalized;
}

/// Native endonym for a supported [Locale] (defaults to `English`).
String nativeEndonymFor(Locale locale) {
  final matched = tryMatchSupportedLocale(locale) ?? const Locale('en');
  for (final option in kLocaleOptions) {
    if (option.locale == matched) return option.endonym;
  }
  return 'English';
}

/// Name of [locale] written in the active UI language [l10n].
String localizedLanguageName(Locale locale, AppLocalizations l10n) {
  final matched = tryMatchSupportedLocale(locale) ?? const Locale('en');
  if (matched.languageCode == 'zh') {
    return matched.scriptCode == 'Hant'
        ? l10n.languageNameZhHant
        : l10n.languageNameZhHans;
  }
  return switch (matched.languageCode) {
    'ms' => l10n.languageNameMs,
    'ta' => l10n.languageNameTa,
    _ => l10n.languageNameEn,
  };
}

/// Observes live OS locale changes while the user has System Default selected.
class SystemLocaleObserver with WidgetsBindingObserver {
  SystemLocaleObserver(this._onChanged);

  final FutureOr<void> Function(List<Locale> locales) _onChanged;

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales == null || locales.isEmpty) return;
    unawaited(Future<void>.sync(() => _onChanged(locales)));
  }
}

/// Convenience accessor for [AppLocalizations] and the active [Locale].
///
/// Falls back cleanly via [lookupSafeAppLocalizations] when a widget test pumps
/// a bare `MaterialApp` without localization delegates.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupSafeAppLocalizations(Localizations.maybeLocaleOf(this));

  Locale get activeLocale =>
      Localizations.maybeLocaleOf(this) ?? const Locale('en');

  String get activeLanguageTag => activeLocale.toLanguageTag();
}
