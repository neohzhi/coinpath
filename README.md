<div align="center">
  <img src="assets/icons/coinpath_rounded_256.png" width="96" height="96" alt="Coinpath app icon" />
  <h1>Coinpath</h1>
  <p>A private, offline-first personal finance tracker built with Flutter. Manage accounts, transactions, budgets, goals, loans, subscriptions, payment notification capture, and analytics locally with full JSON backup/restore and CSV/PDF export.</p>
  <p>
    <a href="https://github.com/neohzhi/coinpath/actions/workflows/test.yml"><img src="https://github.com/neohzhi/coinpath/actions/workflows/test.yml/badge.svg" alt="Tests" /></a>
    <a href="https://github.com/neohzhi/coinpath/actions/workflows/codeql.yml"><img src="https://github.com/neohzhi/coinpath/actions/workflows/codeql.yml/badge.svg" alt="CodeQL" /></a>
  </p>
</div>

| Field | Value |
| --- | --- |
| **Package / Application ID** | `coinpath` / `com.coinpath.app` |
| **Version** | `1.0.0+1` |
| **Platforms** | Android, iOS `15.0+` (including `CoinpathWidgetsExtension` WidgetKit extension) |
| **SDK** | Flutter `>=3.50.0` · Dart `>=3.14.0 <4.0.0` |
| **Languages** | English, Bahasa Melayu, தமிழ் (Tamil), 简体中文, 繁體中文 |

---

## Features

- **Home Dashboard & Activity Log:** Overview of balances and recent activity alongside fast add/edit transaction flows and reusable transaction templates.
- **Notification Capture (Android):** Optionally capture payment notifications into a local review queue (`ExpenseNotificationListener.kt` + `ExpenseParser.kt`) before adding them to your ledger.
- **Budgets & Analytics:** Set category budgets and visualize spending trends with interactive charts (`fl_chart`).
- **Comprehensive Money Tools:** Track accounts, assets, financial goals, loans, recurring subscriptions, custom categories, tags, and bill splits.
- **Home-Screen Widgets:** Quick Add, Overview, and Budgets widgets with deep-linked actions on Android and iOS (`home_widget`; see [`ios/CoinpathWidgets/README.md`](ios/CoinpathWidgets/README.md) for App Group signing setup).
- **Backup, Restore, Import & Export:** Atomic JSON backup and restore, import preview/rules, CSV transaction export, and printable PDF reports (`pdf`).
- **Multilingual Support:** Built-in localization for **English**, **Bahasa Melayu**, **Tamil (தமிழ்)**, **Simplified Chinese (简体中文)**, and **Traditional Chinese (繁體中文)**.
- **Accessibility & Testing:** Dedicated accessibility and color-contrast tests alongside repository contract, widget, and restore-atomicity tests.

---

## Project Structure

```text
lib/
├── app/                   # CoinpathApp shell, startup AppGate, MainScaffold, app state
├── core/                  # Services, theme, shared widgets, and utilities
├── data/
│   ├── database/          # Drift SQLite schema, tables, and DriftLedgerRepository
│   ├── backup_codec.dart  # JSON backup encoding/decoding
│   ├── import_preview.dart
│   ├── import_rules.dart
│   ├── ledger_repository.dart
│   ├── seed_data.dart     # Default categories/seed ledger data
│   └── transaction_csv.dart
├── features/
│   ├── accounts/          # Account management
│   ├── analytics/         # Financial charts and insights
│   ├── assets/            # Asset tracking
│   ├── bill_split/        # Split-expense calculator/records
│   ├── budgets/           # Budget limits and progress
│   ├── capture/           # Payment notification capture setup and review queue
│   ├── categories/        # Income/expense categories
│   ├── goals/             # Savings goals
│   ├── home/              # Dashboard overview
│   ├── home_widget/       # Home-screen widget host and deep-link action runner
│   ├── legal/             # Legal documents and disclosures
│   ├── loans/             # Loan tracking
│   ├── more/              # Hub for secondary finance tools and settings
│   ├── onboarding/        # First-run onboarding flow
│   ├── settings/          # App preferences, backup/restore, and data management
│   ├── subscriptions/     # Recurring subscription tracking
│   ├── tags/              # Transaction tagging
│   ├── templates/         # Reusable transaction templates
│   └── transactions/      # Activity feed and transaction editor
└── l10n/                  # ARB files (en, ms, ta, zh, zh_Hant) and generated AppLocalizations
android/app/src/
├── main/kotlin/com/coinpath/app/
│   ├── capture/           # Notification listener, expense parser, channel, and store
│   └── widget/            # Quick Add, Overview, and Budgets AppWidget providers
└── test/kotlin/           # Native Android JVM unit tests (4 files)
ios/
├── CoinpathWidgets/       # Native iOS WidgetKit extension (CoinpathWidgets.swift)
└── RunnerTests/           # Native iOS unit tests (1 file)
test/                      # Dart unit & widget tests (58 files)
assets/
├── extras/                # Master icon and SVG assets
├── fonts/                 # Bundled NotoSans and DroidSansFallbackFull fonts (with licenses)
├── icons/                 # App icon assets
└── store/                 # App Store & Play Store icon assets
docs/
└── legal/                 # Hosted HTML/Markdown Privacy Policy & Terms of Service
tool/
├── generate_legal_docs.py # Generates docs/legal/ from lib/features/legal/domain/legal_documents.dart
└── preview_renderer/      # Renders Android widget-picker preview PNGs (see its README)
```

---

## Tech Stack

- **Framework:** Flutter `>=3.50.0` (Dart SDK `>=3.14.0 <4.0.0`)
- **State Management:** `flutter_riverpod`
- **Persistence:** `drift`, `drift_flutter` (SQLite)
- **Charts & Export:** `fl_chart`, `pdf`, `file_picker`, `share_plus`
- **Home Widgets, UI & Localization:** `home_widget`, `material_ui`, `flutter_localizations`, `intl`, native Swift `WidgetKit` (`CoinpathWidgets`)
- **Utilities:** `uuid`, `url_launcher`, `package_info_plus`
- **Codegen & Testing:** `build_runner`, `drift_dev`, `flutter_test`, `flutter_lints`

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.50.0` (Dart `>=3.14.0 <4.0.0`)
- Xcode (for iOS `15.0+` builds) and/or Android Studio / Android SDK (for Android builds)

### Setup & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Drift database code (if schema/tables changed)
dart run build_runner build --delete-conflicting-outputs

# 3. Run static analysis and tests
flutter analyze
flutter test

# 4. Run the app
flutter run
```

### Additional Tooling

- **Widget preview images (Android 11 and older):** see [`tool/preview_renderer/README.md`](tool/preview_renderer/README.md).
- **Legal docs:** regenerate `docs/legal/` from `lib/features/legal/domain/legal_documents.dart` with:

  ```bash
  python3 tool/generate_legal_docs.py
  ```

---

## Privacy & Backups

Coinpath works **offline** with no accounts, ads, or analytics:

- Android release builds strip the `INTERNET` permission (`android/app/src/release/AndroidManifest.xml`).
- `android:allowBackup="true"` is set intentionally in `AndroidManifest.xml` (with `backup_rules.xml` and `data_extraction_rules.xml`) so your ledger can survive switching phones.
- See [Privacy Policy](docs/legal/privacy-policy.md) and [Terms of Service](docs/legal/terms-of-service.md) for full details.

---

## Contributing & Security

See [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), and [SECURITY.md](SECURITY.md).
