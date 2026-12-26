import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/theme/app_colors.dart';

/// What a bottom notice is telling the user. Each kind has its own icon and
/// accent colour, so the meaning never relies on colour alone.
enum NoticeKind { info, success, warning, error }

/// Shows the app's floating bottom notice (a restyled snackbar) and replaces any
/// notice already on screen.
///
/// Pass a messenger captured *before* an `await` or navigation, so the notice
/// still appears after the screen that triggered it is gone. Give [actionLabel]
/// and [onAction] for a one-tap follow-up such as "Undo".
void showNotice(
  ScaffoldMessengerState messenger,
  String message, {
  NoticeKind kind = NoticeKind.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool showCloseIcon = false,
}) {
  if (!messenger.mounted) return;
  final (icon, accent) = switch (kind) {
    NoticeKind.info => (Icons.info_rounded, AppColors.transferDark),
    NoticeKind.success => (Icons.check_circle_rounded, AppColors.incomeDark),
    NoticeKind.warning => (Icons.warning_amber_rounded, AppColors.warningDark),
    NoticeKind.error => (Icons.error_rounded, AppColors.expenseDark),
  };

  // A snackbar with an action stays up by default. Ours times out, except for
  // screen reader users, who need time to reach the action.
  final persist =
      actionLabel != null &&
      MediaQuery.accessibleNavigationOf(messenger.context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration:
            duration ??
            (actionLabel != null || kind == NoticeKind.error
                ? const Duration(seconds: 6)
                : const Duration(seconds: 4)),
        persist: persist,
        showCloseIcon: showCloseIcon || persist,
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        content: Row(
          children: [
            ExcludeSemantics(child: Icon(icon, color: accent, size: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
}
