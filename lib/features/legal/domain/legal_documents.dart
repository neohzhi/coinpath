/// Legal text shown in the app (onboarding, Settings > About & Legal).
///
/// GENERATED from one source together with the hosted Markdown copies, so the
/// in-app text and the public policy URL always say the same thing. If you edit
/// the wording, also raise [kLegalPolicyVersion] so existing users are asked to
/// agree again.
library;

/// Raise this whenever the Privacy Policy or Terms change in a meaningful way.
/// Users whose stored consent is older see the re-consent screen once.
const int kLegalPolicyVersion = 1;

final DateTime kLegalLastUpdatedDate = DateTime(2026, 12, 30);
const String kSupportEmail = 'neohkaizhi.dev@gmail.com';

class LegalSection {
  const LegalSection({
    required this.heading,
    this.paragraphs = const [],
    this.bullets = const [],
  });

  final String heading;
  final List<String> paragraphs;
  final List<String> bullets;
}

class LegalDocument {
  const LegalDocument({
    required this.id,
    required this.title,
    required this.summary,
    required this.sections,
  });

  final String id;
  final String title;
  final String summary;
  final List<LegalSection> sections;
}

class LegalDocuments {
  LegalDocuments._();

  static const privacyPolicy = LegalDocument(
    id: 'privacy',
    title: 'Privacy Policy',
    summary: 'Coinpath is a personal finance tracker that works entirely on your device. It is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). We do not run servers for it, we do not collect your data, and there are no accounts, ads or analytics.',
    sections: [
      LegalSection(
        heading: 'Who we are',
        paragraphs: [
          'Coinpath is developed and maintained by an individual developer based in Malaysia (“we”, “us”, “our”). You can reach us at neohkaizhi.dev@gmail.com.',
        ],
      ),
      LegalSection(
        heading: 'What Coinpath stores',
        paragraphs: [
          'Everything you enter stays in a database inside the app’s private storage on your device. This includes:',
        ],
        bullets: [
          'Accounts, balances, transactions, categories, tags, people and places you attach to transactions, and notes.',
          'Budgets, savings goals, subscriptions and bills, loans and debts, bill splits, assets and quick-add templates.',
          'Your preferences: currency, theme and Privacy Mode.',
          'Payments captured from notifications, if you turn that on: amount, currency, merchant, app name and time, plus the names of apps that send payment notifications.',
          'A record that you accepted these documents: the version, the date and time, that you confirmed you meet the minimum age requirement (only that yes, never your age or birthdate), and that onboarding was completed.',
        ],
      ),
      LegalSection(
        heading: 'Reading notifications (optional, Android)',
        paragraphs: [
          'Expense capture is off until you turn it on, agree to the on-screen explanation and allow notification access in your phone’s settings. Coinpath then reads new notifications on your device, including while the app is closed, to find payments. It ignores messaging, SMS and email apps.',
          'For apps you switch on, it keeps the fields listed above so you can review them; for a newly detected payment app, it holds only the first payment for you to review and decide whether to switch that app on. Notification text is never saved, and nothing is sent off your device. Captured items are left out of device backups, are removed after you review them or after 30 days, and are all deleted when you turn the feature off (a coded duplicate check without readable details can remain for about a day while it is on). You can also remove access in your phone’s settings.',
        ],
      ),
      LegalSection(
        heading: 'What we do not collect',
        paragraphs: [
          'We do not receive any of the information above. Coinpath has no account system, no servers, no advertising, no analytics and no crash reporting. As of version 1.0.0 the app does not request internet access at all, so it cannot send your data anywhere on its own.',
          'Coinpath does not access your location, contacts, camera, microphone, photos or advertising identifier.',
        ],
      ),
      LegalSection(
        heading: 'Permissions',
        paragraphs: [
          'The only special access Coinpath can ask for is notification access, for the optional expense capture described above. When you choose to back up, restore, export or share a report, your phone’s own file picker, save screen, share sheet or print dialog opens. Coinpath only reads the file you pick or writes to the place you choose, and only when you ask it to.',
        ],
      ),
      LegalSection(
        heading: 'Backups, exports and sharing',
        paragraphs: [
          'Backup (JSON), spreadsheet (CSV) and PDF report files contain your financial information in readable form and are not encrypted by Coinpath. When you save one or share it with another app or service, it leaves Coinpath’s control and that app’s or service’s own privacy policy applies. Please keep these files somewhere safe.',
          'Your phone’s operating system may also back up app data (for example through Google or Apple device backup) depending on your device settings. That is managed by you and your device provider, not by us.',
        ],
      ),
      LegalSection(
        heading: 'Keeping and deleting your data',
        paragraphs: [
          'Your data stays on your device until you remove it. Because we never receive it, we have no copy to access, return or delete on our side.',
        ],
        bullets: [
          'Settings > Reset All Data clears your records. For safety it keeps one copy on your device so you can undo the reset.',
          'To remove everything, including that copy, uninstall Coinpath or clear its storage in your device settings.',
          'Individual records can be edited or deleted inside the app at any time.',
        ],
      ),
      LegalSection(
        heading: 'Your choices',
        paragraphs: [
          'You can view and correct your records in the app, export them (Back Up My Data, Export to Spreadsheet, financial report), and delete them as described above. If you have a question or a request about your data, email neohkaizhi.dev@gmail.com.',
        ],
      ),
      LegalSection(
        heading: 'Security',
        paragraphs: [
          'Your data is kept in the app’s private storage, protected by your device’s operating system. Coinpath does not add its own encryption or lock, so please use a screen lock on your device and protect any backup files you create.',
        ],
      ),
      LegalSection(
        heading: 'Children',
        paragraphs: [
          'Coinpath is intended for users who are at least 13 years old (or the minimum age required in your country), and we do not knowingly collect information from anyone. The app asks you to confirm this during setup. That confirmation is self-declared and not verified, and the app keeps only that yes, never your age or birthdate.',
        ],
      ),
      LegalSection(
        heading: 'Changes to this policy',
        paragraphs: [
          'If Coinpath changes in a way that affects your privacy (for example, adding cloud sync or analytics), we will update this policy first and ask for your agreement again when you next open the app. The version number and “Last updated” date above show which text applies.',
        ],
      ),
      LegalSection(
        heading: 'Contact',
        paragraphs: [
          'Questions, privacy requests or concerns: neohkaizhi.dev@gmail.com.',
        ],
      ),
    ],
  );

