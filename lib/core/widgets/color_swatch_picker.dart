import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Horizontally scrolling row of colour swatches from [AppColors.categoryPalette].
///
/// [selected] and [onChanged] use ARGB ints (`Color.toARGB32()`), which is how
/// colours are stored on accounts, categories and goals.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const palette = AppColors.categoryPalette;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < palette.length; i++)
            _Swatch(
              color: palette[i],
              label: context.l10n.colorSwatchLabel(i + 1, palette.length),
              isSelected: selected == palette[i].toARGB32(),
              onTap: () => onChanged(palette[i].toARGB32()),
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: CircleAvatar(
                radius: 16,
                backgroundColor: color,
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 16,
                        color: AppColors.onColor(color),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
