import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';

/// More Features > Home Screen Widgets: one row per widget with its state (Add,
/// confirming, Added). Where the launcher cannot be asked, a single hint line.
class HomeWidgetsView extends ConsumerStatefulWidget {
  const HomeWidgetsView({super.key});

  /// Backstop for launchers whose confirmation prompt never backgrounds the
  /// app, so no resume event arrives to settle the request.
  @visibleForTesting
  static Duration giveUpAfter = const Duration(seconds: 30);

  @override
  ConsumerState<HomeWidgetsView> createState() => _HomeWidgetsViewState();
}

class _HomeWidgetsViewState extends ConsumerState<HomeWidgetsView>
    with WidgetsBindingObserver {
  late final Future<bool> _canPin = ref
      .read(homeWidgetGatewayProvider)
      .canRequestPin;

  /// Unknown (`null`) until the launcher answers, and again if it cannot say.
  Set<CoinpathWidget>? _placed;
  final Set<CoinpathWidget> _awaiting = {};
  final Map<CoinpathWidget, Timer> _giveUp = {};

  static IconData _icon(CoinpathWidget w) => switch (w) {
    CoinpathWidget.quickAdd => Icons.flash_on,
    CoinpathWidget.overview => Icons.account_balance_wallet_outlined,
    CoinpathWidget.budgets => Icons.pie_chart_outline,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshPlaced());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final t in _giveUp.values) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_settleAfterResume());
  }

  Future<void> _refreshPlaced() async {
    final placed = await ref.read(homeWidgetGatewayProvider).placedWidgets();
    if (mounted) setState(() => _placed = placed);
  }

  /// Launchers can report a freshly added widget a moment late, so a request
  /// that still looks unplaced is checked once more before it is settled.
  Future<void> _settleAfterResume() async {
    await _refreshPlaced();
    if (_awaiting.isEmpty) return;
    if (_awaiting.any((w) => !(_placed?.contains(w) ?? false))) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      await _refreshPlaced();
    }
    if (!mounted) return;
    for (final w in _awaiting.toList()) {
      _settle(w);
    }
  }

  void _settle(CoinpathWidget w) {
    _giveUp.remove(w)?.cancel();
    if (mounted) setState(() => _awaiting.remove(w));
  }

  Future<void> _add(CoinpathWidget w) async {
    if (_awaiting.contains(w)) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _awaiting.add(w));

    final asked = await ref.read(homeWidgetGatewayProvider).requestPin(w);
    if (!mounted) return;

    if (!asked) {
      _settle(w);
      showNotice(
        messenger,
        'Press and hold your home screen, then choose Widgets.',
        kind: NoticeKind.warning,
      );
      return;
    }

    // A declined prompt is a deliberate choice, so it gets no message.
    _giveUp[w]?.cancel();
    _giveUp[w] = Timer(HomeWidgetsView.giveUpAfter, () async {
      await _refreshPlaced();
      _settle(w);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Home Screen Widgets')),
      body: FutureBuilder<bool>(
        future: _canPin,
        builder: (context, snap) {
          final canPin = snap.data ?? false;
          return ListView(
            padding: context.scrollPadding(),
            children: [
              for (final w in CoinpathWidget.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_icon(w), color: AppColors.primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            w.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (_placed?.contains(w) ?? false)
                          Semantics(
                            label: '${w.title} widget is on your home screen',
                            excludeSemantics: true,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                const Text('Added'),
                              ],
                            ),
                          )
                        else if (canPin)
                          Semantics(
                            container: true,
                            label: _awaiting.contains(w)
                                ? 'Confirming ${w.title} widget'
                                : 'Add ${w.title} widget to home screen',
                            button: true,
                            enabled: !_awaiting.contains(w),
                            excludeSemantics: true,
                            onTap: _awaiting.contains(w) ? null : () => _add(w),
                            child: FilledButton.tonal(
                              onPressed: _awaiting.contains(w)
                                  ? null
                                  : () => _add(w),
                              child: _awaiting.contains(w)
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Add'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (!canPin && snap.connectionState == ConnectionState.done)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    defaultTargetPlatform == TargetPlatform.iOS
                        ? 'Press and hold your home screen, tap +, then search Coinpath.'
                        : 'Press and hold your home screen, then choose Widgets.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
