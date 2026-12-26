import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards for the Android backup policy. The Privacy Policy says the phone's
/// own backup may keep a copy of the ledger, so backup is declared on purpose
/// (not left to defaults), and the one thing that should not travel to a new
/// phone, the regenerated home-screen widget snapshot, stays out.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final widgetPrefs = RegExp(
    r'<exclude\s+domain="sharedpref"\s+path="HomeWidgetPreferences\.xml"\s*/>',
  );

  test(
    'the manifest states its backup policy and points at both rule files',
    () {
      expect(manifest, contains('android:allowBackup="true"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
      expect(
        manifest,
        contains('android:fullBackupContent="@xml/backup_rules"'),
      );
    },
  );

  test('Android 12+ rules keep the widget snapshot out of both transfers', () {
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    final cloudMatch = RegExp(
      r'<cloud-backup([^>]*)>(.*?)</cloud-backup>',
      dotAll: true,
    ).firstMatch(rules)!;
    final cloudAttrs = cloudMatch.group(1)!;
    final cloud = cloudMatch.group(2)!;
    final transfer = RegExp(
      r'<device-transfer>(.*?)</device-transfer>',
      dotAll: true,
    ).firstMatch(rules)!.group(1)!;

    expect(
      cloudAttrs,
      contains('disableIfNoEncryptionCapabilities="true"'),
    );
    expect(widgetPrefs.hasMatch(cloud), isTrue);
    expect(widgetPrefs.hasMatch(transfer), isTrue);
  });

  test('Android 11 and lower rules keep the widget snapshot out', () {
    final rules = File('android/app/src/main/res/xml/backup_rules.xml')
        .readAsStringSync();

    expect(widgetPrefs.hasMatch(rules), isTrue);
  });
}
