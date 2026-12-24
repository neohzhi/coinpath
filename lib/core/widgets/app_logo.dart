import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';

/// The Coinpath app icon (rounded version), used in the Home app bar.
///
/// Needs this in pubspec.yaml:
///   flutter:
///     assets:
///       - assets/icons/coinpath_rounded_256.png
///
/// If the asset is not registered (or missing) a wallet tile is shown instead,
/// so a pubspec slip can never break the screen.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  static const String assetPath = 'assets/icons/coinpath_rounded_256.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    // Decode at display size instead of keeping a 1024 x 1024 bitmap in memory.
    final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        cacheWidth: decodeWidth,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics:
            true, // decorative: the "Coinpath" title sits right next to it
        errorBuilder: (_, _, _) => _WalletFallback(size: size),
      ),
    );
  }
}

class _WalletFallback extends StatelessWidget {
  const _WalletFallback({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.account_balance_wallet,
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }
}
