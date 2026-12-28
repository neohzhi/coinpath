import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Vertical list whose items are rearranged by pressing and holding, then
/// dragging, like icons on a phone home screen. There are no drag handles, so
/// the cards look exactly as they do in a plain list.
///
/// A quick tap still reaches the item's own `onTap`. Screen readers get "move
/// up / move down" actions from [ReorderableListView] automatically.
///
/// [onReorder] receives the item's index before the move and its FINAL index
/// after it (not Flutter's older "index before removal" convention).
class LongPressReorderList<T> extends StatelessWidget {
  const LongPressReorderList({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    required this.onReorder,
    this.padding,
    this.spacing = 12,
    this.cornerRadius = 20,
  });

  final List<T> items;

  /// Stable, unique id per item: lets Flutter follow an item while it moves.
  final String Function(T item) idOf;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final void Function(int oldIndex, int newIndex) onReorder;
  final EdgeInsetsGeometry? padding;

  /// Gap below every item (included in the draggable area).
  final double spacing;

  /// Corner radius of the lifted card's shadow; match the cards' own radius.
  final double cornerRadius;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: padding?.resolve(Directionality.of(context)),
      buildDefaultDragHandles: false,
      itemCount: items.length,
      proxyDecorator: _liftedCard,
      onReorderStart: (_) => _haptic(HapticFeedback.mediumImpact),
      onReorderItem: (oldIndex, newIndex) {
        _haptic(HapticFeedback.selectionClick);
        onReorder(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final item = items[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(idOf(item)),
          index: index,
          child: Padding(
            padding: EdgeInsets.only(bottom: spacing),
            child: itemBuilder(context, item),
          ),
        );
      },
    );
  }

  /// Haptics are a nicety: devices or test environments without them must not fail the drag.
  static void _haptic(Future<void> Function() pulse) =>
      unawaited(pulse().catchError((Object _) {}));

  /// The card being dragged grows slightly and casts a shadow, as if lifted.
  Widget _liftedCard(Widget child, int index, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.03 * t,
          child: Material(
            elevation: 10 * t,
            color: Colors.transparent,
            shadowColor: Colors.black54,
            borderRadius: BorderRadius.circular(cornerRadius),
            child: child,
          ),
        );
      },
    );
  }
}
