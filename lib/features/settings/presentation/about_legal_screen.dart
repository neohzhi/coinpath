import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/features/legal/presentation/legal_document_screen.dart';
import 'package:coinpath/features/onboarding/presentation/onboarding_screen.dart';

/// The legal documents and the intro replay, kept off the main Settings screen
/// so that one stays short: Settings shows a single "About & Legal" row.
class AboutLegalScreen extends StatelessWidget {
  const AboutLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About & Legal')),
      body: ListView(
        padding: context.scrollPadding(),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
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
                  title: const Text('Terms of Service'),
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
                  title: const Text('Replay Intro'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.pushPage<void>(
                    const OnboardingScreen(replay: true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
