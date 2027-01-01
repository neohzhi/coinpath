import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/features/capture/presentation/capture_actions.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The capture switch, the apps it reads and help for missing payments.
class CaptureSettingsView extends ConsumerWidget {
  const CaptureSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capture = ref.watch(captureProvider);
    final notifier = ref.read(captureProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderSide = BorderSide(color: AppColors.cardBorder(isDark));
    final l10n = context.l10n;
    final scrollPad = context.scrollPadding().resolve(
      Directionality.of(context),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.captureSettingsTitle)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              scrollPad.left,
              scrollPad.top,
              scrollPad.right,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: SwitchListTile.adaptive(
                      title: Text(l10n.captureToggleTitle),
                      subtitle: Text(l10n.captureToggleSubtitle),
                      value: capture.enabled,
                      onChanged: (on) => on
                          ? turnOnCapture(context, ref)
                          : turnOffCapture(context, ref),
                    ),
                  ),
                  if (capture.enabled) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        4,
                        24,
                        4,
                        8,
                      ),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.captureAppsHeader,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ),
                    if (capture.apps.isEmpty)
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(l10n.captureNoAppsTitle),
                          subtitle: Text(l10n.captureNoAppsSubtitle),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          if (capture.enabled && capture.apps.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                scrollPad.left,
                0,
                scrollPad.right,
                0,
              ),
              sliver: SliverList.builder(
                itemCount: capture.apps.length,
                itemBuilder: (context, i) {
                  final app = capture.apps[i];
                  final isFirst = i == 0;
                  final isLast = i == capture.apps.length - 1;
                  final radius = BorderRadius.vertical(
                    top: isFirst
                        ? const Radius.circular(AppRadii.md)
                        : Radius.zero,
                    bottom: isLast
                        ? const Radius.circular(AppRadii.md)
                        : Radius.zero,
                  );
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: radius,
                      border: Border(
                        top: isFirst ? borderSide : BorderSide.none,
                        bottom: isLast ? borderSide : BorderSide.none,
                        left: borderSide,
                        right: borderSide,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: radius,
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!isFirst) const Divider(height: 1),
                            SwitchListTile.adaptive(
                              key: ValueKey(app.id),
                              title: Text(app.name),
                              value: app.allowed,
                              onChanged: (on) =>
                                  notifier.setAllowed(app.id, on),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              scrollPad.left,
              capture.enabled ? 12 : 0,
              scrollPad.right,
              scrollPad.bottom,
            ),
            sliver: SliverToBoxAdapter(
              child: capture.enabled
                  ? AppCard(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        title: Text(l10n.captureMissingTitle),
                        subtitle: Text(l10n.captureMissingSubtitle),
                        trailing: const Icon(Icons.open_in_new),
                        onTap: () => openCaptureAppDetails(context, ref),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
