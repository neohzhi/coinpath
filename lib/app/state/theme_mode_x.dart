import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';

/// State keeps its own [AppThemeMode] (pure Dart); these convert at the UI edge.
extension AppThemeModeX on AppThemeMode {
  ThemeMode get material => switch (this) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    AppThemeMode.system => ThemeMode.system,
  };
}

extension ThemeModeX on ThemeMode {
  AppThemeMode get app => switch (this) {
    ThemeMode.light => AppThemeMode.light,
    ThemeMode.dark => AppThemeMode.dark,
    ThemeMode.system => AppThemeMode.system,
  };
}
