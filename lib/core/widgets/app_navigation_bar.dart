import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// A single destination in [AppNavigationBar] (and companion rails).
class AppNavDestination {
  const AppNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.tooltip,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? tooltip;
}

/// Theme-native Material 3 [NavigationBar] guarded against overflow, wrapping,
/// vertical clipping, and broken touch targets under narrow widths, large
/// system text scaling, bold text, long localized labels, RTL, and system
/// gesture-bar insets.
///
/// Rather than disabling text scaling app-wide, this bar locally bounds label
/// scaling between [minLabelScale] and [maxLabelScale] using real text
/// measurement so labels honor the user's text scale as far as the tab width
/// allows. Any label that still exceeds its tab width at [minLabelScale] stays
/// on a single ellipsized line while keeping its full accessible name and
/// long-press tooltip.
class AppNavigationBar extends StatefulWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Floor for adaptive label scale stepping so labels never shrink below
  /// normal readable size (unless the user's own system scale is below 1.0x).
  static const double minLabelScale = 1.0;

  /// Ceiling for nav-bar label scaling, matching Material 3's NavigationBar
  /// hierarchy cap.
  static const double maxLabelScale = 1.3;

  /// Standard Material 3 NavigationBar content height (well above 48dp).
  static const double baseHeight = 80.0;

  /// Default padding applied around each destination label so adjacent labels
  /// keep a horizontal gutter even on narrow 320dp screens.
  static const EdgeInsets defaultLabelPadding = EdgeInsets.fromLTRB(2, 4, 2, 0);

  // Material 3 NavigationIndicator height plus minimum top/bottom clearance.
  static const double _indicatorHeight = 32.0;
  static const double _verticalClearance = 16.0;
  static const int _fitSearchSteps = 6;

  /// Computes the largest scale cap in `[minLabelScale, maxLabelScale]` at
  /// which every string in [labels] fits on one line within [maxLabelWidth].
  ///
  /// Returns [minLabelScale] if even normal size overflows [maxLabelWidth]
  /// (individual overflowing labels then ellipsize cleanly on one line).
  static double computeLabelScaleCap({
    required BuildContext context,
    required List<String> labels,
    required double maxLabelWidth,
    required TextStyle style,
  }) {
    if (labels.isEmpty || !maxLabelWidth.isFinite) return maxLabelScale;
    if (maxLabelWidth <= 0) return minLabelScale;

    final userScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);

    bool fitsAt(double cap) {
      final scaler = userScaler.clamp(maxScaleFactor: cap);
      for (final label in labels) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          maxLines: 1,
          textDirection: direction,
          textScaler: scaler,
          locale: locale,
        )..layout(maxWidth: double.infinity);
        final width = painter.width.ceilToDouble();
        painter.dispose();
        if (width > maxLabelWidth) return false;
      }
      return true;
    }

    if (fitsAt(maxLabelScale)) return maxLabelScale;
    if (!fitsAt(minLabelScale)) return minLabelScale;

    var low = minLabelScale;
    var high = maxLabelScale;
    for (var i = 0; i < _fitSearchSteps; i++) {
      final mid = (low + high) / 2;
      if (fitsAt(mid)) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return low;
  }

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar> {
  double? _cachedMaxLabelWidth;
  List<String>? _cachedLabels;
  TextScaler? _cachedScaler;
  bool? _cachedBoldText;
  TextDirection? _cachedDirection;
  Locale? _cachedLocale;
  TextStyle? _cachedStyle;
  EdgeInsets? _cachedLabelPadding;
  double? _cachedBaseHeight;

  double _cachedCap = AppNavigationBar.maxLabelScale;
  double _cachedHeight = AppNavigationBar.baseHeight;

  TextStyle _resolveFitStyle(BuildContext context) {
    final theme = Theme.of(context);
    final navTheme = NavigationBarTheme.of(context);
    final selectedStyle =
        navTheme.labelTextStyle?.resolve(const {WidgetState.selected}) ??
        theme.textTheme.labelMedium ??
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
    final baseStyle =
        theme.textTheme.bodyMedium ?? DefaultTextStyle.of(context).style;
    var resolved = baseStyle.merge(selectedStyle);
    if (MediaQuery.boldTextOf(context)) {
      resolved = resolved.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return resolved;
  }

  double _measureMaxLineHeight({
    required List<String> labels,
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
    required Locale? locale,
  }) {
    var maxHeight = 0.0;
    for (final sample in <String>[...labels, 'Ag\u6C49']) {
      final painter = TextPainter(
        text: TextSpan(text: sample, style: style),
        maxLines: 1,
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
      )..layout(maxWidth: double.infinity);
      if (painter.height > maxHeight) {
        maxHeight = painter.height;
      }
      painter.dispose();
    }
    return maxHeight;
  }

  (double cap, double height, EdgeInsets labelPadding) _measureLayout(
    BuildContext context,
    double tabWidth,
  ) {
    final navTheme = NavigationBarTheme.of(context);
    final direction = Directionality.of(context);
    final labelPadding =
        (navTheme.labelPadding ?? AppNavigationBar.defaultLabelPadding).resolve(
          direction,
        );
    final maxLabelWidth = math.max(0.0, tabWidth - labelPadding.horizontal);
    final labels = <String>[for (final d in widget.destinations) d.label];
    final scaler = MediaQuery.textScalerOf(context);
    final boldText = MediaQuery.boldTextOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    final fitStyle = _resolveFitStyle(context);
    final baseHeight = math.max(
      kMinInteractiveDimension,
      navTheme.height ?? AppNavigationBar.baseHeight,
    );

    if (_cachedMaxLabelWidth == maxLabelWidth &&
        listEquals(_cachedLabels, labels) &&
        _cachedScaler == scaler &&
        _cachedBoldText == boldText &&
        _cachedDirection == direction &&
        _cachedLocale == locale &&
        _cachedStyle == fitStyle &&
        _cachedLabelPadding == labelPadding &&
        _cachedBaseHeight == baseHeight) {
      return (_cachedCap, _cachedHeight, labelPadding);
    }

    final cap = AppNavigationBar.computeLabelScaleCap(
      context: context,
      labels: labels,
      maxLabelWidth: maxLabelWidth,
      style: fitStyle,
    );
    final effectiveScaler = scaler.clamp(maxScaleFactor: cap);
    final lineHeight = _measureMaxLineHeight(
      labels: labels,
      style: fitStyle,
      scaler: effectiveScaler,
      direction: direction,
      locale: locale,
    );
    final requiredHeight =
        AppNavigationBar._indicatorHeight +
        labelPadding.vertical +
        lineHeight +
        AppNavigationBar._verticalClearance;
    final height = math.max(baseHeight, requiredHeight.ceilToDouble());

    _cachedMaxLabelWidth = maxLabelWidth;
    _cachedLabels = labels;
    _cachedScaler = scaler;
    _cachedBoldText = boldText;
    _cachedDirection = direction;
    _cachedLocale = locale;
    _cachedStyle = fitStyle;
    _cachedLabelPadding = labelPadding;
    _cachedBaseHeight = baseHeight;
    _cachedCap = cap;
    _cachedHeight = height;

    return (cap, height, labelPadding);
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.destinations.length >= 2);
    final media = MediaQuery.of(context);
    // Preserve bottom gesture-bar clearance while a soft keyboard consumes
    // MediaQuery.padding.bottom, without ignoring explicit padding-only setups.
    final maintainBottomViewPadding =
        media.viewInsets.bottom > 0 &&
        media.viewPadding.bottom > media.padding.bottom;

    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = math.max(
            0.0,
            constraints.maxWidth - media.padding.horizontal,
          );
          final tabWidth = availableWidth / widget.destinations.length;
          final (cap, height, labelPadding) = _measureLayout(context, tabWidth);

          return MediaQuery.withClampedTextScaling(
            maxScaleFactor: cap,
            child: NavigationBar(
              height: height,
              labelPadding: labelPadding,
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onDestinationSelected,
              maintainBottomViewPadding: maintainBottomViewPadding,
              destinations: [
                for (final d in widget.destinations)
                  DefaultTextStyle.merge(
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    child: NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                      tooltip: d.tooltip ?? d.label,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
