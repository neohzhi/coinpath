import 'package:material_ui/material_ui.dart';

extension AppNavigation on BuildContext {
  /// Pushes [page] using [MaterialPageRoute], which adapts transitions
  /// (including iOS edge-swipe back) via [PageTransitionsTheme].
  Future<T?> pushPage<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute<T>(builder: (_) => page));
}
