<div align="center">
  <img src="assets/icons/coinpath_rounded_1024.png" width="96" height="96" alt="Coinpath app icon" />
  <h1>Coinpath</h1>
  <p>A private, offline-first personal finance tracker built with Flutter. Manage accounts, transactions, budgets, goals, loans, subscriptions, and analytics locally with full JSON backup/restore and CSV/PDF export.</p>
</div>

- **Package Name:** `coinpath`
- **Platforms:** Android, iOS, Web (iOS widgets: source only, see below)
- **Dart SDK:** `>=3.14.0 <4.0.0`

---

## Features

- **Home Dashboard & Activity Log:** Overview of balances and recent activity alongside fast add/edit transaction flows and reusable transaction templates.
- **Budgets & Analytics:** Set category budgets and visualize spending trends with interactive charts (`fl_chart`).
- **Comprehensive Money Tools:** Track accounts, assets, financial goals, loans, recurring subscriptions, custom categories, tags, and bill splits.
- **Home-Screen Widgets:** Quick-glance summaries and deep-linked widget actions on Android (`home_widget`). The iOS WidgetKit source in `ios_widget_extension/` is not part of the Xcode project yet, so iOS builds show no widgets; see `ios_widget_extension/README.md` to add the target.
- **Backup, Restore & Export:** Atomic JSON backup and restore, CSV transaction export, and printable PDF reports (`pdf`, `printing`).
- **Accessibility & Testing:** Dedicated accessibility and color-contrast test suites alongside repository contract and restore-atomicity tests.

---

## Project Structure

```text
lib/
├── app/                   # CoinpathApp shell, startup AppGate, MainScaffold, app state
├── core/                  # Services, theme, shared widgets, and utilities
├── data/
│   ├── database/          # Drift SQLite schema, tables, and DriftLedgerRepository
│   ├── backup_codec.dart  # JSON backup encoding/decoding
│   ├── in_memory_ledger_repository.dart
│   ├── ledger_repository.dart
│   ├── seed_data.dart     # Default categories/seed ledger data
│   └── transaction_csv.dart
└── features/
    ├── accounts/          # Account management
    ├── analytics/         # Financial charts and insights
    ├── assets/            # Asset tracking
    ├── bill_split/        # Split-expense calculator/records
    ├── budgets/           # Budget limits and progress
    ├── categories/        # Income/expense categories
    ├── goals/             # Savings goals
    ├── home/              # Dashboard overview
    ├── home_widget/       # Home-screen widget host and deep-link action runner
    ├── legal/             # Legal documents and disclosures
    ├── loans/             # Loan tracking
    ├── more/              # Hub for secondary finance tools and settings
    ├── onboarding/        # First-run onboarding flow
    ├── settings/          # App preferences, backup/restore, and data management
    ├── subscriptions/     # Recurring subscription tracking
    ├── tags/              # Transaction tagging
    ├── templates/         # Reusable transaction templates
    └── transactions/      # Activity feed and transaction editor
ios_widget_extension/      # Native iOS WidgetKit extension (CoinpathWidgets.swift)
assets/
└── icons/                 # App icon assets
```

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `>=3.14.0 <4.0.0`)
- **State Management:** `flutter_riverpod`
- **Persistence:** `drift`, `drift_flutter` (SQLite)
- **Charts & Export:** `fl_chart`, `pdf`, `printing`, `file_picker`, `share_plus`
- **Home Widgets & UI:** `home_widget`, `material_ui`, native Swift `WidgetKit` (`CoinpathWidgets`)
- **Utilities:** `intl`, `uuid`, `url_launcher`, `package_info_plus`
- **Codegen & Testing:** `build_runner`, `drift_dev`, `flutter_test`

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (compatible with Dart `>=3.14.0 <4.0.0`)
- Xcode (for iOS builds) and/or Android Studio / Android SDK (for Android builds)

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
