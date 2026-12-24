import 'package:material_ui/material_ui.dart';

/// Central registry mapping the integer icon codes persisted in user data to
/// compile-time `Icons.*` constants.
///
/// Why: the app stores icons as ints and used to rebuild them with
/// `IconData(code, fontFamily: 'MaterialIcons')`. A non-constant IconData makes
/// `flutter build apk/appbundle/ios --release` abort with "cannot tree shake
/// icon fonts" (unless `--no-tree-shake-icons` is passed, which ships the whole
/// 1.5 MB font). Resolving through constants keeps tree-shaking working.
///
/// It also means the code points are always the real ones from the Flutter
/// version in use, instead of hand-typed hex literals.
class AppIcons {
  AppIcons._();

  static const IconData fallback = Icons.category;

  /// Icons offered in the category / goal pickers.
  static const List<IconData> pickable = [
    Icons.restaurant,
    Icons.local_cafe,
    Icons.shopping_cart,
    Icons.shopping_bag,
    Icons.directions_car,
    Icons.directions_bus,
    Icons.local_gas_station,
    Icons.movie,
    Icons.sports_esports,
    Icons.music_note,
    Icons.lightbulb,
    Icons.wifi,
    Icons.phone_android,
    Icons.medical_services,
    Icons.fitness_center,
    Icons.spa,
    Icons.school,
    Icons.child_care,
    Icons.pets,
    Icons.home,
    Icons.build,
    Icons.flight,
    Icons.hotel,
    Icons.card_giftcard,
    Icons.work,
    Icons.laptop,
    Icons.trending_up,
    Icons.savings,
    Icons.payments,
    Icons.receipt_long,
  ];

  // Icons used by seeds, account types, goals and assets that are not in the
  // picker but must still resolve.
  static const List<IconData> _internal = [
    Icons.category,
    Icons.account_balance,
    Icons.account_balance_wallet,
    Icons.credit_card,
    Icons.currency_bitcoin,
    Icons.flight_takeoff,
    Icons.flag,
    Icons.apartment,
    Icons.more_horiz,
  ];

  static final Map<int, IconData> _byCode = {
    for (final i in [...pickable, ..._internal]) i.codePoint: i,
  };

  /// Resolves a stored code; unknown codes (e.g. from an old backup made with
  /// a different icon font) show [fallback] instead of an empty box.
  static IconData resolve(int? code) =>
      code == null ? fallback : (_byCode[code] ?? fallback);

  static int codeOf(IconData icon) => icon.codePoint;
}
