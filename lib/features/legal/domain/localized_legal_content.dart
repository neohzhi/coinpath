import 'package:coinpath/features/legal/domain/legal_documents.dart';
import 'package:coinpath/l10n/app_localizations.dart';

/// Builds the localized Privacy Policy shown inside the app.
///
/// The canonical English source in `legal_documents.dart` remains untouched so
/// `tool/generate_legal_docs.py` stays synchronized with the hosted legal
/// documents in `docs/legal/`.
LegalDocument localizedPrivacyPolicy(AppLocalizations l10n) => LegalDocument(
  id: LegalDocuments.privacyPolicy.id,
  title: l10n.privacyTitle,
  summary: l10n.privacySummary,
  sections: [
    LegalSection(
      heading: l10n.privacyS1Heading,
      paragraphs: [l10n.privacyS1P1(kSupportEmail)],
    ),
    LegalSection(
      heading: l10n.privacyS2Heading,
      paragraphs: [l10n.privacyS2P1],
      bullets: [
        l10n.privacyS2B1,
        l10n.privacyS2B2,
        l10n.privacyS2B3,
        l10n.privacyS2B4,
        l10n.privacyS2B5,
      ],
    ),
    LegalSection(
      heading: l10n.privacyS3Heading,
      paragraphs: [l10n.privacyS3P1, l10n.privacyS3P2],
    ),
    LegalSection(
      heading: l10n.privacyS4Heading,
      paragraphs: [l10n.privacyS4P1, l10n.privacyS4P2],
    ),
    LegalSection(
      heading: l10n.privacyS5Heading,
      paragraphs: [l10n.privacyS5P1],
    ),
    LegalSection(
      heading: l10n.privacyS6Heading,
      paragraphs: [l10n.privacyS6P1, l10n.privacyS6P2],
    ),
    LegalSection(
      heading: l10n.privacyS7Heading,
      paragraphs: [l10n.privacyS7P1],
      bullets: [l10n.privacyS7B1, l10n.privacyS7B2, l10n.privacyS7B3],
    ),
    LegalSection(
      heading: l10n.privacyS8Heading,
      paragraphs: [l10n.privacyS8P1(kSupportEmail)],
    ),
    LegalSection(
      heading: l10n.privacyS9Heading,
      paragraphs: [l10n.privacyS9P1],
    ),
    LegalSection(
      heading: l10n.privacyS10Heading,
      paragraphs: [l10n.privacyS10P1],
    ),
    LegalSection(
      heading: l10n.privacyS11Heading,
      paragraphs: [l10n.privacyS11P1],
    ),
    LegalSection(
      heading: l10n.privacyS12Heading,
      paragraphs: [l10n.privacyS12P1(kSupportEmail)],
    ),
  ],
);

/// Builds the localized Terms of Service shown inside the app.
LegalDocument localizedTermsOfService(AppLocalizations l10n) => LegalDocument(
  id: LegalDocuments.termsOfService.id,
  title: l10n.termsTitle,
  summary: l10n.termsSummary,
  sections: [
    LegalSection(heading: l10n.termsS1Heading, paragraphs: [l10n.termsS1P1]),
    LegalSection(heading: l10n.termsS2Heading, paragraphs: [l10n.termsS2P1]),
    LegalSection(heading: l10n.termsS3Heading, paragraphs: [l10n.termsS3P1]),
    LegalSection(heading: l10n.termsS4Heading, paragraphs: [l10n.termsS4P1]),
    LegalSection(
      heading: l10n.termsS5Heading,
      paragraphs: [l10n.termsS5P1, l10n.termsS5P2],
    ),
    LegalSection(heading: l10n.termsS6Heading, paragraphs: [l10n.termsS6P1]),
    LegalSection(heading: l10n.termsS7Heading, paragraphs: [l10n.termsS7P1]),
    LegalSection(heading: l10n.termsS8Heading, paragraphs: [l10n.termsS8P1]),
    LegalSection(heading: l10n.termsS9Heading, paragraphs: [l10n.termsS9P1]),
    LegalSection(heading: l10n.termsS10Heading, paragraphs: [l10n.termsS10P1]),
    LegalSection(heading: l10n.termsS11Heading, paragraphs: [l10n.termsS11P1]),
    LegalSection(heading: l10n.termsS12Heading, paragraphs: [l10n.termsS12P1]),
    LegalSection(heading: l10n.termsS13Heading, paragraphs: [l10n.termsS13P1]),
    LegalSection(
      heading: l10n.termsS14Heading,
      paragraphs: [l10n.termsS14P1, l10n.termsS14P2],
    ),
    LegalSection(heading: l10n.termsS15Heading, paragraphs: [l10n.termsS15P1]),
    LegalSection(
      heading: l10n.termsS16Heading,
      paragraphs: [l10n.termsS16P1(kSupportEmail)],
    ),
  ],
);

/// Resolves the localized copy for [document] based on its `id`.
LegalDocument localizedLegalDocument(
  LegalDocument document,
  AppLocalizations l10n,
) => switch (document.id) {
  'privacy' => localizedPrivacyPolicy(l10n),
  'terms' => localizedTermsOfService(l10n),
  _ => document,
};
