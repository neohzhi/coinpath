import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards that keep the Privacy Policy true: it says Coinpath requests no
/// internet access and ships an iOS privacy manifest.
void main() {
  test('release Android builds strip the INTERNET permission', () {
    final release = File(
      'android/app/src/release/AndroidManifest.xml',
    ).readAsStringSync();
    expect(release, contains('android.permission.INTERNET'));
    expect(release, contains('tools:node="remove"'));
    expect(
      File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync()
          .contains('android.permission.INTERNET'),
      isFalse,
    );
  });

  test('iOS ships a privacy manifest registered in the Runner target', () {
    final manifest = File('ios/Runner/PrivacyInfo.xcprivacy');
    expect(manifest.existsSync(), isTrue);
    expect(manifest.readAsStringSync(), contains('NSPrivacyTracking'));
    expect(
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
      contains('PrivacyInfo.xcprivacy in Resources'),
    );
  });
}
