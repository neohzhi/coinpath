import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/app_gate.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/theme_mode_x.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/home_widget/presentation/home_widget_host.dart';

/// The MaterialApp shell: theme, system-bar styling, tap-to-dismiss-keyboard
/// and the startup gate. Kept apart from `main()` so tests can pump it.
class CoinpathApp extends ConsumerWidget {
  const CoinpathApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only the theme choice: the app shell no longer rebuilds on every data change.
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Coinpath',
      debugShowCheckedModeBanner: false,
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
