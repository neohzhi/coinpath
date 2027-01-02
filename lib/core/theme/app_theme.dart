import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'package:coinpath/core/theme/app_colors.dart';

/// 3-step corner radius scale shared across Coinpath surfaces and controls.
class AppRadii {
  const AppRadii._();

  /// Small controls, badges, chips, tabs, menu rows, and compact icon tiles.
  static const double sm = 12;

  /// Inputs, cards, grouped ledger rows, buttons, and notices.
  static const double md = 16;

  /// Hero balance cards and modal bottom sheets.
  static const double lg = 24;

  static final BorderRadius smBorder = BorderRadius.circular(sm);
  static final BorderRadius mdBorder = BorderRadius.circular(md);
  static final BorderRadius lgBorder = BorderRadius.circular(lg);
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}

/// The only values that differ between the light and dark themes. Everything
/// else (shapes, paddings, text sizes) is shared in [AppTheme._build].
class _ThemeSpec {
  const _ThemeSpec({
    required this.brightness,
    required this.colorScheme,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.card,
    required this.menuSurface,
    required this.text,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.hairline,
    required this.buttonWeight,
    required this.indicatorAlpha,
  });

  final Brightness brightness;
  final ColorScheme colorScheme;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color card;

  /// Background of popup / dropdown menus.
  final Color menuSurface;
  final Color text;
  final Color textSecondary;

  /// Brand color for buttons, focus ring and the selected tab (teal on light, mint on dark).
  final Color accent;
  final Color onAccent;

  /// Thin outline of cards and menus.
  final Color hairline;
  final FontWeight buttonWeight;
  final int indicatorAlpha;
}

class AppTheme {
  static ThemeData lightTheme() => _build(
    _ThemeSpec(
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        surface: AppColors.lightSurface,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        onSurface: AppColors.lightText,
      ),
      background: AppColors.lightBackground,
      surface: AppColors.lightSurface,
      surfaceVariant: AppColors.lightSurfaceVariant,
      card: AppColors.lightCard,
      menuSurface: AppColors.lightCard,
      text: AppColors.lightText,
      textSecondary: AppColors.lightTextSecondary,
      accent: AppColors.primary,
      onAccent: Colors.white,
      hairline: Colors.black.withAlpha(15),
      buttonWeight: FontWeight.w600,
      indicatorAlpha: 40,
    ),
  );

  static ThemeData darkTheme() => _build(
    _ThemeSpec(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.accent,
        onPrimary: Colors.black,
        secondary: AppColors.secondary,
        surface: AppColors.darkSurface,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
        onSurface: AppColors.darkText,
      ),
      background: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      surfaceVariant: AppColors.darkSurfaceVariant,
      card: AppColors.darkCard,
      menuSurface: AppColors.darkSurfaceVariant,
      text: AppColors.darkText,
      textSecondary: AppColors.darkTextSecondary,
      accent: AppColors.accent,
      onAccent: Colors.black,
      hairline: Colors.white.withAlpha(18),
      buttonWeight: FontWeight.w700,
      indicatorAlpha: 45,
    ),
  );

  static ThemeData _build(_ThemeSpec t) {
    final isDark = t.brightness == Brightness.dark;
    final statusIcons = isDark ? Brightness.light : Brightness.dark;
    final inputBorder = OutlineInputBorder(
      borderRadius: AppRadii.mdBorder,
      borderSide: BorderSide.none,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      colorScheme: t.colorScheme,
      scaffoldBackgroundColor: t.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: statusIcons,
          statusBarBrightness: t.brightness,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: statusIcons,
          systemNavigationBarContrastEnforced: false,
        ),
        titleTextStyle: TextStyle(
          color: t.text,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: t.text),
      ),
      cardTheme: CardThemeData(
        color: t.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdBorder,
          side: BorderSide(color: t.hairline),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.mdBorder,
          borderSide: BorderSide(color: t.accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: t.textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.accent,
          foregroundColor: t.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.mdBorder),
          textStyle: TextStyle(fontWeight: t.buttonWeight, fontSize: 16),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.accent,
        foregroundColor: t.onAccent,
      ),
      snackBarTheme: _snackBarTheme(),
      popupMenuTheme: _popupMenuTheme(t.menuSurface, t.hairline),
      dropdownMenuTheme: _dropdownMenuTheme(t.menuSurface, t.hairline),
      menuButtonTheme: _menuButtonTheme(),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.surface,
        indicatorColor: t.accent.withAlpha(t.indicatorAlpha),
        labelPadding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: t.accent,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: t.textSecondary,
          );
        }),
      ),
    );
  }

  // ------------------------------------------------------- shared component themes

  /// Floating, rounded bottom notice. Icons per kind come from `showNotice`.
  static SnackBarThemeData _snackBarTheme() => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.noticeSurface,
    contentTextStyle: const TextStyle(
      color: AppColors.noticeText,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w500,
    ),
    actionTextColor: AppColors.accent,
    closeIconColor: AppColors.noticeText,
    elevation: 6,
    insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    shape: RoundedRectangleBorder(
      borderRadius: AppRadii.mdBorder,
      side: BorderSide(color: Colors.white.withAlpha(20)),
    ),
  );

  static RoundedRectangleBorder _menuShape(Color border) =>
      RoundedRectangleBorder(
        borderRadius: AppRadii.mdBorder,
        side: BorderSide(color: border),
      );

  /// Open menu of every `PopupMenuButton`.
  static PopupMenuThemeData _popupMenuTheme(Color color, Color border) =>
      PopupMenuThemeData(
        color: color,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: _menuShape(border),
      );

  /// Open menu of every `DropdownMenu` (see `AppDropdown`).
  static DropdownMenuThemeData _dropdownMenuTheme(Color color, Color border) =>
      DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(color),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(6),
          shape: WidgetStatePropertyAll(_menuShape(border)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          ),
        ),
      );

  /// Rows inside those menus: at least 48dp tall, with rounded highlights.
  static MenuButtonThemeData _menuButtonTheme() => MenuButtonThemeData(
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadii.smBorder),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
