import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/app_navigation_bar.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

List<AppNavDestination> _destinationsFor(Locale locale) {
  final l10n = lookupSafeAppLocalizations(locale);
  return [
    AppNavDestination(
      label: l10n.navHome,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    AppNavDestination(
      label: l10n.navActivity,
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
    ),
    AppNavDestination(
      label: l10n.navBudgets,
      icon: Icons.pie_chart_outline,
      selectedIcon: Icons.pie_chart,
    ),
    AppNavDestination(
      label: l10n.navAnalytics,
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
    ),
    AppNavDestination(
      label: l10n.navMore,
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view,
    ),
  ];
}

Future<void> _pumpBar(
  WidgetTester tester, {
  required List<AppNavDestination> destinations,
  int selectedIndex = 0,
  ValueChanged<int>? onSelected,
  Size size = const Size(320, 640),
  double textScale = 1.0,
  bool boldText = false,
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets? viewPadding,
  EdgeInsets viewInsets = EdgeInsets.zero,
  ThemeData? theme,
  Widget? body,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        boldText: boldText,
        padding: padding,
        viewPadding: viewPadding ?? padding,
        viewInsets: viewInsets,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? AppTheme.lightTheme(),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: kSupportedLocales,
        localeListResolutionCallback: resolveAppLocaleList,
        builder: (context, child) => Directionality(
          textDirection: textDirection,
          child: child!,
        ),
        home: Scaffold(
          body: body ?? const SizedBox.expand(),
          bottomNavigationBar: AppNavigationBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectCleanSingleLineAndBounds(
  WidgetTester tester,
  List<AppNavDestination> destinations,
) {
  expect(tester.takeException(), isNull);

  final barFinder = find.byType(NavigationBar);
  expect(barFinder, findsOneWidget);
  final barRect = tester.getRect(barFinder);

  final destFinder = find.byType(NavigationDestination);
  expect(destFinder, findsNWidgets(destinations.length));

  for (var i = 0; i < destinations.length; i++) {
    final dest = destinations[i];
    final singleDestFinder = destFinder.at(i);
    final destRect = tester.getRect(singleDestFinder);

    // Minimum 48x48 logical px tap target.
    expect(
      destRect.width,
      greaterThanOrEqualTo(48.0),
      reason: 'Tab "$dest" width ${destRect.width} < 48dp',
    );
    expect(
      destRect.height,
      greaterThanOrEqualTo(48.0),
      reason: 'Tab "$dest" height ${destRect.height} < 48dp',
    );

    // Tooltip preserves full label.
    final widget = tester.widget<NavigationDestination>(singleDestFinder);
    expect(widget.tooltip, dest.tooltip ?? dest.label);

    // Label renders strictly on one line with ellipsis and never clips outside
    // its destination or the NavigationBar.
    final textFinder = find.descendant(
      of: singleDestFinder,
      matching: find.text(dest.label),
    );
    expect(textFinder, findsOneWidget);

    final renderParagraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: textFinder,
        matching: find.byType(RichText),
      ),
    );
    expect(renderParagraph.maxLines, 1);
    expect(renderParagraph.overflow, TextOverflow.ellipsis);
    expect(renderParagraph.softWrap, isFalse);

    final labelRect = tester.getRect(textFinder);
    expect(
      labelRect.top,
      greaterThanOrEqualTo(barRect.top - 0.5),
      reason: 'Label "${dest.label}" clipped above NavigationBar',
    );
    expect(
      labelRect.bottom,
      lessThanOrEqualTo(barRect.bottom + 0.5),
      reason: 'Label "${dest.label}" clipped below NavigationBar',
    );
    expect(
      labelRect.left,
      greaterThanOrEqualTo(destRect.left - 0.5),
      reason: 'Label "${dest.label}" overflowed left of its destination',
    );
    expect(
      labelRect.right,
      lessThanOrEqualTo(destRect.right + 0.5),
      reason: 'Label "${dest.label}" overflowed right of its destination',
    );

    // Icon stays within NavigationBar bounds as well.
    final iconFinder = find.descendant(
      of: singleDestFinder,
      matching: find.byType(Icon),
    );
    expect(iconFinder, findsOneWidget);
    final iconRect = tester.getRect(iconFinder);
    expect(iconRect.top, greaterThanOrEqualTo(barRect.top - 0.5));
    expect(iconRect.bottom, lessThanOrEqualTo(barRect.bottom + 0.5));
  }
}

void main() {
  group('All supported locales across narrow widths and text scales', () {
    for (final locale in kSupportedLocales) {
      for (final width in const [320.0, 360.0]) {
        for (final scale in const [1.0, 1.5, 2.0]) {
          testWidgets(
            '${locale.toLanguageTag()} at ${width.toInt()}dp, ${scale}x',
            (tester) async {
              final destinations = _destinationsFor(locale);
              await _pumpBar(
                tester,
                destinations: destinations,
                size: Size(width, 680),
                textScale: scale,
                locale: locale,
              );

              _expectCleanSingleLineAndBounds(tester, destinations);
            },
          );
        }
      }
    }
  });

  group('computeLabelScaleCap', () {
    // In flutter_test (Ahem font), each glyph is a square of fontSize * scale.
    const style = TextStyle(fontFamily: 'Ahem', fontSize: 12);
    const labels = ['Home', 'Analytics'];

    Future<double> capFor(
      WidgetTester tester, {
      required double maxLabelWidth,
      double userScale = 2.0,
    }) async {
      late double cap;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(userScale)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                cap = AppNavigationBar.computeLabelScaleCap(
                  context: context,
                  labels: labels,
                  maxLabelWidth: maxLabelWidth,
                  style: style,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      return cap;
    }

    testWidgets('uses full 1.3x cap when width permits', (tester) async {
      // "Analytics" is 9 * 12 * 1.3 = 140.4 -> fits in 145dp.
      expect(
        await capFor(tester, maxLabelWidth: 145),
        AppNavigationBar.maxLabelScale,
      );
    });

    testWidgets('steps down smoothly between 1.0x and 1.3x', (tester) async {
      // 9 * 12 * 1.0 = 108dp, 9 * 12 * 1.3 = 140.4dp -> fits at ~1.15x in 125dp.
      final cap = await capFor(tester, maxLabelWidth: 125);
      expect(cap, greaterThan(AppNavigationBar.minLabelScale));
      expect(cap, lessThan(AppNavigationBar.maxLabelScale));
    });

    testWidgets('clamps at 1.0x floor when even normal size overflows', (
      tester,
    ) async {
      // 9 * 12 = 108dp > 60dp -> stays at 1.0x (never shrinks unreadably).
      expect(
        await capFor(tester, maxLabelWidth: 60),
        AppNavigationBar.minLabelScale,
      );
    });
  });

  testWidgets('does not disable text scaling globally outside nav bar', (
    tester,
  ) async {
    late TextScaler bodyScaler;
    final destinations = _destinationsFor(const Locale('en'));

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(320, 640),
      textScale: 2.0,
      body: Builder(
        builder: (context) {
          bodyScaler = MediaQuery.textScalerOf(context);
          return const Center(child: Text('Body content'));
        },
      ),
    );

    expect(bodyScaler.scale(16), 32);
    _expectCleanSingleLineAndBounds(tester, destinations);
  });

  testWidgets('extra-long labels at 320dp, 2.0x, bold text keep semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      int? selected;
      const longDestinations = [
        AppNavDestination(
          label: 'Overview Dashboard',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
        ),
        AppNavDestination(
          label: 'Transactions Activity',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
        ),
        AppNavDestination(
          label: 'Monthly Spending Budgets',
          icon: Icons.pie_chart_outline,
          selectedIcon: Icons.pie_chart,
        ),
        AppNavDestination(
          label: 'Financial Analytics Reports',
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart,
        ),
        AppNavDestination(
          label: 'More Tools & Settings',
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view,
        ),
      ];

      await _pumpBar(
        tester,
        destinations: longDestinations,
        size: const Size(320, 640),
        textScale: 2.0,
        boldText: true,
        onSelected: (i) => selected = i,
      );

      _expectCleanSingleLineAndBounds(tester, longDestinations);

      final destFinder = find.byType(NavigationDestination);
      for (var i = 0; i < longDestinations.length; i++) {
        final node = tester.getSemantics(destFinder.at(i));
        expect(node.label, '${longDestinations[i].label}\nTab ${i + 1} of 5');
      }

      await tester.tap(destFinder.at(3));
      await tester.pump();
      expect(selected, 3);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('handles RTL, bold text, and bottom SafeArea gesture inset', (
    tester,
  ) async {
    int? selected;
    final destinations = _destinationsFor(const Locale('en'));

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(360, 780),
      textScale: 2.0,
      boldText: true,
      textDirection: TextDirection.rtl,
      padding: const EdgeInsets.only(top: 44, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      onSelected: (i) => selected = i,
    );

    _expectCleanSingleLineAndBounds(tester, destinations);

    final barRect = tester.getRect(find.byType(AppNavigationBar));
    final destFinder = find.byType(NavigationDestination);
    final firstRect = tester.getRect(destFinder.at(0));
    final lastRect = tester.getRect(destFinder.at(4));

    // RTL places first destination on the right and last on the left.
    expect(firstRect.left, greaterThan(lastRect.left));
    // Bottom gesture-bar inset (34dp) keeps tap targets clear of the home bar.
    expect(barRect.bottom - firstRect.bottom, greaterThanOrEqualTo(34));
    // Top status-bar padding (44dp) is never added inside the bottom nav bar.
    expect(firstRect.top - barRect.top, lessThan(1));

    await tester.tap(destFinder.at(2));
    await tester.pump();
    expect(selected, 2);
  });

  testWidgets('maintains bottom viewPadding when keyboard consumes padding', (
    tester,
  ) async {
    final destinations = _destinationsFor(const Locale('en'));

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(360, 780),
      textScale: 1.5,
      padding: const EdgeInsets.only(top: 44, bottom: 0),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      viewInsets: const EdgeInsets.only(bottom: 280),
    );

    _expectCleanSingleLineAndBounds(tester, destinations);

    final barRect = tester.getRect(find.byType(AppNavigationBar));
    final firstRect = tester.getRect(find.byType(NavigationDestination).first);
    expect(barRect.bottom - firstRect.bottom, greaterThanOrEqualTo(34));
  });

  testWidgets('expands height smoothly when label line height requires room', (
    tester,
  ) async {
    final destinations = _destinationsFor(const Locale('zh'));
    final tallLabelTheme = AppTheme.lightTheme().copyWith(
      navigationBarTheme: AppTheme.lightTheme().navigationBarTheme.copyWith(
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 22, height: 2.0, fontWeight: FontWeight.w700),
        ),
      ),
    );

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(412, 800),
      textScale: 1.5,
      theme: tallLabelTheme,
    );

    _expectCleanSingleLineAndBounds(tester, destinations);
    final barHeight = tester.getRect(find.byType(NavigationBar)).height;
    expect(barHeight, greaterThan(AppNavigationBar.baseHeight));
  });

  for (final entry in {
    'light': AppTheme.lightTheme(),
    'dark': AppTheme.darkTheme(),
  }.entries) {
    testWidgets('${entry.key} theme meets Flutter a11y guidelines at 320dp', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        final destinations = _destinationsFor(const Locale('en'));
        await _pumpBar(
          tester,
          destinations: destinations,
          size: const Size(320, 640),
          textScale: 1.5,
          theme: entry.value,
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        handle.dispose();
      }
    });
  }
}
