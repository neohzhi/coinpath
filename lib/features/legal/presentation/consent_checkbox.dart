import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/l10n/locale_config.dart';

/// "I agree to the Terms of Service and Privacy Policy" with tappable links.
///
/// Tapping the sentence toggles the box; tapping a link opens that document
/// instead (the link recognizer wins the tap). The whole row is at least 48dp
/// tall. Owns, and disposes, the two link recognizers.
class ConsentCheckbox extends StatefulWidget {
  const ConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;
  final bool enabled;

  @override
  State<ConsentCheckbox> createState() => _ConsentCheckboxState();
}

class _ConsentCheckboxState extends State<ConsentCheckbox> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => widget.onOpenTerms();
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => widget.onOpenPrivacy();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final link = TextStyle(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: theme.colorScheme.primary,
    );

    const termsToken = '\uE000TERMS\uE000';
    const privacyToken = '\uE000PRIVACY\uE000';
    final template = l10n.consentAgreementText(termsToken, privacyToken);
    final tokenPattern = RegExp('($termsToken|$privacyToken)');
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in tokenPattern.allMatches(template)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: template.substring(cursor, match.start)));
      }
      if (match.group(0) == termsToken) {
        spans.add(
          TextSpan(
            text: l10n.aboutTermsOfService,
            style: link,
            recognizer: _terms,
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: l10n.aboutPrivacyPolicy,
            style: link,
            recognizer: _privacy,
          ),
        );
      }
      cursor = match.end;
    }
    if (cursor < template.length) {
      spans.add(TextSpan(text: template.substring(cursor)));
    }

    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.reconsentReadTerms):
              widget.onOpenTerms,
          CustomSemanticsAction(label: l10n.reconsentReadPrivacy):
              widget.onOpenPrivacy,
        },
        child: CheckboxListTile(
          value: widget.value,
          onChanged: widget.enabled
              ? (v) => widget.onChanged(v ?? false)
              : null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text.rich(
            TextSpan(children: spans),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
        ),
      ),
    );
  }
}
