import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/domain/widget_action.dart';
import 'package:coinpath/features/home_widget/domain/widget_snapshot.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// The Swift widgets and the Dart app name the same things separately: the
/// App Group, the widget kinds, the `coinpath://` links and the snapshot JSON.
/// A drift on either side shows an empty or dead widget with no error, so this
/// checks them against each other. When one of these tests fails, change the
/// Dart and the Swift together.
void main() {
  setUpAll(() async => initializeDateFormatting());

  const appId = 'com.coinpath.app';
  const extensionId = '$appId.CoinpathWidgets';
  const group = 'group.$appId';

  final swift = File('ios/CoinpathWidgets/CoinpathWidgets.swift')
      .readAsStringSync();
  final project = File('ios/Runner.xcodeproj/project.pbxproj')
      .readAsStringSync();

  test('the extension bundle id is the app id plus the extension name', () {
    final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);')
        .allMatches(project)
        .map((m) => m.group(1)!)
        .toSet();
    expect(ids, containsAll([appId, extensionId]));
  });

  test('the App Group is the same in Dart, Swift and both entitlements', () {
    expect(PluginHomeWidgetGateway.appGroupId, group);

    final inSwift = RegExp(r'private let appGroupId = "([^"]+)"')
        .firstMatch(swift);
    expect(inSwift, isNotNull, reason: 'appGroupId not found in the Swift');
    expect(inSwift!.group(1), group);

    for (final path in [
      'ios/Runner/Runner.entitlements',
      'ios/CoinpathWidgets/CoinpathWidgets.entitlements',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('<string>$group</string>'),
        reason: path,
      );
    }
  });

  test('Dart refreshes the widget kinds the Swift widgets declare', () {
    final swiftKinds = RegExp(r'StaticConfiguration\(kind: "(\w+)"')
        .allMatches(swift)
        .map((m) => m.group(1)!)
        .toSet();

    expect(swiftKinds, isNotEmpty, reason: 'no widget kinds in the Swift');
    expect({for (final w in CoinpathWidget.values) w.iosKind}, swiftKinds);
  });

  test('every link the Swift widgets open is understood by the app', () {
    final urls = RegExp(r'"(coinpath://[^"]+)"')
        .allMatches(swift)
        .map((m) => m.group(1)!)
        .toSet();

    expect(urls.length, greaterThanOrEqualTo(6), reason: 'links not found');
    final actions = <Type>{};
    for (final url in urls) {
      final action = WidgetAction.parse(Uri.parse(url));
      expect(action, isNotNull, reason: '$url is ignored by the app');
      actions.add(action.runtimeType);
    }
    expect(
      actions,
      containsAll([AddTransactionAction, OpenTemplatesAction, OpenTabAction]),
    );
  });

  test('Swift links append homeWidget query item for home_widget 0.11.0', () {
    expect(swift, contains('URLQueryItem(name: "homeWidget", value: nil)'));
  });

  test(
    'Swift widgets guard renderingMode and widgetAccentable for iOS 16+',
    () {
      expect(swift, contains('#available(iOS 16.0, *)'));
      expect(swift, contains(r'@Environment(\.widgetRenderingMode)'));
      expect(swift, contains('mode == .accented'));
      expect(swift, contains('.widgetAccentable('));
    },
  );

  test('Swift widgets use privacySensitive, dedicated systemMedium layout, and static QuickAddProvider', () {
    expect(swift, contains('.privacySensitive()'));
    expect(swift, contains('else if family == .systemMedium'));
    expect(swift, contains('struct QuickAddProvider: TimelineProvider'));
    expect(swift, contains('policy: .never'));
    expect(
      swift,
      contains(
        'StaticConfiguration(kind: "CoinpathQuickAdd", provider: QuickAddProvider())',
      ),
    );
  });

  test(
    'Swift timeline uses Gregorian calendar math and day-based DST advance',
    () {
      expect(swift, contains('Calendar(identifier: .gregorian)'));
      expect(
        swift,
        contains('date(byAdding: .day, value: 1, to: startOfToday)'),
      );
      expect(
        swift,
        isNot(
          contains(
            'Calendar.current.startOfDay(for: now).addingTimeInterval(86_400 + 60)',
          ),
        ),
      );
    },
  );

  test('Android and iOS budgets widgets allow uncapped pct text above 100 while clamping bar fill', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/coinpath/app/widget/BudgetsWidgetProvider.kt',
    ).readAsStringSync();
    expect(kotlin, isNot(contains('b.optInt("pct", 0).coerceIn(0, 100)')));
    expect(kotlin, contains('maxOf(0, b.optInt("pct", 0))'));
    expect(kotlin, contains('val barPct = entry.pct.coerceIn(0, 100)'));

    expect(
      swift,
      isNot(contains('let pct = stale ? 0 : min(max(b.pct, 0), 100)')),
    );
    expect(swift, contains('let pct = stale ? 0 : max(b.pct, 0)'));
    expect(swift, contains('progressBar(p, color, min(pct, 100),'));
  });

  test('the iOS flag matches whether the extension is in the project', () {
    expect(
      kIosWidgetExtensionBuilt,
      project.contains(
        'CoinpathWidgetsExtension.appex in Embed Foundation Extensions',
      ),
    );
  });

  test('the snapshot JSON has what the Swift decoder reads', () {
    // The Swift sample payload is the shape its decoder was written against.
    // Anything in it that Dart does not write, or writes as another type, makes
    // the widget fall back to "Open Coinpath to load your data". (Extra keys
    // written by Dart are fine: the decoder ignores them.)
    final sample = RegExp(
      r'static let sample: Snap = \{\s*let json = """(.*?)"""',
      dotAll: true,
    ).firstMatch(swift);
    expect(sample, isNotNull, reason: 'Snap.sample not found in the Swift');
    final swiftJson = jsonDecode(sample!.group(1)!) as Map<String, dynamic>;

    final dartJson = jsonDecode(
      WidgetSnapshotBuilder.build(_data(), now: DateTime(2026, 11, 18, 10)),
    ) as Map<String, dynamic>;

    expect(swiftJson['v'], WidgetSnapshotBuilder.schemaVersion);
    _expectSameShape(swiftJson, dartJson, r'$');
    // Guard the guard: the sample data must produce the optional parts too.
    expect(dartJson['budgets'], isNotEmpty);
    expect(dartJson.containsKey('template'), isFalse);
    expect(swiftJson.containsKey('template'), isFalse);
    expect(dartJson['locale'], isA<String>());
    expect(dartJson['labels'], isA<Map<Object?, Object?>>());
  });

  test(
    'iOS widget extension ships Localizable.xcstrings for all 5 locales',
    () {
      const locales = ['en', 'ms', 'ta', 'zh-Hans', 'zh-Hant'];

      final knownRegionsBlock = RegExp(
        r'knownRegions = \(([^)]+)\);',
        dotAll: true,
      ).firstMatch(project);
      expect(knownRegionsBlock, isNotNull);
      for (final loc in locales) {
        expect(knownRegionsBlock!.group(1), contains(loc), reason: loc);
      }

      expect(
        project,
        contains('Localizable.xcstrings in Resources'),
        reason: 'CoinpathWidgetsExtension Resources must include Localizable.xcstrings',
      );

      final widgetPlist = File('ios/CoinpathWidgets/Info.plist')
          .readAsStringSync();
      expect(widgetPlist, contains('CFBundleLocalizations'));
      for (final loc in locales) {
        expect(widgetPlist, contains('<string>$loc</string>'), reason: loc);
      }

      final catalogFile = File('ios/CoinpathWidgets/Localizable.xcstrings');
      expect(catalogFile.existsSync(), isTrue);
      final catalog = jsonDecode(catalogFile.readAsStringSync()) as Map;
      expect(catalog['sourceLanguage'], 'en');
      final strings = catalog['strings'] as Map<String, dynamic>;
      expect(strings, isNotEmpty);
      for (final entry in strings.entries) {
        final locs =
            (entry.value as Map)['localizations'] as Map<String, dynamic>;
        for (final loc in locales) {
          final value = ((locs[loc] as Map?)?['stringUnit'] as Map?)?['value'];
          expect(
            value,
            isA<String>(),
            reason: 'Missing $loc for "${entry.key}"',
          );
          expect(
            (value as String).trim(),
            isNotEmpty,
            reason: 'Empty $loc for "${entry.key}"',
          );
        }
      }
    },
  );
}

