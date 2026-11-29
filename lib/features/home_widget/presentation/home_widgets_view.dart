import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/home_widget/data/home_widget_gateway.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';

/// Settings > Home Screen Widgets: one row per widget (name + one-line
/// explanation) with an Add button (Android). Where the launcher cannot be asked (iOS), a single hint line.
class HomeWidgetsView extends ConsumerStatefulWidget {
  const HomeWidgetsView({super.key});

  @override
  ConsumerState<HomeWidgetsView> createState() => _HomeWidgetsViewState();
}

class _HomeWidgetsViewState extends ConsumerState<HomeWidgetsView> {
  late final Future<bool> _canPin = ref
      .read(homeWidgetGatewayProvider)
      .canRequestPin;

  static IconData _icon(CoinpathWidget w) => switch (w) {
    CoinpathWidget.quickAdd => Icons.flash_on,
    CoinpathWidget.overview => Icons.account_balance_wallet_outlined,
    CoinpathWidget.budgets => Icons.pie_chart_outline,
  };

  Future<void> _add(CoinpathWidget w) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(homeWidgetGatewayProvider).requestPin(w);
    if (!ok && mounted) {
      showNotice(
        messenger,
        'Press and hold your home screen, then choose Widgets.',
        kind: NoticeKind.warning,
      );
    }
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                w.description,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (canPin)
                          Semantics(
                            label: 'Add ${w.title} widget to home screen',
                            button: true,
                            excludeSemantics: true,
                            child: FilledButton.tonal(
                              onPressed: () => _add(w),
                              child: const Text('Add'),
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
