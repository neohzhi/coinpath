import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/main_scaffold.dart';
import 'package:coinpath/features/legal/presentation/reconsent_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';

/// Startup router. The consent record is already loaded before the first frame
/// (see `main()`), so this decides synchronously: first-time users get the
/// intro, users with outdated consent get the re-consent screen, everyone else
/// goes straight to the app. Swapping `home` (instead of pushing a route) also
/// means Back can never return to onboarding.
class AppGate extends ConsumerWidget {
  const AppGate({super.key, this.mainBuilder});

  /// Replaces the main screen in tests.
  final WidgetBuilder? mainBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentProvider);
    if (consent.needsOnboarding) return const OnboardingScreen();
    if (consent.needsReconsent) return const ReconsentScreen();
    return mainBuilder?.call(context) ?? const MainScaffold();
  }
}
