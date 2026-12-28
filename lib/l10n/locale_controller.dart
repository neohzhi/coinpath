import 'dart:developer' as developer;
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Immutable display-locale state, completely decoupled from currency state.
class LocaleState {
  const LocaleState({
    required this.overrideLocale,
    required this.systemLocales,
  });

  /// User-selected override, or `null` when following the device language.
  final Locale? overrideLocale;

  /// Latest device locale preference list reported by the OS.
  final List<Locale> systemLocales;

  bool get isSystemDefault => overrideLocale == null;

  Locale get systemResolvedLocale =>
      resolveAppLocaleList(systemLocales, kSupportedLocales);

  Locale get resolvedLocale => overrideLocale ?? systemResolvedLocale;

  LocaleState copyWith({
    Locale? overrideLocale,
    bool clearOverride = false,
    List<Locale>? systemLocales,
  }) {
    return LocaleState(
      overrideLocale: clearOverride
          ? null
          : (overrideLocale ?? this.overrideLocale),
      systemLocales: systemLocales ?? this.systemLocales,
    );
  }
}

/// Preloaded locale override before `runApp()` for zero-flicker cold boot.
final initialLocaleOverrideProvider = Provider<Locale?>((ref) => null);

/// Initial OS locale list (overridable in tests).
final initialSystemLocalesProvider = Provider<List<Locale>>(
  (ref) => PlatformDispatcher.instance.locales,
);

/// Controls display language independently from ledger data and currency.
final localeControllerProvider =
    NotifierProvider<LocaleController, LocaleState>(LocaleController.new);

/// Nullable override passed directly to `MaterialApp.locale`.
final localeOverrideProvider = Provider<Locale?>(
  (ref) => ref.watch(localeControllerProvider.select((s) => s.overrideLocale)),
);

/// Always-resolved supported [Locale] used for date/number formatting.
final resolvedLocaleProvider = Provider<Locale>(
  (ref) => ref.watch(localeControllerProvider.select((s) => s.resolvedLocale)),
);

class LocaleController extends Notifier<LocaleState> {
  @override
  LocaleState build() => LocaleState(
    overrideLocale: ref.read(initialLocaleOverrideProvider),
    systemLocales: List.unmodifiable(ref.read(initialSystemLocalesProvider)),
  );

  /// Loads and validates the stored locale override before `runApp()`.
  /// Corrupt or unreadable storage silently falls back to `null` (System Default).
  static Future<Locale?> loadStoredOverride(LedgerRepository repo) async {
    try {
      final raw = await repo.getSetting(SettingKeys.locale);
      return tryParseStoredLocale(raw);
    } catch (e) {
      developer.log(
        'Coinpath: failed to load saved locale, using System Default: $e',
        name: 'coinpath',
      );
      return null;
    }
  }

  /// Parses an arbitrary persisted [raw] value and resolves it against
  /// [systemLocales], never throwing on wrong-type or corrupt values.
  static ({Locale? overrideLocale, Locale resolvedLocale}) parseAndResolve(
    Object? raw,
    List<Locale> systemLocales,
  ) {
    final overrideLocale = tryParseStoredLocale(raw);
    final resolvedLocale =
        overrideLocale ??
        resolveAppLocaleList(systemLocales, kSupportedLocales);
    return (overrideLocale: overrideLocale, resolvedLocale: resolvedLocale);
  }

  /// Sets an explicit language override, or `null` for System Default.
  /// Updates immediately without restart and never touches currency settings.
  Future<void> setLocale(Locale? locale) async {
    final canonical = locale == null ? null : tryMatchSupportedLocale(locale);
    state = state.copyWith(
      overrideLocale: canonical,
      clearOverride: canonical == null,
    );
    try {
      await ref
          .read(ledgerRepositoryProvider)
          .setSetting(SettingKeys.locale, canonical?.toLanguageTag() ?? '');
    } catch (e) {
      developer.log('Coinpath: failed to save locale: $e', name: 'coinpath');
    }
  }

  /// Applies a raw persisted value directly (for corrupt-pref recovery).
  void loadFromRaw(Object? raw, {List<Locale>? systemLocales}) {
    final canonical = tryParseStoredLocale(raw);
    state = LocaleState(
      overrideLocale: canonical,
      systemLocales: List.unmodifiable(systemLocales ?? state.systemLocales),
    );
  }

  /// Updates tracked OS locales (rebuilds UI automatically when System Default
  /// is active; leaves explicit user overrides untouched).
  void onSystemLocalesChanged(List<Locale> locales) {
    state = state.copyWith(systemLocales: List.unmodifiable(locales));
  }
}
