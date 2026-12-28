import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import 'package:coinpath/l10n/locale_config.dart';

/// Grid whose items are rearranged by pressing and holding, then dragging,
/// like icons on a phone home screen. Grid twin of [LongPressReorderList]; the
/// cards look exactly as they do in a plain grid, with no drag handles.
///
/// While an item is dragged the others make room for it live, the dragged item
/// leaves a faint ghost where it will land, and the grid scrolls when the
/// finger nears the top or bottom edge. [onReorder] is called once, on release,
/// with the item's index before the move and its FINAL index after it.
///
/// A quick tap still reaches the item's own `onTap`. Screen readers get "Move
/// earlier / Move later" actions on each item instead of dragging.
class LongPressReorderGrid<T> extends StatefulWidget {
  const LongPressReorderGrid({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    required this.onReorder,
    this.padding,
    this.crossAxisCount = 2,
    this.spacing = 12,
    this.childAspectRatio = 1,
    this.cornerRadius = 16,
  });

  final List<T> items;

  /// Stable, unique id per item: lets Flutter follow an item while it moves.
  final String Function(T item) idOf;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final void Function(int oldIndex, int newIndex) onReorder;
  final EdgeInsetsGeometry? padding;
  final int crossAxisCount;

  /// Gap between columns and between rows.
  final double spacing;
  final double childAspectRatio;

  /// Corner radius of the lifted card's shadow; match the cards' own radius.
  final double cornerRadius;

  @override
  State<LongPressReorderGrid<T>> createState() =>
      _LongPressReorderGridState<T>();
}

class _LongPressReorderGridState<T> extends State<LongPressReorderGrid<T>> {
  static const _edgeZone = 72.0;
  static const _maxScrollStep = 14.0;

  final _scroll = ScrollController();
  Timer? _autoScroll;
  Offset? _pointer;
  String? _draggedId;

  /// Order shown while dragging, and until the parent hands back the saved order.
  List<T>? _preview;

  List<T> get _shown => _preview ?? widget.items;

  @override
  void didUpdateWidget(LongPressReorderGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent now holds the new order (or the data changed under us): stop previewing.
    if (_draggedId == null || (_preview?.length ?? 0) != widget.items.length) {
      _preview = null;
    }
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _startDrag(String id) {
    setState(() {
      _draggedId = id;
      _preview = [...widget.items];
    });
    _autoScroll?.cancel();
    _autoScroll = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _scrollNearEdge(),
    );
  }

  /// The dragged item is over [targetId]: take that slot and let the rest shift.
  void _hover(String draggedId, String targetId) {
    if (draggedId == targetId) return;
    final list = [..._shown];
    final from = list.indexWhere((e) => widget.idOf(e) == draggedId);
    final to = list.indexWhere((e) => widget.idOf(e) == targetId);
    if (from < 0 || to < 0) return;
    list.insert(to, list.removeAt(from));
    setState(() => _preview = list);
  }

  void _finishDrag() {
    final id = _draggedId;
    final preview = _preview;
    _autoScroll?.cancel();
    _autoScroll = null;
    _pointer = null;
    _draggedId = null;

    final from = id == null
        ? -1
        : widget.items.indexWhere((e) => widget.idOf(e) == id);
    final to = id == null || preview == null
        ? -1
        : preview.indexWhere((e) => widget.idOf(e) == id);
    if (from < 0 || to < 0 || from == to) {
      setState(() => _preview = null);
      return;
    }
    // Keep showing the previewed order until the parent rebuilds with the saved one;
    // if the parent rejects/ignores the reorder, drop the stale preview next frame.
    setState(() {});
    widget.onReorder(from, to);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _draggedId == null && _preview != null) {
        setState(() => _preview = null);
      }
    });
  }

  void _scrollNearEdge() {
    final pointer = _pointer;
    final box = context.findRenderObject();
    if (pointer == null ||
        !_scroll.hasClients ||
        box is! RenderBox ||
        !box.attached) {
      return;
    }

    final y = box.globalToLocal(pointer).dy;
    final bottomEdge = box.size.height - _edgeZone;
    var step = 0.0;
    if (y < _edgeZone) {
      step = -_maxScrollStep * ((_edgeZone - y) / _edgeZone).clamp(0.0, 1.0);
    } else if (y > bottomEdge) {
      step = _maxScrollStep * ((y - bottomEdge) / _edgeZone).clamp(0.0, 1.0);
    }
    if (step == 0) return;

    final position = _scroll.position;
    _scroll.jumpTo(
      (position.pixels + step)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = _shown;
    final indexById = {
      for (var i = 0; i < shown.length; i++) widget.idOf(shown[i]): i,
    };

    return GridView.builder(
      controller: _scroll,
      padding: widget.padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.spacing,
        mainAxisSpacing: widget.spacing,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemCount: shown.length,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<String>) return null;
        return indexById[key.value];
      },
      itemBuilder: (context, index) {
        final item = shown[index];
        final id = widget.idOf(item);

        return DragTarget<String>(
          key: ValueKey(id),
          onWillAcceptWithDetails: (details) {
            if (_draggedId == null || details.data != _draggedId) return false;
            _hover(details.data, id);
            return true;
          },
          builder: (context, _, _) => LayoutBuilder(
            builder: (context, constraints) {
              final tile = Semantics(
                customSemanticsActions: {
                  if (index > 0)
                    CustomSemanticsAction(label: l10n.reorderMoveEarlier): () =>
                        widget.onReorder(index, index - 1),
                  if (index < shown.length - 1)
                    CustomSemanticsAction(label: l10n.reorderMoveLater): () =>
                        widget.onReorder(index, index + 1),
                },
                child: widget.itemBuilder(context, item),
              );

              return LongPressDraggable<String>(
                data: id,
                maxSimultaneousDrags: 1,
                onDragStarted: () => _startDrag(id),
                onDragUpdate: (details) => _pointer = details.globalPosition,
                onDragEnd: (_) => _finishDrag(),
                feedback: _lifted(
                  SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: tile,
                  ),
                ),
                childWhenDragging: Opacity(opacity: 0.25, child: tile),
                child: tile,
              );
            },
          ),
        );
      },
    );
  }

  /// The card being dragged grows slightly and casts a shadow, as if lifted.
  Widget _lifted(Widget child) {
    return Transform.scale(
      scale: 1.05,
      child: Material(
        elevation: 10,
        color: Colors.transparent,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(widget.cornerRadius),
        child: child,
      ),
    );
  }
}
