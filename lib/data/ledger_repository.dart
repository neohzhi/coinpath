import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// Collections that are stored as one JSON document per row. They are small,
/// edited rarely and never aggregated in SQL, so normalising them would add
/// schema without adding capability.
enum DocKind { goals, subscriptions, loans, billSplits, assets, templates }

/// Structured warning for records skipped during [LedgerRepository.loadData].
class LoadWarning {
  const LoadWarning({required this.collectionKey, required this.count});

  /// Canonical collection key matching `domain_l10n.dart` (e.g. `'billSplits'`).
  final String collectionKey;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is LoadWarning &&
      other.collectionKey == collectionKey &&
      other.count == count;

  @override
  int get hashCode => Object.hash(collectionKey, count);

  @override
  String toString() => 'LoadWarning($collectionKey, count: $count)';
}

/// Persistence boundary. The app depends on this interface only; SQLite (Drift)
/// is one implementation, an in-memory one backs the tests.
///
/// Contract (verified by `ledger_repository_contract.dart` for every impl):
///  * Transaction writes and the balance changes they cause are **atomic**.
///  * A failed multi-step write leaves the data unchanged.
///  * An account that still has transactions cannot be deleted.
abstract class LedgerRepository {
  /// Rows that could not be read during the last [loadData] (empty when clean).
  List<LoadWarning> get loadWarnings;

  Future<BackupData> loadData();

  Future<Map<String, String>> loadSettings({bool includeSnapshot = true});
  Future<String?> getSetting(String key);
  Future<bool> hasSetting(String key);
  Future<void> setSetting(String key, String value);
  Future<void> setSettings(Map<String, String> entries);

  /// Inserts and applies each transaction's balance effect, atomically.
  Future<void> insertTransactions(List<TransactionItem> items);
  Future<void> replaceTransaction(
    TransactionItem previous,
    TransactionItem updated,
  );
  Future<void> removeTransaction(TransactionItem tx);

  /// Removes many and reverses their balance effects, atomically.
  Future<void> removeTransactions(List<TransactionItem> items);

  Future<void> upsertAccount(Account account);

  /// Throws if any transaction still references the account.
  Future<void> deleteAccount(String id);

  Future<void> upsertCategory(Category category);

  /// Moves everything that used [fromId] to [intoId] (transactions,
  /// subscriptions, templates, budgets) and deletes [fromId], atomically.
  /// [ensureTarget] is inserted first when it does not exist yet.
  Future<void> mergeCategory({
    required String fromId,
    required String intoId,
    Category? ensureTarget,
  });

  Future<void> upsertBudget(Budget budget);
  Future<void> deleteBudget(String id);

  Future<void> upsertDoc(DocKind kind, String id, Map<String, dynamic> json);

  /// Upserts many documents of one kind, atomically.
  Future<void> upsertDocs(DocKind kind, Map<String, Map<String, dynamic>> docs);

  Future<void> deleteDoc(DocKind kind, String id);

  /// Replaces ALL data. Throws (changing nothing) if the data is inconsistent.
  ///
  /// [undoSnapshot], when given, is stored as [SettingKeys.preRestoreSnapshot]
  /// **in the same transaction**: either the data was replaced and the undo
  /// point exists, or nothing changed at all. Pass an empty string to clear it.
  Future<void> replaceAll(BackupData data, {String? undoSnapshot});

  /// Deletes all financial data; settings are kept. [undoSnapshot] works as in
  /// [replaceAll].
  Future<void> clearData({String? undoSnapshot});
}

/// Settings keys.
class SettingKeys {
  SettingKeys._();
  static const currency = 'currency';
  static const currencySymbol = 'currency_symbol';
  static const privacyMode = 'privacy_mode';
  static const themeMode = 'theme_mode';
  static const locale = 'app_locale';
  static const accountOrder = 'account_order';
  static const budgetOrder = 'budget_order';
  static const goalOrder = 'goal_order';
  static const categoryOrder = 'category_order';
  static const preRestoreSnapshot = 'pre_restore_snapshot';

  /// JSON: onboarding completed, consent, ISO timestamp, policy version.
  /// Device-level: kept on reset, never exported in a backup.
  static const legalConsent = 'legal_consent';
}
