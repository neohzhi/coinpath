import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/consent_checkbox.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Shown once when the Privacy Policy / Terms changed since the user agreed
/// (their stored version is lower than [kLegalPolicyVersion]). Deliberately
/// short: no full intro, just the documents and a fresh agreement.
class ReconsentScreen extends ConsumerStatefulWidget {
  const ReconsentScreen({super.key});

  @override
  ConsumerState<ReconsentScreen> createState() => _ReconsentScreenState();
}

class _ReconsentScreenState extends ConsumerState<ReconsentScreen> {
  bool _agreed = false;
  bool _ageOk = false;
  bool _saving = false;

  Future<void> _accept({required bool showAgeCheck}) async {
    if (!_agreed || (showAgeCheck && !_ageOk) || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _saving = true);
    final ok = await ref
        .read(consentProvider.notifier)
        .accept(ageConfirmed: showAgeCheck ? _ageOk : true);
    if (!mounted) return; // success swaps this screen away in AppGate
    if (!ok) {
      setState(() => _saving = false);
      showNotice(messenger, l10n.reconsentSaveFailed, kind: NoticeKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final l10n = context.l10n;
    final showAgeCheck = !ref.watch(consentProvider).ageConfirmed;
    final canContinue = _agreed && (!showAgeCheck || _ageOk);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final compactFooter =
                constraints.maxHeight < 660 || textScale > 1.2;
            final footer = Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConsentCheckbox(
                    value: _agreed,
                    enabled: !_saving,
                    onChanged: (v) => setState(() => _agreed = v),
                    onOpenTerms: () =>
                        showLegalSheet(context, LegalDocuments.termsOfService),
                    onOpenPrivacy: () =>
                        showLegalSheet(context, LegalDocuments.privacyPolicy),
                  ),
                  if (showAgeCheck)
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
                  const SizedBox(height: 12),
                  PrimaryButton(
                    onPressed: canContinue && !_saving
                        ? () => _accept(showAgeCheck: showAgeCheck)
                        : null,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.reconsentAccept),
                  ),
                ],
              ),
            );
            return Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, bodyConstraints) =>
                        SingleChildScrollView(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            28,
                            24,
                            28,
                            8,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: bodyConstraints.maxHeight > 32
                                  ? bodyConstraints.maxHeight - 32
                                  : 0,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ExcludeSemantics(
                                  child: Container(
                                    width: 96,
                                    height: 96,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: primary.withAlpha(28),
                                    ),
                                    child: Icon(
                                      Icons.policy_outlined,
                                      size: 48,
                                      color: primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    l10n.reconsentTitle,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.reconsentBody,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    height: 1.45,
                                    color: theme.colorScheme.onSurface
                                        .withAlpha(190),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  children: [
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                      ),
                                      onPressed: () => showLegalSheet(
                                        context,
                                        LegalDocuments.termsOfService,
                                      ),
                                      child: Text(l10n.reconsentReadTerms),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                      ),
                                      onPressed: () => showLegalSheet(
                                        context,
                                        LegalDocuments.privacyPolicy,
                                      ),
                                      child: Text(l10n.reconsentReadPrivacy),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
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
    );
  }
}
