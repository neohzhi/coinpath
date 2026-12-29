import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

String _localizedLegalTitle(LegalDocument doc, AppLocalizations l10n) =>
    switch (doc.id) {
      'privacy' => l10n.aboutPrivacyPolicy,
      'terms' => l10n.aboutTermsOfService,
      _ => doc.title,
    };

/// Full-screen Privacy Policy / Terms of Service (used from Settings).
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_localizedLegalTitle(document, context.l10n))),
      body: LegalDocumentView(
        document: document,
        padding: context.scrollPadding(top: 8),
      ),
    );
  }
}

/// Opens [document] as a modal sheet. Nothing underneath is rebuilt or
/// popped, so onboarding keeps its page and checkbox state.
Future<void> showLegalSheet(BuildContext context, LegalDocument document) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, controller) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: LegalDocumentView(
            document: document,
            controller: controller,
            showTitle: true,
            padding: EdgeInsetsDirectional.fromSTEB(
              20,
              0,
              20,
              ctx.sheetBottomPadding(24),
            ),
            onClose: () => Navigator.pop(ctx),
          ),
        ),
      ),
    ),
  );
}

/// The readable body shared by the screen and the sheet.
class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({
    super.key,
    required this.document,
    required this.padding,
    this.controller,
    this.showTitle = false,
    this.onClose,
  });

  final LegalDocument document;
  final EdgeInsetsGeometry padding;
  final ScrollController? controller;
  final bool showTitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface.withAlpha(210);
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.55,
      color: textColor,
    );

    return ListView(
      controller: controller,
      padding: padding,
      children: [
        if (showTitle)
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    _localizedLegalTitle(document, context.l10n),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.actionClose,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        Text(
          context.l10n.legalMeta(
            DateText.longDate(
              kLegalLastUpdatedDate,
              locale: context.activeLanguageTag,
            ),
            kLegalPolicyVersion,
          ),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(170),
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Text(
            document.summary,
            style: bodyStyle?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        for (final section in document.sections) ...[
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              section.heading,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (final p in section.paragraphs) ...[
            const SizedBox(height: 8),
            SelectableText(p, style: bodyStyle),
          ],
          for (final b in section.bullets)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 8, start: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 1, end: 10),
                    child: Text('•', style: bodyStyle),
                  ),
                  Expanded(child: SelectableText(b, style: bodyStyle)),
                ],
              ),
            ),
        ],
        const SizedBox(height: 28),
        const _ContactCard(),
      ],
    );
  }
}

/// Encodes [params] as a mailto query. `Uri.encodeComponent` keeps spaces as %20
/// (the `queryParameters` encoder emits `+`, which mail apps show literally).
String _encodeQuery(Map<String, String> params) => params.entries
    .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
    .join('&');

/// Builds the support `mailto:` URI, keeping subject and diagnostic labels in
/// English for triage while localizing the prompt the user writes under.
@visibleForTesting
Uri buildSupportMailtoUri({
  required String version,
  required String os,
  required String prompt,
}) => Uri(
  scheme: 'mailto',
  path: kSupportEmail,
  query: _encodeQuery({
    'subject': 'Coinpath - Privacy / Data Request',
    'body':
        'App Version: $version\n'
        'Policy version: $kLegalPolicyVersion\n'
        'Device OS: $os\n\n'
        '$prompt\n',
  }),
);

class _ContactCard extends StatefulWidget {
  const _ContactCard();

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  bool _sending = false;

  /// Opens the user's mail app with a pre-filled message. Nothing is sent until
  /// the user sends it themselves; the body holds only the app version, OS name
  /// and policy version. If no mail app can handle it, the address is shown with
  /// a one-tap copy action instead.
  Future<void> _sendEmail(BuildContext context) async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _sending = true);
    try {
      final os = kIsWeb ? 'web' : defaultTargetPlatform.name;
      var version = 'unknown';
      try {
        final info = await PackageInfo.fromPlatform();
        version = '${info.version}+${info.buildNumber}';
      } catch (_) {
        // Version is a nicety for the report; never block sending on it.
      }
      final uri = buildSupportMailtoUri(
        version: version,
        os: os,
        prompt: l10n.legalEmailBodyPrompt,
      );

      var launched = false;
      try {
        launched = await launchUrl(uri);
      } catch (_) {
        launched = false;
      }
      if (launched) return;

      showNotice(
        messenger,
        l10n.legalNoEmailApp(kSupportEmail),
        kind: NoticeKind.warning,
        actionLabel: l10n.actionCopy,
        onAction: () => _copy(messenger, l10n.legalEmailCopied),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _copy(ScaffoldMessengerState messenger, String copiedMsg) async {
    await Clipboard.setData(const ClipboardData(text: kSupportEmail));
    showNotice(messenger, copiedMsg, kind: NoticeKind.success);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mail_outline_rounded,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.legalContactTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const SelectableText(kSupportEmail),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sending ? null : () => _sendEmail(context),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(l10n.legalSendEmail),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () =>
                  _copy(ScaffoldMessenger.of(context), l10n.legalEmailCopied),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.legalCopyEmail),
            ),
          ),
        ],
      ),
    );
  }
}
