import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/core/utils/date_text.dart';

import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_previews.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/consent_checkbox.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// First-run intro (3 slides) with the explicit consent gate on the last one.
///
/// [replay] is used from Settings > Replay Intro: consent is not asked again,
/// the last slide shows what was agreed and the button simply closes the screen.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Slide {
  const _Slide({
    required this.icon,
    required this.title,
    required this.body,
    this.points = const [],
    this.preview,
    this.previewLabel,
  });

  final IconData icon;

  /// Sample screen shown instead of the big icon (slides 1 and 2).
  final Widget? preview;
  final String? previewLabel;
  final String title;
  final String body;
  final List<String> points;
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _lastPage = 2;

  final _controller = PageController();
  int _page = 0;
  bool _agreed = false;
  bool _ageOk = false;
  bool _saving = false;

  static List<_Slide> _slidesFor(AppLocalizations l10n) => <_Slide>[
    _Slide(
      icon: Icons.account_balance_wallet_rounded,
      preview: const DashboardPreview(),
      previewLabel: l10n.onboardingSlide1PreviewLabel,
      title: l10n.onboardingSlide1Title,
      body: l10n.onboardingSlide1Body,
    ),
    _Slide(
      icon: Icons.bolt_rounded,
      preview: const QuickEntryPreview(),
      previewLabel: l10n.onboardingSlide2PreviewLabel,
      title: l10n.onboardingSlide2Title,
      body: l10n.onboardingSlide2Body,
    ),
    _Slide(
      icon: Icons.lock_rounded,
      title: l10n.onboardingSlide3Title,
      body: l10n.onboardingSlide3Body,
      points: [
        l10n.onboardingSlide3Point1,
        l10n.onboardingSlide3Point2,
        l10n.onboardingSlide3Point3,
        l10n.onboardingSlide3Point4,
      ],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goTo(int page) async {
    if (!_controller.hasClients) return;
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      await _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(page);
    }
  }

  Future<void> _onPrimary() async {
    if (_page < _lastPage) {
      await _goTo(_page + 1);
      return;
    }
    if (widget.replay) {
      Navigator.of(context).pop();
      return;
    }
    if (!_agreed || !_ageOk || _saving) return;

    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _saving = true);
    final ok = await ref
        .read(consentProvider.notifier)
        .accept(ageConfirmed: _ageOk);
    if (!mounted) return; // success: AppGate has already replaced this screen
    if (!ok) {
      setState(() => _saving = false);
      showNotice(messenger, l10n.reconsentSaveFailed, kind: NoticeKind.error);
    }
  }

  void _openTerms() => showLegalSheet(context, LegalDocuments.termsOfService);
  void _openPrivacy() => showLegalSheet(context, LegalDocuments.privacyPolicy);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final slides = _slidesFor(l10n);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final isLast = _page == _lastPage;
    final consent = ref.watch(consentProvider);
    final canProceed =
        !_saving && (!isLast || widget.replay || (_agreed && _ageOk));
    final label = !isLast
        ? l10n.onboardingNext
        : (widget.replay ? l10n.onboardingDone : l10n.onboardingGetStarted);

    return PopScope(
      // On page 1 Back leaves (replay) or exits the app (first run); on later
      // pages it goes to the previous slide. It can never skip the consent.
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final footer = Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PageDots(
                      count: slides.length,
                      index: _page,
                      animate: animate,
                    ),
                    const SizedBox(height: 16),
                    if (isLast) ...[
                      if (widget.replay)
                        _ReplayConsentInfo(
                          consent: consent,
                          onTerms: _openTerms,
                          onPrivacy: _openPrivacy,
                        )
                      else ...[
                        ConsentCheckbox(
                          value: _agreed,
                          enabled: !_saving,
                          onChanged: (v) => setState(() => _agreed = v),
                          onOpenTerms: _openTerms,
                          onOpenPrivacy: _openPrivacy,
                        ),
                        CheckboxListTile(
                          value: _ageOk,
                          onChanged: _saving
                              ? null
                              : (v) => setState(() => _ageOk = v ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(
                            l10n.consentAgeConfirm,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],
                    PrimaryButton(
                      onPressed: canProceed ? _onPrimary : null,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(label),
                    ),
                    if (isLast && !widget.replay && !(_agreed && _ageOk))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.onboardingTickToContinue,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withAlpha(170),
                          ),
                        ),
                      ),
                  ],
                ),
              );
              final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
              final compactFooter =
                  constraints.maxHeight < 660 || (isLast && textScale > 1.2);
              return Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: AnimatedOpacity(
                          opacity: isLast ? 0 : 1,
                          duration: animate
                              ? const Duration(milliseconds: 180)
                              : Duration.zero,
                          child: IgnorePointer(
                            ignoring: isLast,
                            child: ExcludeSemantics(
                              excluding: isLast,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: isLast
                                    ? null
                                    : () => _goTo(_lastPage),
                                child: Text(l10n.onboardingSkip),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [
                        for (var i = 0; i < slides.length; i++)
                          _SlidePage(
                            slide: slides[i],
                            showLegalLinks: i == _lastPage && !widget.replay,
                            onOpenTerms: _openTerms,
                            onOpenPrivacy: _openPrivacy,
                          ),
                      ],
                    ),
                  ),
                  if (compactFooter)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * 0.55,
                      ),
                      child: SingleChildScrollView(child: footer),
                    )
                  else
                    footer,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One slide. Scrolls instead of clipping when text is large or the screen is short.
class _SlidePage extends StatelessWidget {
  const _SlidePage({
    required this.slide,
    this.showLegalLinks = false,
    this.onOpenTerms,
    this.onOpenPrivacy,
  });

  final _Slide slide;
  final bool showLegalLinks;
  final VoidCallback? onOpenTerms;
  final VoidCallback? onOpenPrivacy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withAlpha(190);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - 16),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (slide.preview != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OnboardingPreview(
                      label:
                          slide.previewLabel ??
                          context.l10n.onboardingSampleScreen,
                      child: slide.preview!,
                    ),
                  )
                else
                  ExcludeSemantics(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primary.withAlpha(28),
                      ),
                      child: Icon(slide.icon, size: 56, color: primary),
                    ),
                  ),
                const SizedBox(height: 28),
                Semantics(
                  header: true,
                  child: Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.45,
                    color: muted,
                  ),
                ),
                if (slide.points.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        for (final p in slide.points)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    p,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (showLegalLinks) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onOpenTerms,
                        child: Text(context.l10n.aboutTermsOfService),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onOpenPrivacy,
                        child: Text(context.l10n.aboutPrivacyPolicy),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.index,
    required this.animate,
  });

  final int count;
  final int index;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: context.l10n.onboardingPageOf(index + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: animate
                    ? const Duration(milliseconds: 220)
                    : Duration.zero,
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == index ? primary : primary.withAlpha(70),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Replay mode: shows what was agreed instead of asking again.
class _ReplayConsentInfo extends StatelessWidget {
  const _ReplayConsentInfo({
    required this.consent,
    required this.onTerms,
    required this.onPrivacy,
  });

  final ConsentRecord consent;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final at = consent.acceptedAt;
    final agreedText = at == null
        ? l10n.onboardingReplayAgreed
        : l10n.onboardingReplayAgreedOn(
            DateText.date(at.toLocal(), locale: context.activeLanguageTag),
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.verified_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                agreedText,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onTerms,
              child: Text(l10n.aboutTermsOfService),
            ),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onPrivacy,
              child: Text(l10n.aboutPrivacyPolicy),
            ),
          ],
        ),
      ],
    );
  }
}
