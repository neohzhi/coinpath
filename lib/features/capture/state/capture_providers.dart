import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/features/capture/data/capture_gateway.dart';

/// No-op by default; `main()` overrides it with [ChannelCaptureGateway].
final captureGatewayProvider = Provider<CaptureGateway>(
  (ref) => const NoopCaptureGateway(),
);

final captureProvider = NotifierProvider<CaptureNotifier, CaptureState>(
  CaptureNotifier.new,
);

class CaptureNotifier extends Notifier<CaptureState> {
  CaptureGateway get _gateway => ref.read(captureGatewayProvider);

  @override
  CaptureState build() {
    // Payments arrive, and access changes, while the app is in the background.
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(lifecycle.dispose);
    unawaited(Future.microtask(refresh));
    return const CaptureState();
  }

  Future<void> refresh() async {
    final next = await _gateway.load();
    if (ref.mounted) state = next;
  }

  Future<void> _apply(Future<void> Function() change) async {
    await change();
    await refresh();
  }

  Future<void> setEnabled(bool enabled) =>
      _apply(() => _gateway.setEnabled(enabled));

  Future<bool> openAccessSettings() => _gateway.openAccessSettings();

  Future<void> setAllowed(String appId, bool allowed) =>
      _apply(() => _gateway.setAllowed(appId, allowed));

  Future<void> remove(List<String> ids) => _apply(() => _gateway.remove(ids));

  Future<void> clearPending() => _apply(_gateway.clearPending);
}
