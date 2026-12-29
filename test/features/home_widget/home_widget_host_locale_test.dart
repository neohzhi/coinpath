import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/presentation/home_widget_host.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/l10n/locale_controller.dart';

import '../../support/in_memory_ledger_repository.dart';

class _RecordingGateway implements HomeWidgetGateway {
  final List<String> published = [];

  @override
  Future<void> init() async {}

  @override
  Future<bool> publish(String snapshotJson) async {
    published.add(snapshotJson);
    return true;
  }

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

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets(
    'HomeWidgetHost republishes snapshot when locale changes without data changes',
    (tester) async {
      final gateway = _RecordingGateway();
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(
            InMemoryLedgerRepository(),
          ),
          initialAppDataProvider.overrideWithValue(AppData()),
          initialLocaleOverrideProvider.overrideWithValue(const Locale('en')),
          homeWidgetGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HomeWidgetHost(
            debounce: Duration(milliseconds: 20),
            child: SizedBox.shrink(),
          ),
        ),
      );
      await tester.pump();
      expect(gateway.published, hasLength(1));
      expect((jsonDecode(gateway.published.first) as Map)['locale'], 'en');

      await container
          .read(localeControllerProvider.notifier)
          .setLocale(const Locale('ms'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(gateway.published, hasLength(2));
      final second = jsonDecode(gateway.published.last) as Map;
      expect(second['locale'], 'ms');
      expect((second['labels'] as Map)['templates'], 'Templat');
    },
  );
}
