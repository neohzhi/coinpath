import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/utils/insets.dart';

/// The standard add/edit bottom sheet: rounded top, scrolls when the keyboard is
/// open, and keeps its last field clear of the gesture bar and the keyboard.
///
/// [builder] returns the sheet's content. It receives the sheet's own context
/// (use it for `Navigator.pop`) and a `setState` for the sheet's local state, so
/// callers do not need their own `StatefulBuilder`.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required List<Widget> Function(
    BuildContext sheetContext,
    StateSetter setSheetState,
  )
  builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          top: 24,
          bottom: sheetContext.sheetBottomPadding(),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: builder(sheetContext, setSheetState),
          ),
        ),
      ),
    ),
  );
}
