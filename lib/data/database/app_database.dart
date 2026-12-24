import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:coinpath/data/database/tables.dart';

part 'app_database.g.dart'; // generated: dart run build_runner build

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Transactions,
    Budgets,
    Goals,
    Subscriptions,
    Loans,
    BillSplits,
    Assets,
    Templates,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Production database (file `coinpath.sqlite` in the app's documents dir).
  AppDatabase() : super(driftDatabase(name: 'coinpath'));

  /// For tests: pass `NativeDatabase.memory()`.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Future versions: onUpgrade: stepByStep(from1To2: ...)
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless this is switched on per connection.
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA busy_timeout = 5000');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );
}
