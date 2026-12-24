import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/domain/widget_action.dart';

/// The platform bridge. A no-op by default (tests, unsupported platforms);
/// `main()` overrides it with [PluginHomeWidgetGateway], the same
/// composition-root pattern as `ledgerRepositoryProvider`.
final homeWidgetGatewayProvider = Provider<HomeWidgetGateway>(
  (ref) => const NoopHomeWidgetGateway(),
);

/// A widget tap that has been received but not yet carried out.
class PendingWidgetAction {
  const PendingWidgetAction(this.action, this.receivedAt);
  final WidgetAction action;
  final DateTime receivedAt;

  /// A tap that waited longer than this (for example behind the onboarding
  /// screen) is dropped instead of being carried out later, out of the blue.
  /// Logging a template is a write, so it must never fire "by surprise".
  static const Duration maxAge = Duration(seconds: 10);

  bool isFresh(DateTime now) => now.difference(receivedAt) <= maxAge;
}

/// Hand-off between the layer that hears about widget taps (works before the
/// first screen exists, e.g. a cold start) and `MainScaffold` (which can
/// navigate once it is on screen).
class PendingWidgetActionNotifier extends Notifier<PendingWidgetAction?> {
  @override
  PendingWidgetAction? build() => null;

  void post(WidgetAction action, {DateTime? now}) {
    state = PendingWidgetAction(action, now ?? DateTime.now());
  }

  /// Returns the pending action (if still fresh) and clears it.
  WidgetAction? take({DateTime? now}) {
    final pending = state;
    if (pending == null) return null;
    state = null;
    return pending.isFresh(now ?? DateTime.now()) ? pending.action : null;
  }
}

final pendingWidgetActionProvider =
    NotifierProvider<PendingWidgetActionNotifier, PendingWidgetAction?>(
      PendingWidgetActionNotifier.new,
    );
