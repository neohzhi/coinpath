import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/domain/widget_action.dart';
import 'package:coinpath/features/home_widget/domain/widget_snapshot.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

/// Sits above the whole app (see `coinpath_app.dart`) and does two things:
///
///  1. **Keeps the widgets current.** Every change of [AppData] (add, edit,
///     delete, restore, privacy toggle, currency...) rebuilds the snapshot; it
///     is pushed only when its content really changed, and at most once per
///     [debounce] so a bulk import is one update, not hundreds.
///  2. **Hears widget taps** (warm and cold start) and hands them to
///     [pendingWidgetActionProvider]. It never navigates or writes data itself.
class HomeWidgetHost extends ConsumerStatefulWidget {
  const HomeWidgetHost({
    super.key,
    required this.child,
    this.debounce = const Duration(milliseconds: 500),
  });

  final Widget child;
  final Duration debounce;

  @override
  ConsumerState<HomeWidgetHost> createState() => _HomeWidgetHostState();
}

class _HomeWidgetHostState extends ConsumerState<HomeWidgetHost>
    with WidgetsBindingObserver {
  Timer? _timer;
  StreamSubscription<Uri?>? _clicks;
  String? _lastPublished;
  bool _ready = false;
  bool _publishing = false;
  bool _publishQueued = false;

  String? _lastLink;
  DateTime? _lastLinkAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final gateway = ref.read(homeWidgetGatewayProvider);

    _clicks = gateway.clicks.listen(_onLink, onError: (Object _) {});
    unawaited(_start(gateway));
  }

  Future<void> _start(HomeWidgetGateway gateway) async {
    await gateway.init();
    if (!mounted) return;
    _ready = true;
    // Read the tap that started the app FIRST. Publishing refreshes three
    // widgets over the platform channel; a tap must not wait for that (it has
    // only PendingWidgetAction.maxAge to be picked up by the main screen).
    final initial = await gateway.initialLaunchUri();
    if (mounted) _onLink(initial);
    await _publish();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _clicks?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back after hours/days: a new month or day changes what the
    // widgets should say even though no data changed.
    if (state == AppLifecycleState.resumed) _schedule();
  }

  void _schedule() {
    if (!_ready) return;
    _timer?.cancel();
    _timer = Timer(widget.debounce, () {
      if (mounted) unawaited(_publish());
    });
  }

  Future<void> _publish() async {
    if (_publishing) {
      _publishQueued = true;
      return;
    }
    _publishing = true;
    try {
      do {
        _publishQueued = false;
        if (!mounted) return;
        final locale = ref.read(resolvedLocaleProvider);
        final json = WidgetSnapshotBuilder.build(
          ref.read(appControllerProvider),
          locale: locale,
          l10n: lookupSafeAppLocalizations(locale),
        );
        if (json == _lastPublished) continue;
        final ok = await ref.read(homeWidgetGatewayProvider).publish(json);
        if (ok) {
          _lastPublished = json;
        }
      } while (_publishQueued && mounted);
    } finally {
      _publishing = false;
    }
  }

  void _onLink(Uri? uri) {
    final action = WidgetAction.parse(uri);
    if (action == null) return;

    // The same link can arrive twice (cold-start query + click stream) and a
    // double tap must not log a template twice.
    final now = DateTime.now();
    final key = uri.toString();
    if (key == _lastLink &&
        _lastLinkAt != null &&
        now.difference(_lastLinkAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastLink = key;
    _lastLinkAt = now;

    ref.read(pendingWidgetActionProvider.notifier).post(action, now: now);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      appControllerProvider.select(
        (d) => (
          d.accounts,
          d.transactions,
          d.budgets,
          d.subscriptions,
          d.currency,
          d.currencySymbol,
          d.isPrivacyMode,
          d.themeMode,
        ),
      ),
      (_, _) => _schedule(),
    );
    ref.listen(resolvedLocaleProvider, (_, _) => _schedule());
    ref.listen(todayProvider, (_, _) => _schedule());
    return widget.child;
  }
}
