import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/coinpath_app.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/database/drift_ledger_repository.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/capture/data/capture_gateway.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Month names and date order follow the phone's language (see DateText).
  await initializeDateFormatting();
  // Draw behind the system bars (gesture bar / 3-button bar / status bar). Every
  // screen pads its bottom edge via core/utils/insets.dart.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Composition root: the only place that knows which database is used.
  final repository = DriftLedgerRepository(AppDatabase());
  final initialData = await AppBootstrap.load(repository, firstRunSeed: true);
  // Read before the first frame so the right screen (intro or app) is shown at once.
  final consent = ConsentRecord.parse(
    await repository.getSetting(SettingKeys.legalConsent),
  );

  runApp(
    ProviderScope(
      overrides: [
        ledgerRepositoryProvider.overrideWith((ref) {
          ref.onDispose(repository.close);
          return repository;
        }),
        initialAppDataProvider.overrideWithValue(initialData),
        initialConsentProvider.overrideWithValue(consent),
        // Home-screen widgets (Android / iOS). Tests keep the no-op default.
        homeWidgetGatewayProvider.overrideWithValue(
          const PluginHomeWidgetGateway(),
        ),
        captureGatewayProvider.overrideWithValue(const ChannelCaptureGateway()),
      ],
      child: const CoinpathApp(),
    ),
  );
}
