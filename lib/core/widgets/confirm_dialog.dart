import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/l10n/locale_config.dart';

bool _isCupertinoPlatform(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// Standard destructive-action confirmation. Returns true only if confirmed.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final isCupertino = _isCupertinoPlatform(ctx);
      final destructiveLabel = confirmLabel ?? l10n.actionDelete;
      return AlertDialog.adaptive(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: isCupertino
            ? [
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(ctx.l10n.actionCancel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(destructiveLabel),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(ctx.l10n.actionCancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ctx.expenseColor,
                    foregroundColor: AppColors.onColor(ctx.expenseColor),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(destructiveLabel),
                ),
              ],
      );
    },
  );
  return result == true;
}

/// Bottom notice with an Undo action. Pass the messenger captured *before* any
/// navigation so it still works after the screen is popped.
void showUndoSnackBar(
  ScaffoldMessengerState messenger,
  String message,
  VoidCallback onUndo, {
  String? actionLabel,
}) {
  final label =
      actionLabel ??
      (messenger.mounted ? messenger.context.l10n.actionUndo : 'Undo');
  showNotice(
    messenger,
    message,
    actionLabel: label,
    onAction: onUndo,
    duration: const Duration(seconds: 6),
  );
}

/// Confirmation for a non-destructive action (e.g. adding imported rows).
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final isCupertino = _isCupertinoPlatform(ctx);
      final okLabel = confirmLabel ?? l10n.actionOk;
      return AlertDialog.adaptive(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: isCupertino
            ? [
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(ctx.l10n.actionCancel),
                ),
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(okLabel),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(ctx.l10n.actionCancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(okLabel),
                ),
              ],
      );
    },
  );
  return result == true;
}

/// Runs [task] behind a modal "please wait" dialog that cannot be dismissed, so
/// the user cannot edit data or start a second import while one is running.
Future<T> runWithProgress<T>(
  BuildContext context,
  String label,
  Future<T> Function() task,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 20),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    ),
  );
  navigator.push(route);
  try {
    return await task();
  } finally {
    if (navigator.mounted && route.isActive) {
      navigator.removeRoute(route);
    }
  }
}
