// WCAG 2.1 contrast checks for the design tokens. Run with: flutter test
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/theme/app_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void expectAA(String what, Color fg, Color bg, {double min = 4.5}) {
  final c = contrast(fg, bg);
  expect(
    c >= min,
    isTrue,
    reason: '$what is ${c.toStringAsFixed(2)}:1, needs $min:1',
  );
}

void main() {
  final lightSurfaces = {
    'background': AppColors.lightBackground,
    'surface': AppColors.lightSurface,
    'surface variant': AppColors.lightSurfaceVariant,
  };
  final darkSurfaces = {
    'background': AppColors.darkBackground,
    'surface': AppColors.darkSurface,
    'surface variant': AppColors.darkSurfaceVariant,
    'card': AppColors.darkCard,
  };

  group('light theme (text needs 4.5:1)', () {
    lightSurfaces.forEach((name, bg) {
      test('body and secondary text on $name', () {
        expectAA('lightText on $name', AppColors.lightText, bg);
        expectAA(
          'lightTextSecondary on $name',
          AppColors.lightTextSecondary,
          bg,
        );
      });
      test('income / expense / transfer / warning text on $name', () {
        expectAA('income', AppColors.income, bg);
        expectAA('expense', AppColors.expense, bg);
        expectAA('transfer', AppColors.transfer, bg);
        expectAA('warning', AppColors.warning, bg);
        expectAA('primary', AppColors.primary, bg);
      });
    });
    test(
      'white text on the primary button',
      () => expectAA('white on primary', Colors.white, AppColors.primary),
    );
  });

  group('dark theme (the old values were only 2.8-3.6:1)', () {
    darkSurfaces.forEach((name, bg) {
      test('body and secondary text on $name', () {
        expectAA('darkText on $name', AppColors.darkText, bg);
        expectAA('darkTextSecondary on $name', AppColors.darkTextSecondary, bg);
      });
      test('income / expense / transfer / warning text on $name', () {
        expectAA('incomeDark', AppColors.incomeDark, bg);
        expectAA('expenseDark', AppColors.expenseDark, bg);
        expectAA('transferDark', AppColors.transferDark, bg);
        expectAA('warningDark', AppColors.warningDark, bg);
        expectAA('accent', AppColors.accent, bg);
      });
    });
  });

  group('colors chosen by the user', () {
    test('onColor() is readable on every category/account palette color', () {
      for (final c in AppColors.categoryPalette) {
        expectAA(
          'onColor on #${c.toARGB32().toRadixString(16)}',
          AppColors.onColor(c),
          c,
        );
      }
      for (final c in [
        AppColors.transfer,
        AppColors.transferDark,
        AppColors.primary,
        AppColors.expense,
        AppColors.expenseDark,
      ]) {
        expectAA(
          'onColor on #${c.toARGB32().toRadixString(16)}',
          AppColors.onColor(c),
          c,
        );
      }
    });

    test('iconOnTint() meets >= 3.0:1 UI contrast on badges, chips, dropdowns, and account cards', () {
      const seedColors = [
        Color(0xFF2E7D32),
        Color(0xFF3949AB),
        Color(0xFF546E7A),
        Color(0xFF00ACC1),
        Color(0xFF039BE5),
      ];
      final colors = [
        ...AppColors.categoryPalette,
        ...seedColors,
        AppColors.transfer,
        AppColors.transferDark,
      ];
      for (final isDark in [false, true]) {
        final card = isDark ? AppColors.darkCard : AppColors.lightCard;
        final variant = isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.lightSurfaceVariant;
        for (final c in colors) {
          final hex = c.toARGB32().toRadixString(16);
          final badgeBg = Color.alphaBlend(c.withAlpha(35), card);
          expectAA(
            'iconOnTint(${isDark ? 'dark' : 'light'} badge) on #$hex',
            AppColors.iconOnTint(c, isDark: isDark),
            badgeBg,
            min: 3.0,
          );
          expectAA(
            'iconOnTint(${isDark ? 'dark' : 'light'} dropdown/chip) on #$hex',
            AppColors.iconOnTint(
              c,
              isDark: isDark,
              tintAlpha: 0,
              surface: variant,
            ),
            variant,
            min: 3.0,
          );
          final cardTop = Color.alphaBlend(c.withAlpha(isDark ? 70 : 42), card);
          final cardBadgeBg = Color.alphaBlend(c.withAlpha(35), cardTop);
          expectAA(
            'iconOnTint(${isDark ? 'dark' : 'light'} account card) on #$hex',
            AppColors.iconOnTint(c, isDark: isDark, surface: cardTop),
            cardBadgeBg,
            min: 3.0,
          );
        }
      }
    });

    test('iconOnTint() handles transparent, pure black/white, mid-gray surfaces, and clamped alpha', () {
      expect(
        AppColors.iconOnTint(Colors.transparent, isDark: false),
        AppColors.lightText,
      );
      expect(
        AppColors.iconOnTint(Colors.transparent, isDark: true),
        AppColors.darkText,
      );
      const midGray = Color(0xFF777777);
      for (final c in [Colors.black, Colors.white, const Color(0xFF888888)]) {
        for (final alpha in [-10, 0, 35, 500]) {
          final clamped = alpha.clamp(0, 255);
          final bg = clamped == 0
              ? midGray
              : Color.alphaBlend(c.withAlpha(clamped), midGray);
          expectAA(
            'edge iconOnTint on midGray alpha=$alpha',
            AppColors.iconOnTint(
              c,
              isDark: false,
              tintAlpha: alpha,
              surface: midGray,
            ),
            bg,
            min: 3.0,
          );
        }
      }
    });

    test(
      'textOnSurface() meets >= 4.5:1 AA text contrast on light and dark cards',
      () {
        const seedColors = [
          Color(0xFF2E7D32),
          Color(0xFF3949AB),
          Color(0xFF546E7A),
          Color(0xFF00ACC1),
          Color(0xFF039BE5),
          Color(0xFFD81B60),
        ];
        final colors = [
          ...AppColors.categoryPalette,
          ...seedColors,
          AppColors.transfer,
          AppColors.transferDark,
        ];
        for (final isDark in [false, true]) {
          final card = isDark ? AppColors.darkCard : AppColors.lightCard;
          for (final c in colors) {
            final hex = c.toARGB32().toRadixString(16);
            expectAA(
              'textOnSurface(${isDark ? 'dark' : 'light'}) on #$hex',
              AppColors.textOnSurface(c, isDark: isDark),
              card,
              min: 4.5,
            );
          }
        }
      },
    );

    test('Net Worth strip icon meets AA contrast in light mode', () {
      final iconBg = Color.alphaBlend(
        AppColors.primary.withAlpha(22),
        Colors.white,
      );
      expectAA(
        'primary icon on light tinted net worth circle',
        AppColors.primary,
        iconBg,
      );
    });
  });

  group('theme-aware helpers', () {
    test('incomeFor / expenseFor / transferFor / warningFor pick light and dark variants', () {
      expect(AppColors.incomeFor(true), AppColors.incomeDark);
      expect(AppColors.incomeFor(false), AppColors.income);
      expect(AppColors.expenseFor(true), AppColors.expenseDark);
      expect(AppColors.expenseFor(false), AppColors.expense);
      expect(AppColors.transferFor(true), AppColors.transferDark);
      expect(AppColors.transferFor(false), AppColors.transfer);
      expect(AppColors.warningFor(true), AppColors.warningDark);
      expect(AppColors.warningFor(false), AppColors.warning);
    });
  });
}