  static const termsOfService = LegalDocument(
    id: 'terms',
    title: 'Terms of Service',
    summary: 'These terms are the agreement between you and the developer of Coinpath (“we”, “us”, “our”) for using the app. In short: Coinpath is a record-keeping tool, your data is yours and stays on your device, and you are responsible for backing it up.',
    sections: [
      LegalSection(
        heading: 'Agreement',
        paragraphs: [
          'By ticking the agreement box in the app and using Coinpath, you agree to these Terms of Service and to the Privacy Policy. If you do not agree, please do not use the app.',
        ],
      ),
      LegalSection(
        heading: 'What Coinpath is',
        paragraphs: [
          'Coinpath is a personal finance tracker for recording accounts, income, expenses, budgets, goals, subscriptions, loans, assets and shared bills. It is not a bank, it does not connect to your bank, and it does not move or hold money.',
        ],
      ),
      LegalSection(
        heading: 'Not financial advice',
        paragraphs: [
          'Totals, balances, budgets, analytics, net worth and reports are calculated from what you enter and are provided for information only. They are not financial, tax, investment or legal advice. Please check important figures against your official statements before relying on them.',
        ],
      ),
      LegalSection(
        heading: 'Your data',
        paragraphs: [
          'You own the information you enter. We do not receive it, access it or claim any rights over it. You are responsible for the accuracy of what you record.',
        ],
      ),
      LegalSection(
        heading: 'Backups and data loss',
        paragraphs: [
          'Your data lives only on your device. It can be lost if you uninstall the app, reset the data, lose or replace your device, or if the device storage fails. Use Back Up My Data regularly and keep the file somewhere safe.',
          'Restoring a backup replaces the data currently in the app. Coinpath keeps one on-device copy so a recent restore or reset can be undone, but that is a convenience, not a guaranteed backup.',
        ],
      ),
      LegalSection(
        heading: 'Acceptable use',
        paragraphs: [
          'Use Coinpath lawfully and for its intended purpose. Do not try to tamper with the app, disrupt it, or copy, modify or reverse engineer it except where the law allows you to despite this restriction. Do not misrepresent exported reports as official financial statements.',
        ],
      ),
      LegalSection(
        heading: 'Licence and ownership',
        paragraphs: [
          'We give you a personal, non-exclusive, non-transferable, revocable licence to install and use Coinpath on your own devices. The app, its name and its icon belong to us. Open-source components used in the app remain under their own licences, listed in the app under Settings > About & Legal > Open-source licences.',
        ],
      ),
      LegalSection(
        heading: 'Free app',
        paragraphs: [
          'Coinpath is currently free, with no purchases, subscriptions or ads. If that changes, we will update these terms first.',
        ],
      ),
      LegalSection(
        heading: 'Availability and changes',
        paragraphs: [
          'We may update, change or stop providing the app. We will try to avoid changes that put your stored data at risk, but you should keep your own backups.',
        ],
      ),
      LegalSection(
        heading: 'No warranty',
        paragraphs: [
          'Coinpath is provided “as is” and “as available”, without warranties of any kind, to the fullest extent the law allows. We do not promise that it will be error-free, uninterrupted or that calculations will be accurate for every situation.',
        ],
      ),
      LegalSection(
        heading: 'Limit of liability',
        paragraphs: [
          'To the fullest extent the law allows, we are not liable for any indirect or consequential loss, lost data, lost profits, or decisions you make based on the app. Nothing in these terms limits any right or liability that cannot be limited by law, including consumer rights that apply where you live.',
        ],
      ),
      LegalSection(
        heading: 'Age',
        paragraphs: [
          'You must be at least 13 years old (or the minimum age required in your country) to use Coinpath. The app asks you to confirm this when you first accept these terms. That confirmation is self-declared and is not verified, and the app keeps only your yes, not your age or birthdate. If you are under the age of majority where you live, please use it with a parent or guardian’s permission.',
        ],
      ),
      LegalSection(
        heading: 'Ending these terms',
        paragraphs: [
          'You can stop at any time by uninstalling the app. We may end your licence if you seriously breach these terms. Sections that by their nature should continue (such as the disclaimers and limit of liability) continue afterwards.',
        ],
      ),
      LegalSection(
        heading: 'Governing law',
        paragraphs: [
          'These terms are governed by the laws of Malaysia, except where the mandatory consumer protection laws of your own country override this and give you additional rights.',
          'Translations of these terms and of the Privacy Policy are provided for convenience. If a translation differs from the English version, the English version applies, unless the law where you live says otherwise.',
        ],
      ),
      LegalSection(
        heading: 'Changes to these terms',
        paragraphs: [
          'If we change these terms in a meaningful way, we will update the version number and “Last updated” date and ask you to agree again when you next open the app.',
        ],
      ),
      LegalSection(
        heading: 'Contact',
        paragraphs: ['Questions about these terms: neohkaizhi.dev@gmail.com.'],
      ),
    ],
  );
}
