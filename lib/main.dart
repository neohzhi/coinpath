import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/coinpath_app.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/services/file_share_service.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/app_logo.dart';
import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/database/drift_ledger_repository.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/capture/data/capture_gateway.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/features/legal/licenses_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

const _dateLocales = <String>['en_US', 'en', 'ms', 'ta', 'zh_CN', 'zh_TW'];

Future<void> _initSupportedDateFormatting() async {
  final locales = <String>{..._dateLocales};
  final device = intlLocaleTag(PlatformDispatcher.instance.locale.toString());
  if (device.isNotEmpty) locales.add(device);
  await Future.wait([
    for (final loc in locales) initializeDateFormatting(loc).catchError((_) {}),
  ]);
}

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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerBundledFontLicenses();
  // Draw behind the system bars (gesture bar / 3-button bar / status bar). Every
  // screen pads its bottom edge via core/utils/insets.dart.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  runApp(const _CoinpathBootstrapHost());
}

class _CoinpathBootstrapHost extends StatefulWidget {
  const _CoinpathBootstrapHost();

  @override
  State<_CoinpathBootstrapHost> createState() => _CoinpathBootstrapHostState();
}

class _CoinpathBootstrapHostState extends State<_CoinpathBootstrapHost> {
  _BootstrapResult? _result;
  bool _failed = false;
  bool _retrying = false;
  bool _failedAgain = false;

  @override
  void initState() {
    super.initState();
    unawaited(_runStartup(isRetry: false));
  }

  Future<void> _runStartup({required bool isRetry}) async {
    if (isRetry) {
      if (_retrying) return;
      setState(() {
        _retrying = true;
        _failedAgain = false;
      });
    }
    try {
      final dateInitFuture = _initSupportedDateFormatting();
      final bootstrapFuture = _bootstrap();
      final results = await Future.wait<Object?>([
        dateInitFuture,
        bootstrapFuture,
      ]);
      final result = results[1]! as _BootstrapResult;
      if (!mounted) {
        await result.repository.close();
        return;
      }
      setState(() {
        _result = result;
        _failed = false;
        _retrying = false;
      });
      unawaited(FileShareService.cleanupStaleExports());
    } catch (e, st) {
      developer.log(
        isRetry
            ? 'Coinpath: startup retry failed: $e'
            : 'Coinpath: startup bootstrap failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      if (mounted) {
        setState(() {
          _failed = true;
          _retrying = false;
          _failedAgain = isRetry;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result != null) return _buildApp(result);
    if (_failed) {
      return _BootstrapRecoveryView(
        retrying: _retrying,
        failedAgain: _failedAgain,
        onRetry: () => _runStartup(isRetry: true),
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: const Scaffold(body: Center(child: AppLogo(size: 72))),
    );
  }
}

class _BootstrapRecoveryView extends StatelessWidget {
  const _BootstrapRecoveryView({
    required this.retrying,
    required this.failedAgain,
    required this.onRetry,
  });

  final bool retrying;
  final bool failedAgain;
  final VoidCallback onRetry;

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
                          failedAgain
                              ? l10n.bootstrapErrorBodyRetry
                              : l10n.bootstrapErrorBody,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: retrying ? null : onRetry,
                          icon: retrying
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded),
                          label: Text(
                            retrying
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
