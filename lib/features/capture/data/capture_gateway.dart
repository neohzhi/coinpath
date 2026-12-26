import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:coinpath/features/capture/domain/captured_expense.dart';

class CaptureState {
  const CaptureState({
    this.supported = false,
    this.enabled = false,
    this.access = false,
    this.connected = false,
    this.apps = const [],
    this.pending = const [],
  });

  /// Android only: iOS does not let apps read other apps' notifications.
  final bool supported;

  /// The user agreed to the disclosure.
  final bool enabled;

  /// Notification access is granted in system settings.
  final bool access;

  /// The system notification listener service is currently bound and active.
  final bool connected;

  final List<CaptureApp> apps;
  final List<CapturedExpense> pending;
}

abstract class CaptureGateway {
  /// Calls [onChanged] when the platform state changes by itself; null stops it.
  void listen(void Function()? onChanged);
  Future<CaptureState> load();
  Future<void> setEnabled(bool enabled);
  Future<bool> reconnect();
  Future<bool> openAccessSettings();
  Future<bool> openAppDetails();
  Future<void> setAllowed(String appId, bool allowed);
  Future<void> remove(List<String> ids);
  Future<void> clearPending();
  Future<void> clearAll();
}

/// Default for tests and platforms without the feature.
class NoopCaptureGateway implements CaptureGateway {
  const NoopCaptureGateway();

  @override
  Future<CaptureState> load() async => const CaptureState();
  @override
  Future<void> setEnabled(bool enabled) async {}
  @override
  Future<bool> reconnect() async => false;
  @override
  void listen(void Function()? onChanged) {}
  @override
  Future<bool> openAccessSettings() async => false;
  @override
  Future<bool> openAppDetails() async => false;
  @override
  Future<void> setAllowed(String appId, bool allowed) async {}
  @override
  Future<void> remove(List<String> ids) async {}
  @override
  Future<void> clearPending() async {}
  @override
  Future<void> clearAll() async {}
}

/// Talks to CaptureChannel.kt. Failures never reach the ledger.
class ChannelCaptureGateway implements CaptureGateway {
  const ChannelCaptureGateway();

  static const _channel = MethodChannel('com.coinpath.app/capture');

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<T?> _call<T>(String method, [Object? arguments]) async {
    if (!_supported) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } catch (e) {
      debugPrint('Capture $method failed: $e');
      return null;
    }
  }

  @override
  void listen(void Function()? onChanged) {
    if (!_supported) return;
    _channel.setMethodCallHandler(
      onChanged == null
          ? null
          : (call) async {
              if (call.method == 'connected' || call.method == 'changed') {
                onChanged();
              }
            },
    );
  }

  @override
  Future<CaptureState> load() async {
    final snapshot = await _call<Map<Object?, Object?>>('snapshot');
    if (snapshot == null) {
      // Preserve supported status on transient channel errors so Settings does
      // not momentarily hide Expense capture.
      return CaptureState(supported: _supported);
    }
    final status = snapshot['status'] as Map<Object?, Object?>? ?? const {};
    final apps = snapshot['apps'] as List<Object?>? ?? const [];
    final pending = snapshot['pending'] as List<Object?>? ?? const [];
    return CaptureState(
      supported: true,
      enabled: status['enabled'] == true,
      access: status['access'] == true,
      connected: status['connected'] == true,
      apps: [
        for (final a in apps) CaptureApp.fromMap(a! as Map<Object?, Object?>),
      ],
      pending: [
        for (final p in pending.reversed)
          CapturedExpense.fromMap(p! as Map<Object?, Object?>),
      ],
    );
  }

  @override
  Future<void> setEnabled(bool enabled) => _call<void>('setEnabled', enabled);
  @override
  Future<bool> reconnect() async => await _call<bool>('reconnect') ?? false;
  @override
  Future<bool> openAccessSettings() async =>
      await _call<bool>('openAccessSettings') ?? false;
  @override
  Future<bool> openAppDetails() async =>
      await _call<bool>('openAppDetails') ?? false;
  @override
  Future<void> setAllowed(String appId, bool allowed) =>
      _call<void>('setAllowed', {'id': appId, 'allowed': allowed});
  @override
  Future<void> remove(List<String> ids) => _call<void>('remove', ids);
  @override
  Future<void> clearPending() => _call<void>('clearPending');
  @override
  Future<void> clearAll() => _call<void>('clearAll');
}
