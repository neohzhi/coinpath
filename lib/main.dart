import 'dart:async';
import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/coinpath_app.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/database/drift_ledger_repository.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/capture/data/capture_gateway.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

class _BootstrapResult {
  const _BootstrapResult(
    this.repository,
    this.initialData,
    this.consent,
    this.localeOverride,
  );

  final DriftLedgerRepository repository;
  final AppData initialData;
  final ConsentRecord consent;
  final Locale? localeOverride;
}

Future<_BootstrapResult> _bootstrap() async {
  final repository = DriftLedgerRepository(AppDatabase());
  try {
    final initialData = await AppBootstrap.load(repository, firstRunSeed: true);
    final consent = ConsentRecord.parse(
      await repository.getSetting(SettingKeys.legalConsent),
    );
    final localeOverride = await LocaleController.loadStoredOverride(
      repository,
    );
    return _BootstrapResult(repository, initialData, consent, localeOverride);
  } catch (_) {
    try {
      await repository.close();
    } catch (_) {}
    rethrow;
  }
}

Widget _buildApp(_BootstrapResult result) {
  return ProviderScope(
    overrides: [
      ledgerRepositoryProvider.overrideWith((ref) {
        ref.onDispose(result.repository.close);
        return result.repository;
      }),
      initialAppDataProvider.overrideWithValue(result.initialData),
      initialConsentProvider.overrideWithValue(result.consent),
      initialLocaleOverrideProvider.overrideWithValue(result.localeOverride),
      // Home-screen widgets (Android / iOS). Tests keep the no-op default.
      homeWidgetGatewayProvider.overrideWithValue(
        const PluginHomeWidgetGateway(),
      ),
      captureGatewayProvider.overrideWithValue(const ChannelCaptureGateway()),
    ],
    child: const CoinpathApp(),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Month names and date order follow the phone's language (see DateText).
  await initializeDateFormatting();
  // Draw behind the system bars (gesture bar / 3-button bar / status bar). Every
  // screen pads its bottom edge via core/utils/insets.dart.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));

  try {
    final result = await _bootstrap();
    runApp(_buildApp(result));
    unawaited(FileShareService.cleanupStaleExports());
  } catch (e, st) {
    developer.log(
      'Coinpath: startup bootstrap failed: $e',
      name: 'coinpath',
      stackTrace: st,
    );
    runApp(const _BootstrapRecoveryApp());
  }
}

class _BootstrapRecoveryApp extends StatefulWidget {
  const _BootstrapRecoveryApp();

  @override
  State<_BootstrapRecoveryApp> createState() => _BootstrapRecoveryAppState();
}

class _BootstrapRecoveryAppState extends State<_BootstrapRecoveryApp> {
  bool _retrying = false;
  bool _failedAgain = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() {
      _retrying = true;
      _failedAgain = false;
    });
    try {
      final result = await _bootstrap();
      runApp(_buildApp(result));
      unawaited(FileShareService.cleanupStaleExports());
    } catch (e, st) {
      developer.log(
        'Coinpath: startup retry failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      if (mounted) {
        setState(() {
          _retrying = false;
          _failedAgain = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: kSupportedLocales,
      localeListResolutionCallback: resolveAppLocaleList,
      home: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storage_rounded, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          l10n.bootstrapErrorTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _failedAgain
                              ? l10n.bootstrapErrorBodyRetry
                              : l10n.bootstrapErrorBody,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _retrying ? null : _retry,
                          icon: _retrying
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded),
                          label: Text(
                            _retrying
                                ? l10n.bootstrapRetrying
                                : l10n.bootstrapRetry,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
