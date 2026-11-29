import 'package:material_ui/material_ui.dart';

extension AppNavigation on BuildContext {
  /// Pushes [page] as a standard Material route.
  Future<T?> pushPage<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute<T>(builder: (_) => page));
}
