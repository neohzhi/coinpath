import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards that keep the Privacy Policy true: it says Coinpath requests no
/// internet access and ships an iOS privacy manifest.
void main() {
  test('release Android builds strip the INTERNET permission', () {
    final release = File('android/app/src/release/AndroidManifest.xml')
        .readAsStringSync();
    expect(release, contains('android.permission.INTERNET'));
    expect(release, contains('tools:node="remove"'));
    expect(
      File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync()
          .contains('android.permission.INTERNET'),
      isFalse,
    );
  });

  test('iOS ships privacy manifests with UserDefaults 1C8F.1', () {
    final manifest = File('ios/Runner/PrivacyInfo.xcprivacy');
    expect(manifest.existsSync(), isTrue);
    final runnerText = manifest.readAsStringSync();
    expect(runnerText, contains('NSPrivacyTracking'));
    expect(runnerText, contains('CA92.1'));
    expect(runnerText, contains('1C8F.1'));
    expect(
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
      contains('PrivacyInfo.xcprivacy in Resources'),
    );

    final widgetManifest = File('ios/CoinpathWidgets/PrivacyInfo.xcprivacy');
    expect(widgetManifest.existsSync(), isTrue);
    final widgetText = widgetManifest.readAsStringSync();
    expect(widgetText, contains('NSPrivacyTracking'));
    expect(widgetText, contains('1C8F.1'));
    final pbxproj = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    expect(
      pbxproj,
      matches(
        RegExp(
          r'9CC441E3498C772DEBC42B3D /\* Resources \*/ = \{[^}]*5C0DE1A22F1A4B7C00C1B2C3 /\* PrivacyInfo\.xcprivacy in Resources \*/',
          dotAll: true,
        ),
      ),
    );
  });
}
