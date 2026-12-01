# Coinpath

A private, offline-first personal finance tracker built with Flutter. Manage accounts, transactions, budgets, goals, loans, subscriptions, and analytics locally with full JSON backup/restore and CSV/PDF export.

- **Package Name:** `coinpath`
- **Platforms:** Android, iOS (including `CoinpathWidgets` WidgetKit extension), Web

---

## Features

- **Home Dashboard & Activity Log:** Overview of balances and recent activity alongside fast add/edit transaction flows and reusable transaction templates.
- **Budgets & Analytics:** Set category budgets and visualize spending trends with interactive charts (`fl_chart`).
- **Comprehensive Money Tools:** Track accounts, assets, financial goals, loans, recurring subscriptions, custom categories, tags, and bill splits.
- **Home-Screen Widgets:** Quick-glance summaries and deep-linked widget actions on Android (`home_widget`) and iOS (`ios_widget_extension/CoinpathWidgets.swift`).
- **Backup, Restore & Export:** Atomic JSON backup and restore, CSV transaction export, and printable PDF reports (`pdf`, `printing`).
- **Accessibility & Testing:** Dedicated accessibility and color-contrast test suites alongside repository contract and restore-atomicity tests.

---

## Project Structure

```text
lib/
├── app/                   # CoinpathApp shell, startup AppGate, MainScaffold, app state
├── core/                  # Services, theme, shared widgets, and utilities
├── data/
│   ├── database/          # Drift SQLite schema and database setup
│   ├── backup_codec.dart  # JSON backup encoding/decoding
│   ├── ledger_repository.dart
│   ├── drift_ledger_repository.dart
│   ├── in_memory_ledger_repository.dart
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
```

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `>=3.13.0 <4.0.0`)
- **State Management:** `flutter_riverpod`
- **Persistence:** `drift`, `drift_flutter` (SQLite)
- **Charts & Export:** `fl_chart`, `pdf`, `printing`, `file_picker`, `share_plus`
- **Home Widgets:** `home_widget`, native Swift `WidgetKit`
- **Codegen & Testing:** `build_runner`, `drift_dev`, `flutter_test`

---

## Getting Started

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
