import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';

/// The app's standard surface: card colour, hairline border, rounded corners.
///
/// Built on [Material] rather than a decorated `Container` so that an [onTap]
/// ripple (and the ripples of any button inside the card) is drawn on top of
/// the card colour instead of being hidden underneath it.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = AppRadii.md,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// Overrides the default hairline, e.g. to highlight a warning.
  final Color? borderColor;

  /// Makes the whole card tappable, with a ripple clipped to its corners.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final content = Padding(padding: padding, child: child);

    final card = Material(
      color: theme.cardTheme.color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? AppColors.cardBorder(isDark)),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );

    return margin == null ? card : Padding(padding: margin!, child: card);
  }
}
