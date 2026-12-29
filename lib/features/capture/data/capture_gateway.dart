import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:coinpath/features/capture/domain/captured_expense.dart';

class CaptureState {
  const CaptureState({
    this.loaded = false,
    this.failed = false,
    this.supported = false,
    this.enabled = false,
    this.access = false,
    this.connected = false,
    this.apps = const [],
    this.pending = const [],
  });

  /// False until the first answer from the platform.
  final bool loaded;

  /// The platform could not be read, so the other fields are not to be trusted.
  final bool failed;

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

  /// Removes [ids] from the queue and, when [appId] is given, switches that app
  /// on or off, in one step. Returns a token for [restore], or null on failure.
  Future<String?> resolve(List<String> ids, {String? appId, bool allowed});

  /// Puts back what a [resolve] changed, unless capture was cleared since.
  Future<void> restore(String token);
  Future<void> clearPending();
  Future<void> clearAll();
}

/// Default for tests and platforms without the feature.
class NoopCaptureGateway implements CaptureGateway {
  const NoopCaptureGateway();

  @override
  Future<CaptureState> load() async => const CaptureState(loaded: true);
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
  Future<String?> resolve(
    List<String> ids, {
    String? appId,
    bool allowed = true,
  }) async => null;
  @override
  Future<void> restore(String token) async {}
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
      return CaptureState(
        loaded: true,
        failed: _supported,
        supported: _supported,
      );
    }
    final status = snapshot['status'] as Map<Object?, Object?>? ?? const {};
    final apps = snapshot['apps'] as List<Object?>? ?? const [];
    final pending = snapshot['pending'] as List<Object?>? ?? const [];
    return CaptureState(
      loaded: true,
      supported: true,
      enabled: status['enabled'] == true,
      access: status['access'] == true,
      connected: status['connected'] == true,
      apps: _parse(apps, CaptureApp.fromMap),
      pending: _parse(pending.reversed, CapturedExpense.fromMap),
    );
  }

  /// One malformed entry must not hide all the others.
  static List<T> _parse<T>(
    Iterable<Object?> raw,
    T Function(Map<Object?, Object?>) fromMap,
  ) {
    final parsed = <T>[];
    for (final entry in raw) {
      try {
        parsed.add(fromMap(entry! as Map<Object?, Object?>));
      } catch (e) {
        debugPrint('Capture entry skipped: ${e.runtimeType}');
      }
    }
    return parsed;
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
  Future<String?> resolve(
    List<String> ids, {
    String? appId,
    bool allowed = true,
  }) => _call<String>('resolve', {
    'ids': ids,
    'appId': appId,
    'allowed': allowed,
  });
  @override
  Future<void> restore(String token) => _call<void>('restore', token);
  @override
  Future<void> clearPending() => _call<void>('clearPending');
  @override
  Future<void> clearAll() => _call<void>('clearAll');
}
