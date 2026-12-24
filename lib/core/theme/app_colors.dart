import 'package:material_ui/material_ui.dart';

class AppColors {
  /// Hairline border colour shared by [AppCard] and other card-like surfaces.
  static Color cardBorder(bool isDark) =>
      isDark ? Colors.white.withAlpha(20) : Colors.black.withAlpha(15);

  // Brand Emerald & Mint Palette
  static const Color primary = Color(
    0xFF00796B,
  ); // Teal 700 (white text on it: 5.3:1)
  static const Color primaryDark = Color(0xFF004D40);
  static const Color secondary = Color(0xFF26A69A);
  static const Color accent = Color(0xFF00BFA5);

  // Financial Semantics
  static const Color income = Color(0xFF2E7D32); // Deep Green
  static const Color expense = Color(0xFFC62828); // Vibrant Red
  static const Color transfer = Color(0xFF1565C0); // Deep Blue
  static const Color warning = Color(0xFF9A5B00); // Dark amber, 5.4:1 on white

  // Dark-theme variants of the financial semantics. The light-theme values above
  // are only 2.8-3.6:1 on dark surfaces; these are 6.7:1 or better.
  static const Color incomeDark = Color(0xFF81C784);
  static const Color expenseDark = Color(0xFFEF9A9A);
  static const Color transferDark = Color(0xFF90CAF9);
  static const Color warningDark = Color(0xFFFFB74D);

  static Color incomeFor(bool dark) => dark ? incomeDark : income;
  static Color expenseFor(bool dark) => dark ? expenseDark : expense;
  static Color transferFor(bool dark) => dark ? transferDark : transfer;
  static Color warningFor(bool dark) => dark ? warningDark : warning;

  /// Bottom notices (snackbars) use one raised charcoal surface in both themes, so
  /// text and accents keep their contrast. Accents are the dark-theme variants above.
  static const Color noticeSurface = Color(0xFF272D38);
  static const Color noticeText = Color(0xFFF5F7FA);

  /// Black or white, whichever is more readable on [background]. Used for text
  /// and icons drawn on user-chosen category/account colors (white text on the
  /// yellow/lime/orange palette entries is only 1.4-2.5:1).
  static Color onColor(Color background) =>
      background.computeLuminance() > 0.179 ? Colors.black : Colors.white;

  // Dark Theme Neutral Shades
  static const Color darkBackground = Color(0xFF121417);
  static const Color darkSurface = Color(0xFF1A1D24);
  static const Color darkSurfaceVariant = Color(0xFF242831);
  static const Color darkCard = Color(0xFF1E222B);
  static const Color darkText = Color(0xFFECEFF1);
  static const Color darkTextSecondary = Color(0xFF90A4AE);

  // Light Theme Neutral Shades
  static const Color lightBackground = Color(0xFFF7F9FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0F4F8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1A202C);
  static const Color lightTextSecondary = Color(
    0xFF556274,
  ); // 5.6:1 on the input fill

  // Category & Account Color Palette
  static const List<Color> categoryPalette = [
    Color(0xFFE53935), // Red
    Color(0xFFD81B60), // Pink
    Color(0xFF8E24AA), // Purple
    Color(0xFF5E35B1), // Deep Purple
    Color(0xFF3949AB), // Indigo
    Color(0xFF1E88E5), // Blue
    Color(0xFF039BE5), // Light Blue
    Color(0xFF00ACC1), // Cyan
    Color(0xFF00897B), // Teal
    Color(0xFF43A047), // Green
    Color(0xFF7CB342), // Light Green
    Color(0xFFC0CA33), // Lime
    Color(0xFFFDD835), // Yellow
    Color(0xFFFFB300), // Amber
    Color(0xFFFB8C00), // Orange
    Color(0xFFF4511E), // Deep Orange
    Color(0xFF6D4C41), // Brown
    Color(0xFF546E7A), // Blue Grey
  ];
}

/// Theme-aware semantic colors: `context.incomeColor` etc.
extension AppSemanticColors on BuildContext {
  bool get _isDarkTheme => Theme.of(this).brightness == Brightness.dark;
  Color get incomeColor => AppColors.incomeFor(_isDarkTheme);
  Color get expenseColor => AppColors.expenseFor(_isDarkTheme);
  Color get transferColor => AppColors.transferFor(_isDarkTheme);
  Color get warningColor => AppColors.warningFor(_isDarkTheme);
}
