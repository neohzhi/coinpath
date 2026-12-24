import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/consent_checkbox.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/legal/state/consent_state.dart';
import 'package:coinpath/core/widgets/primary_button.dart';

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
  bool _saving = false;

  Future<void> _accept() async {
    if (!_agreed || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final ok = await ref.read(consentProvider.notifier).accept();
    if (!mounted) return; // success swaps this screen away in AppGate
    if (!ok) {
      setState(() => _saving = false);
      showNotice(
        messenger,
        'Could not save your choice. Please try again.',
        kind: NoticeKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 8),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight > 32
                          ? constraints.maxHeight - 32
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
                            'We’ve updated our terms',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Please review the updated Terms of Service and Privacy Policy to keep using Coinpath. '
                          'The records on your device are not affected.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.45,
                            color: theme.colorScheme.onSurface.withAlpha(190),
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
                              child: const Text('Read Terms of Service'),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                              onPressed: () => showLegalSheet(
                                context,
                                LegalDocuments.privacyPolicy,
                              ),
                              child: const Text('Read Privacy Policy'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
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
                  const SizedBox(height: 12),
                  PrimaryButton(
                    onPressed: _agreed && !_saving ? _accept : null,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Accept and continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
