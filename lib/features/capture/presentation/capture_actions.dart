import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Turns capture on after the disclosure, then asks for access if needed.
Future<void> turnOnCapture(BuildContext context, WidgetRef ref) async {
  final capture = ref.read(captureProvider.notifier);
  final l10n = context.l10n;
  // Play's prominent disclosure: shown before access is requested, and only
  // an explicit button press counts as consent.
  final agreed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.captureDisclosureTitle),
      content: SingleChildScrollView(child: Text(l10n.captureDisclosureBody)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.captureNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.captureAgree),
        ),
      ],
    ),
  );
  if (agreed != true) return;
  await capture.setEnabled(true);
  if (context.mounted && !ref.read(captureProvider).access) {
    await openCaptureAccess(context, ref);
  }
}

/// Turning capture off deletes the queue and app choices, so ask first when
/// there is something to lose.
Future<void> turnOffCapture(BuildContext context, WidgetRef ref) async {
  final state = ref.read(captureProvider);
  final capture = ref.read(captureProvider.notifier);
  final l10n = context.l10n;
  if (state.pending.isNotEmpty || state.apps.isNotEmpty) {
    final confirmed = await confirmDestructive(
      context,
      title: l10n.captureTurnOffTitle,
      message: l10n.captureTurnOffBody,
      confirmLabel: l10n.captureTurnOff,
    );
    if (!confirmed) return;
  }
  await capture.setEnabled(false);
}

Future<void> openCaptureAccess(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  if (await ref.read(captureProvider.notifier).openAccessSettings()) return;
  showNotice(messenger, l10n.captureNoAccessSettings, kind: NoticeKind.error);
}

Future<void> openCaptureAppDetails(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  if (await ref.read(captureProvider.notifier).openAppDetails()) return;
  showNotice(messenger, l10n.captureNoAppInfo, kind: NoticeKind.error);
}

Future<void> reconnectCapture(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final ok = await ref.read(captureProvider.notifier).reconnect();
  showNotice(
    messenger,
    ok ? l10n.captureReconnected : l10n.captureStillPaused,
    kind: ok ? NoticeKind.success : NoticeKind.info,
  );
}
