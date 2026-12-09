import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('Android always has home-screen widgets', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(homeWidgetsAvailable, isTrue);
  });

  test('iOS has them only once the WidgetKit extension is in the project', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(homeWidgetsAvailable, kIosWidgetExtensionBuilt);
  });

  test('platforms without widgets report none', () {
    for (final platform in [
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(homeWidgetsAvailable, isFalse, reason: '$platform');
    }
  });

  test(
    'placed widgets are matched on the short class name Android reports',
    () {
      const qualified = 'com.coinpath.app.widget.QuickAddWidgetProvider';
      bool match(String? reported) =>
          PluginHomeWidgetGateway.sameProviderClass(reported, qualified);

      expect(match('.widget.QuickAddWidgetProvider'), isTrue);
      expect(match(qualified), isTrue);
      expect(match('QuickAddWidgetProvider'), isTrue);
      expect(match('.widget.OverviewWidgetProvider'), isFalse);
      expect(match('.widget.AddWidgetProvider'), isFalse);
      expect(match(''), isFalse);
      expect(match(null), isFalse);
    },
  );
}
