import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/licenses_screen.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The legal documents and the intro replay, kept off the main Settings screen
/// so that one stays short: Settings shows a single "About & Legal" row.
class AboutLegalScreen extends StatelessWidget {
  const AboutLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutLegalTitle)),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.aboutPrivacyPolicy),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage<void>(
                    const LegalDocumentScreen(
                      document: LegalDocuments.privacyPolicy,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.aboutTermsOfService),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage<void>(
                    const LegalDocumentScreen(
                      document: LegalDocuments.termsOfService,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.slideshow_outlined),
                  title: Text(l10n.aboutReplayIntro),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage<void>(
                    const OnboardingScreen(replay: true),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code_rounded),
                  title: Text(l10n.aboutOpenSourceLicenses),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage<void>(const LicensesScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
