import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/app_gate.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/theme_mode_x.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/home_widget/presentation/home_widget_host.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

/// The MaterialApp shell: theme, localization, system-bar styling,
/// tap-to-dismiss-keyboard and the startup gate. Kept apart from `main()` so
/// tests can pump it.
class CoinpathApp extends ConsumerStatefulWidget {
  const CoinpathApp({super.key});

  @override
  ConsumerState<CoinpathApp> createState() => _CoinpathAppState();
}

class _CoinpathAppState extends ConsumerState<CoinpathApp> {
  late final SystemLocaleObserver _localeObserver;

  @override
  void initState() {
    super.initState();
    _localeObserver = SystemLocaleObserver(
      (locales) => ref
          .read(localeControllerProvider.notifier)
          .onSystemLocalesChanged(locales),
    );
    WidgetsBinding.instance.addObserver(_localeObserver);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_localeObserver);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only theme and locale overrides rebuild the shell.
    final themeMode = ref.watch(themeModeProvider);
    final localeOverride = ref.watch(localeOverrideProvider);

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: localeOverride,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: kSupportedLocales,
      localeListResolutionCallback: resolveAppLocaleList,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeMode.material,
      navigatorObservers: [_UnfocusObserver()],
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            statusBarBrightness: dark
                ? Brightness.dark
                : Brightness.light, // iOS
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarDividerColor: Colors.transparent,
            systemNavigationBarIconBrightness: icons,
            systemNavigationBarContrastEnforced: false,
          ),
          // Keeps the home-screen widgets in sync and hears widget taps.
          child: HomeWidgetHost(
            child: GestureDetector(
              // Tap on blank space dismisses the keyboard / focus anywhere in the app.
              excludeFromSemantics: true,
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const AppGate(),
    );
  }
}

/// Flutter hands focus back to the previously focused field when a route is
/// popped (this is why the search box kept re-focusing). Dropping focus when a
/// route is pushed means there is nothing to restore.
class _UnfocusObserver extends NavigatorObserver {
  void _drop() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _drop();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _drop();
}
