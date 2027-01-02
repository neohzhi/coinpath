import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

/// Dedicated display-language screen styled with Coinpath's native cards,
/// dividers, and `Theme.of(context)` tokens. Completely decoupled from the
/// user's chosen currency. No country flags or hardcoded colors.
class LanguageSettingsPage extends ConsumerWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final localeState = ref.watch(localeControllerProvider);
    final localeController = ref.read(localeControllerProvider.notifier);
    final money = ref.watch(moneyProvider);
    final today = ref.watch(todayProvider);

    final systemEndonym = nativeEndonymFor(localeState.systemResolvedLocale);
    final resolvedTag = localeState.resolvedLocale.toLanguageTag();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.languageSettingsTitle)),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          _LanguagePreviewCard(
            title: l10n.languagePreviewTitle,
            dateLabel: l10n.languagePreviewDateLabel,
            formattedDate: DateText.longDate(today, locale: resolvedTag),
            amountLabel: l10n.languagePreviewAmountLabel,
            formattedAmount: money.format(1234.56, hideInPrivacy: false),
            currencyBadge: '${money.code} · ${money.symbol}',
            independenceNote: l10n.languageCurrencyIndependenceNote(
              money.code,
              money.symbol,
            ),
          ),
          const SizedBox(height: 24),

          _SectionHeader(title: l10n.languageSectionAutomatic),
          AppCard(
            padding: EdgeInsets.zero,
            child: _LanguageOptionTile(
              leading: _BadgeIcon(
                selected: localeState.isSystemDefault,
                child: Icon(
                  theme.platform == TargetPlatform.iOS
                      ? Icons.phone_iphone_outlined
                      : Icons.phone_android_outlined,
                  size: 20,
                  color: localeState.isSystemDefault
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                ),
              ),
              title: l10n.languageSystemDefault,
              subtitle: l10n.languageSystemDefaultSubtitle(systemEndonym),
              selected: localeState.isSystemDefault,
              semanticLabel: '${l10n.languageSystemDefault}, $systemEndonym',
              onTap: () => localeController.setLocale(null),
            ),
          ),
          const SizedBox(height: 24),

          _SectionHeader(title: l10n.languageSectionLanguages),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < kLocaleOptions.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  Builder(
                    builder: (context) {
                      final option = kLocaleOptions[i];
                      final isSelected =
                          !localeState.isSystemDefault &&
                          localeState.overrideLocale == option.locale;
                      final localizedSub = localizedLanguageName(
                        option.locale,
                        l10n,
                      );
                      final spoken =
                          option.endonym.toLowerCase() ==
                              localizedSub.toLowerCase()
                          ? option.endonym
                          : '${option.endonym}, $localizedSub';
                      return _LanguageOptionTile(
                        leading: _BadgeIcon(
                          selected: isSelected,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option.shortCode,
                              maxLines: 1,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        title: option.endonym,
                        subtitle: localizedSub,
                        selected: isSelected,
                        semanticLabel: spoken,
                        onTap: () => localeController.setLocale(option.locale),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
      ),
    );
  }
}

class _LanguagePreviewCard extends StatelessWidget {
  const _LanguagePreviewCard({
    required this.title,
    required this.dateLabel,
    required this.formattedDate,
    required this.amountLabel,
    required this.formattedAmount,
    required this.currencyBadge,
    required this.independenceNote,
  });

  final String title;
  final String dateLabel;
  final String formattedDate;
  final String amountLabel;
  final String formattedAmount;
  final String currencyBadge;
  final String independenceNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.color;

    return AppCard(
      padding: const EdgeInsetsDirectional.all(18),
      borderColor: cs.primary.withAlpha(65),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currencyBadge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedDate,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    amountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedAmount,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.info_outline, size: 16, color: muted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  independenceNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: AlignmentDirectional.center,
      decoration: BoxDecoration(
        color: selected ? cs.primary : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.color;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? cs.primary.withAlpha(20) : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: selected ? cs.primary : cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? cs.primary : cs.outline,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
