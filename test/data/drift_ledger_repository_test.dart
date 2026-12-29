// Runs the shared repository contract against real SQLite (in memory).
//
// Needs the generated Drift code (`dart run build_runner build`) and a host
// SQLite library (macOS/Linux ship one; on Windows add sqlite3.dll to the
// project root or run this test with `flutter test` on an emulator).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/database/drift_ledger_repository.dart';
import 'package:coinpath/data/ledger_repository.dart';

import 'ledger_repository_contract.dart';

void main() {
  runLedgerRepositoryContract('DriftLedgerRepository', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return DriftLedgerRepository(db);
  });

  test('loadSettings(includeSnapshot: false) skips preRestoreSnapshot while hasSetting sees it', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftLedgerRepository(db);
    await repo.setSetting(SettingKeys.currency, 'MYR');
    await repo.setSetting(SettingKeys.preRestoreSnapshot, '{"big":true}');

    final without = await repo.loadSettings(includeSnapshot: false);
    expect(without.containsKey(SettingKeys.preRestoreSnapshot), isFalse);
    expect(without[SettingKeys.currency], 'MYR');
    expect(await repo.hasSetting(SettingKeys.preRestoreSnapshot), isTrue);
    expect(
      await repo.getSetting(SettingKeys.preRestoreSnapshot),
      '{"big":true}',
    );
  });

  test(
    'mergeCategory skips corrupted JSON rows instead of rolling back',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftLedgerRepository(db);
      await repo.upsertCategory(cat('food'));
      await repo.upsertCategory(cat('other'));
      await db.customStatement(
        "INSERT INTO subscriptions (id, data) VALUES ('bad_sub', '{not json')",
      );
      await db.customStatement(
        "INSERT INTO templates (id, data) VALUES ('bad_tmpl', '{not json')",
      );
      await db.customStatement(
        "INSERT INTO budgets (id, name, limit_minor, period, created_at, category_ids_json) "
        "VALUES ('bad_budget', 'Bad', 1000, 'monthly', 0, '{not list')",
      );

      await repo.mergeCategory(fromId: 'food', intoId: 'other');
      expect((await repo.loadData()).categories.map((c) => c.id), ['other']);
    },
  );

  test(
    'transactions table defines idx_transactions_to_account index in schema v1',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_transactions_to_account'",
          )
          .get();
      expect(rows, hasLength(1));
    },
  );

  test('loadData reports typed LoadWarning for unreadable rows', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftLedgerRepository(db);
    await db.customStatement(
      "INSERT INTO goals (id, data) VALUES ('bad_goal', '{not json')",
    );
    await db.customStatement(
      "INSERT INTO bill_splits (id, data) VALUES ('bad_split_1', '{not json')",
    );
    await db.customStatement(
      "INSERT INTO bill_splits (id, data) VALUES ('bad_split_2', '{not json')",
    );

    await repo.loadData();
    expect(
      repo.loadWarnings,
      containsAll([
        const LoadWarning(collectionKey: 'goals', count: 1),
        const LoadWarning(collectionKey: 'billSplits', count: 2),
      ]),
    );
  });
}
