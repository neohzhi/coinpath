import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Bottom-edge rules for gesture / 3-button navigation, in one place.
///
/// The app draws edge-to-edge, so the system navigation bar overlaps whatever
/// is at the bottom of the screen unless it is padded.
///
/// Inside the main tabs the outer Scaffold's NavigationBar already consumes the
/// bottom inset (so [MediaQuery.paddingOf] reports 0 there); on pushed screens
/// there is no bar and the real inset is reported. Using `paddingOf` therefore
/// does the right thing in both situations without the screens knowing which.
extension SystemInsets on BuildContext {
  /// Height reserved so content clears a standard FloatingActionButton
  /// (56dp + 16dp margin + breathing room).
  static const double fabClearance = 88;

  /// Padding for a scrollable body: [horizontal]/[top]/[bottom] plus the system
  /// gesture bar, plus FAB clearance when [fab] is true.
  EdgeInsets scrollPadding({
    double horizontal = 20,
    double top = 16,
    double bottom = 16,
    bool fab = false,
  }) {
    final inset = MediaQuery.paddingOf(this).bottom;
    return EdgeInsets.fromLTRB(
      horizontal,
      top,
      horizontal,
      bottom + inset + (fab ? fabClearance : 0),
    );
  }

  /// Bottom padding inside a modal bottom sheet: whichever is taller, the
  /// keyboard or the gesture bar, plus [extra].
  double sheetBottomPadding([double extra = 24]) {
    final m = MediaQuery.of(this);
    return math.max(m.viewInsets.bottom, m.viewPadding.bottom) + extra;
  }
}
