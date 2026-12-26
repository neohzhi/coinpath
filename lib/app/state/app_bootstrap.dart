import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/saved_order.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';

/// Builds [AppData] from the repository (startup, and re-sync after a restore,
/// reset, or failed write). Pure Dart.
class AppBootstrap {
  AppBootstrap._();

  /// [firstRunSeed]: on a brand-new install (no accounts and no categories) write
  /// the starter data (empty Cash account + categories; demo data only when
  /// built with COINPATH_DEMO).
  static Future<AppData> load(
    LedgerRepository repo, {
    bool firstRunSeed = false,
  }) async {
    var data = await repo.loadData();

    if (firstRunSeed && data.accounts.isEmpty && data.categories.isEmpty) {
      await repo.replaceAll(
        BackupData(
          accounts: SeedData.accounts(),
          categories: SeedData.categories(),
          transactions: SeedData.transactions(),
          budgets: SeedData.budgets(),
          goals: SeedData.goals(),
          subscriptions: SeedData.subscriptions(),
          loans: SeedData.loans(),
          assets: SeedData.assets(),
          templates: SeedData.templates(),
        ),
      );
      data = await repo.loadData();
    }

    // The app needs at least one account and the catch-all categories.
    final isCompletelyEmpty =
        data.accounts.isEmpty &&
        data.categories.isEmpty &&
        data.transactions.isEmpty &&
        data.budgets.isEmpty &&
        data.goals.isEmpty &&
        data.subscriptions.isEmpty &&
        data.loans.isEmpty &&
        data.billSplits.isEmpty &&
        data.assets.isEmpty &&
        data.templates.isEmpty;
    var repaired = false;
    if (isCompletelyEmpty) {
      await repo.replaceAll(
        BackupData(
          accounts: SeedData.accounts(),
          categories: SeedData.categories(),
        ),
      );
      repaired = true;
    } else {
      if (data.accounts.isEmpty) {
        for (final a in SeedData.accounts()) {
          await repo.upsertAccount(a);
        }
        repaired = true;
      }
      if (data.categories.isEmpty) {
        for (final c in SeedData.categories()) {
          await repo.upsertCategory(c);
        }
        repaired = true;
      } else {
        final ids = data.categories.map((c) => c.id).toSet();
        if (!ids.contains(SeedData.otherExpenseId)) {
          await repo.upsertCategory(SeedData.otherExpense());
          repaired = true;
        }
        if (!ids.contains(SeedData.otherIncomeId)) {
          await repo.upsertCategory(SeedData.otherIncome());
          repaired = true;
        }
      }
    }
    if (repaired) data = await repo.loadData();

    final settings = await repo.loadSettings(includeSnapshot: false);
    final hasUndoSnapshot = await repo.hasSetting(
      SettingKeys.preRestoreSnapshot,
    );
    var sorted = true;
    for (var i = 1; i < data.transactions.length; i++) {
      if (data.transactions[i - 1].date.compareTo(data.transactions[i].date) <
          0) {
        sorted = false;
        break;
      }
    }
    final txs = sorted
        ? data.transactions
        : (List.of(data.transactions)
            ..sort((a, b) => b.date.compareTo(a.date)));

    return AppData(
      accounts: SavedOrder.apply(
        data.accounts,
        settings[SettingKeys.accountOrder],
        (a) => a.id,
      ),
      categories: SavedOrder.apply(
        data.categories,
        settings[SettingKeys.categoryOrder],
        (c) => c.id,
      ),
      transactions: txs,
      budgets: SavedOrder.apply(
        data.budgets,
        settings[SettingKeys.budgetOrder],
        (b) => b.id,
      ),
      goals: SavedOrder.apply(
        data.goals,
        settings[SettingKeys.goalOrder],
        (g) => g.id,
      ),
      subscriptions: data.subscriptions,
      loans: data.loans,
      billSplits: data.billSplits,
      assets: data.assets,
      templates: sortTemplates(data.templates),
      currency: settings[SettingKeys.currency] ?? 'USD',
      currencySymbol: settings[SettingKeys.currencySymbol] ?? '\$',
      isPrivacyMode: settings[SettingKeys.privacyMode] == 'true',
      themeMode: switch (settings[SettingKeys.themeMode]) {
        'light' => AppThemeMode.light,
        'dark' => AppThemeMode.dark,
        _ => AppThemeMode.system,
      },
      hasUndoSnapshot: hasUndoSnapshot,
      startupWarnings: List.unmodifiable(repo.loadWarnings),
    );
  }
}
