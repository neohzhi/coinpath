import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Whether this build contains the iOS WidgetKit extension.
///
/// The `CoinpathWidgetsExtension` target (sources in `ios/CoinpathWidgets/`) is part
/// of the Xcode project, so iOS has widgets to update and to offer in Settings. Set
/// this back to false only if the extension is removed from the project.
const bool kIosWidgetExtensionBuilt = true;

/// True where this build has home-screen widgets: Android always, iOS once
/// [kIosWidgetExtensionBuilt] is true. Settings lists the widgets, and the
/// gateway does any work, only then.
bool get homeWidgetsAvailable =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        (defaultTargetPlatform == TargetPlatform.iOS &&
            kIosWidgetExtensionBuilt));

/// The three widgets Coinpath offers. `androidProvider` is the fully qualified
/// class name of the Kotlin `AppWidgetProvider`; `iosKind` must equal the
/// `kind` string of the matching WidgetKit widget.
enum CoinpathWidget {
  quickAdd(
    title: 'Quick Add',
    androidProvider: 'com.coinpath.app.widget.QuickAddWidgetProvider',
    iosKind: 'CoinpathQuickAdd',
  ),
  overview(
    title: 'Overview',
    androidProvider: 'com.coinpath.app.widget.OverviewWidgetProvider',
    iosKind: 'CoinpathOverview',
  ),
  budgets(
    title: 'Budgets',
    androidProvider: 'com.coinpath.app.widget.BudgetsWidgetProvider',
    iosKind: 'CoinpathBudgets',
  );

  const CoinpathWidget({
    required this.title,
    required this.androidProvider,
    required this.iosKind,
  });

  final String title;
  final String androidProvider;
  final String iosKind;
}

/// What the app needs from the platform's home-screen widget system.
abstract class HomeWidgetGateway {
  /// One-time setup. Never throws.
  Future<void> init();

  /// Stores [snapshotJson] where the native widgets read it, then asks every
  /// Coinpath widget to redraw. Never throws.
  Future<void> publish(String snapshotJson);

  /// Links opened by tapping a widget while the app is running.
  Stream<Uri?> get clicks;

  /// The link that cold-started the app, if it was started from a widget.
  Future<Uri?> initialLaunchUri();

  /// Whether the launcher can be asked to add a widget (Android 8+ launchers).
  Future<bool> get canRequestPin;

  /// Asks the launcher to add [widget]. `false` when it could not be asked.
  Future<bool> requestPin(CoinpathWidget widget);

  /// The widgets that have at least one instance on a home screen, or `null`
  /// when the launcher cannot say. Display only: an unknown answer must never
  /// be read as "none placed".
  Future<Set<CoinpathWidget>?> placedWidgets();
}

/// Default. Does nothing, so tests and platforms without widgets are unaffected.
class NoopHomeWidgetGateway implements HomeWidgetGateway {
  const NoopHomeWidgetGateway();

  @override
  Future<void> init() async {}

  @override
  Future<void> publish(String snapshotJson) async {}

  @override
  Stream<Uri?> get clicks => const Stream<Uri?>.empty();

  @override
  Future<Uri?> initialLaunchUri() async => null;

  @override
  Future<bool> get canRequestPin async => false;

  @override
  Future<bool> requestPin(CoinpathWidget widget) async => false;

  @override
  Future<Set<CoinpathWidget>?> placedWidgets() async => null;
}

/// Real implementation on top of the `home_widget` plugin (Android + iOS).
///
/// Every call is wrapped: a missing widget, an unsupported launcher or a
/// platform hiccup must never crash the finance app, and widgets are a
/// convenience, not a source of truth.
class PluginHomeWidgetGateway implements HomeWidgetGateway {
  const PluginHomeWidgetGateway();

  /// Key the native side reads. Bump the suffix when the JSON shape changes.
  static const String snapshotKey = 'coinpath_widget_snapshot_v1';

  /// iOS App Group shared by the app and the widget extension. Create the same
  /// group in Xcode for BOTH targets (see ios/CoinpathWidgets/README.md).
  static const String appGroupId = 'group.com.coinpath.app';

  static bool get _supported => homeWidgetsAvailable;

  @override
  Future<void> init() async {
    if (!_supported) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
    } catch (e, st) {
      debugPrint('HomeWidget init failed: $e\n$st');
    }
  }

  @override
  Future<void> publish(String snapshotJson) async {
    if (!_supported) return;
    try {
      final existing = await HomeWidget.getWidgetData<String>(snapshotKey);
      if (existing == snapshotJson) return;
      await HomeWidget.saveWidgetData<String>(snapshotKey, snapshotJson);
      for (final w in CoinpathWidget.values) {
        if (w == CoinpathWidget.quickAdd) continue; // static widget
        await HomeWidget.updateWidget(
          qualifiedAndroidName: w.androidProvider,
          iOSName: w.iosKind,
        );
      }
    } catch (e, st) {
      debugPrint('HomeWidget publish failed: $e\n$st');
    }
  }

  @override
  Stream<Uri?> get clicks {
    if (!_supported) return const Stream<Uri?>.empty();
    // A stream error (e.g. no native handler) must not become an unhandled
    // exception: drop it.
    return HomeWidget.widgetClicked.handleError((Object e) {
      debugPrint('HomeWidget click stream error: $e');
    });
  }

  @override
  Future<Uri?> initialLaunchUri() async {
    if (!_supported) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> get canRequestPin async {
    if (!_supported || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      return (await HomeWidget.isRequestPinWidgetSupported()) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPin(CoinpathWidget widget) async {
    if (!await canRequestPin) return false;
    try {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: widget.androidProvider,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Set<CoinpathWidget>?> placedWidgets() async {
    if (!_supported) return null;
    try {
      final installed = await HomeWidget.getInstalledWidgets();
      return {
        for (final w in CoinpathWidget.values)
          if (installed.any(
            (i) => switch (defaultTargetPlatform) {
              TargetPlatform.iOS => i.iOSKind == w.iosKind,
              _ => sameProviderClass(i.androidClassName, w.androidProvider),
            },
          ))
            w,
      };
    } catch (e, st) {
      debugPrint('HomeWidget placedWidgets failed: $e\n$st');
      return null;
    }
  }

  /// Android reports a provider as `ComponentName.shortClassName`: relative to
  /// the app's package and starting with a dot (`.widget.QuickAddWidgetProvider`)
  /// when the class lives inside it, otherwise the full name.
  @visibleForTesting
  static bool sameProviderClass(String? reported, String qualified) {
    if (reported == null || reported.isEmpty) return false;
    if (reported == qualified) return true;
    final suffix = reported.startsWith('.') ? reported : '.$reported';
    return qualified.endsWith(suffix);
  }
}
