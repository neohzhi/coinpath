import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.captureSettingsTitle)),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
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
              padding: const EdgeInsetsDirectional.fromSTEB(4, 24, 4, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.captureAppsHeader,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ),
            AppCard(
              padding: EdgeInsets.zero,
              child: capture.apps.isEmpty
                  ? ListTile(
                      title: Text(l10n.captureNoAppsTitle),
                      subtitle: Text(l10n.captureNoAppsSubtitle),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < capture.apps.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          SwitchListTile(
                            key: ValueKey(capture.apps[i].id),
                            title: Text(capture.apps[i].name),
                            value: capture.apps[i].allowed,
                            onChanged: (on) =>
                                notifier.setAllowed(capture.apps[i].id, on),
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                title: Text(l10n.captureMissingTitle),
                subtitle: Text(l10n.captureMissingSubtitle),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => openCaptureAppDetails(context, ref),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
