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
    final gateway = _gateway..listen(() => unawaited(refresh()));
    ref.onDispose(() {
      lifecycle.dispose();
      gateway.listen(null);
    });
    unawaited(Future.microtask(refresh));
    return const CaptureState();
  }

  int _latestLoad = 0;

  Future<void> refresh() async {
    final load = ++_latestLoad;
    final next = await _gateway.load();
    // A slower, older load must not overwrite a newer one.
    if (!ref.mounted || load != _latestLoad) return;
    // A failed read keeps the last good state on screen.
    if (next.failed && state.loaded && !state.failed) return;
    state = next;
  }

  Future<void> _apply(Future<void> Function() change) async {
    await change();
    await refresh();
  }

  Future<void> setEnabled(bool enabled) =>
      _apply(() => _gateway.setEnabled(enabled));

  Future<bool>? _reconnectInFlight;

  Future<bool> reconnect() => _reconnectInFlight ??= _runReconnect();

  Future<bool> _runReconnect() async {
    try {
      final connected = await _gateway.reconnect();
      await refresh();
      return connected || state.connected;
    } finally {
      _reconnectInFlight = null;
    }
  }

  Future<bool> openAccessSettings() => _gateway.openAccessSettings();

  Future<bool> openAppDetails() => _gateway.openAppDetails();

  Future<void> setAllowed(String appId, bool allowed) =>
      _apply(() => _gateway.setAllowed(appId, allowed));

  Future<String?> resolve(
    List<String> ids, {
    String? appId,
    bool allowed = true,
  }) async {
    final token = await _gateway.resolve(ids, appId: appId, allowed: allowed);
    await refresh();
    return token;
  }

  Future<void> restore(String? token) async {
    if (token != null) await _apply(() => _gateway.restore(token));
  }

  Future<void> clearPending() => _apply(_gateway.clearPending);

  Future<void> clearAll() => _apply(_gateway.clearAll);
}