/// Every non-null value in [swift] must exist in [dart] with a compatible type.
void _expectSameShape(Object? swift, Object? dart, String path) {
  if (swift == null) return; // the Swift sample leaves it out (e.g. nextBill)
  expect(
    dart,
    isNotNull,
    reason: '$path is read by the Swift but not written by Dart',
  );
  if (swift is Map) {
    expect(dart, isA<Map<Object?, Object?>>(), reason: path);
    final d = dart as Map;
    for (final e in swift.entries) {
      _expectSameShape(e.value, d[e.key], '$path.${e.key}');
    }
  } else if (swift is List) {
    expect(dart, isA<List<Object?>>(), reason: path);
    final d = dart as List;
    if (swift.isNotEmpty) {
      expect(d, isNotEmpty, reason: '$path is empty in the Dart sample data');
      _expectSameShape(swift.first, d.first, '$path[0]');
    }
  } else if (swift is bool) {
    expect(dart, isA<bool>(), reason: path);
  } else if (swift is int) {
    expect(dart, isA<int>(), reason: '$path: the Swift decodes an Int');
  } else if (swift is String) {
    expect(dart, isA<String>(), reason: path);
  }
}

/// Small data set with a budget, a bill due soon and a loggable template, so
/// the optional parts of the snapshot are written too.
AppData _data() => AppData(
  accounts: [
    const Account(
      id: 'a1',
      name: 'a1',
      type: AccountType.bank,
      balance: 1000,
      colorValue: 0,
      iconCode: 0,
      isExcludedFromTotal: false,
    ),
  ],
  categories: [
    const Category(id: 'c1', name: 'c1', iconCode: 0, colorValue: 0),
  ],
  currency: 'MYR',
  currencySymbol: 'RM',
  isPrivacyMode: false,
  transactions: [],
  budgets: [
    Budget(
      id: 'b1',
      name: 'Food',
      limitAmount: 100,
      categoryIds: const [],
      createdAt: DateTime(2026, 1, 1),
      rolloverEnabled: false,
    ),
  ],
  subscriptions: [
    const Subscription(
      id: 's1',
      name: 'Netflix',
      amount: 55,
      cycle: BillingCycle.monthly,
      billingDay: 20,
      categoryId: 'c1',
      accountId: 'a1',
      isActive: true,
    ),
  ],
  templates: [
    const TransactionTemplate(
      id: 't1',
      name: 'Coffee',
      title: 'Coffee',
      amount: 5,
      type: TransactionType.expense,
      accountId: 'a1',
      categoryId: 'c1',
    ),
  ],
);
