import 'package:material_ui/material_ui.dart';
import 'package:coinpath/core/theme/app_colors.dart';

/// One choice in an [AppDropdown].
class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.icon,
    this.color,
    this.detail,
  });

  final T value;
  final String label;

  /// Optional leading icon, tinted with [color] (e.g. an account or category icon).
  final IconData? icon;
  final Color? color;

  /// Quiet secondary text shown after the label in the open menu (e.g. a balance).
  final String? detail;
}

/// The app's single-choice dropdown: the filled field from the input theme, and an
/// open menu that drops below it as a rounded card, with icons and secondary text.
///
/// Built on Material 3's `DropdownMenu`. It never opens the keyboard, and it
/// is exposed to screen readers under [label] (or [semanticLabel] when a heading
/// above the field already names it, so the title is not repeated on screen).
class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.errorText,
    this.semanticLabel,
  });

  final List<AppDropdownItem<T>> items;

  /// The selected value, or null for none. Must be one of [items] to show.
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? errorText;
  final String? semanticLabel;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  late final TextEditingController _text;
  T? _selected;

  AppDropdownItem<T>? _itemFor(T? value) {
    for (final item in widget.items) {
      if (item.value == value) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _selected = widget.value;
    _text = TextEditingController(text: _itemFor(_selected)?.label ?? '');
  }

  @override
  void didUpdateWidget(AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow the parent when it changes the selection (or the list of choices).
    _selected = widget.value;
    final label = _itemFor(_selected)?.label ?? '';
    if (_text.text != label) _text.text = label;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final menuSurface = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightCard;
    final selected = _itemFor(_selected);
    final selectedIcon = selected?.icon;

    final menu = DropdownMenu<T>(
      controller: _text,
      initialSelection: _selected,
      expandedInsets: EdgeInsets.zero,
      requestFocusOnTap: false,
      menuHeight: 320,
      label: widget.label == null ? null : Text(widget.label!),
      errorText: widget.errorText,
      leadingIcon: selectedIcon == null
          ? null
          : Icon(
              selectedIcon,
              color: selected?.color == null
                  ? null
                  : AppColors.iconOnTint(
                      selected!.color!,
                      isDark: isDark,
                      tintAlpha: 0,
                      surface: theme.colorScheme.surfaceContainerHighest,
                    ),
            ),
      onSelected: (value) {
        if (value == null) return;
        setState(() => _selected = value);
        widget.onChanged(value);
      },
      dropdownMenuEntries: [
        for (final item in widget.items)
          DropdownMenuEntry<T>(
            value: item.value,
            label: item.label,
            leadingIcon: item.icon == null
                ? null
                : Icon(
                    item.icon,
                    size: 20,
                    color: item.color == null
                        ? null
                        : AppColors.iconOnTint(
                            item.color!,
                            isDark: isDark,
                            tintAlpha: 0,
                            surface: menuSurface,
                          ),
                  ),
            labelWidget: item.detail == null
                ? null
                : Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          item.detail!,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
      ],
    );

    return widget.semanticLabel == null
        ? menu
        : Semantics(label: widget.semanticLabel, child: menu);
  }
}
