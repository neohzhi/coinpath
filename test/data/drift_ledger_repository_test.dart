// Runs the shared repository contract against real SQLite (in memory).
//
// Needs the generated Drift code (`dart run build_runner build`) and a host
// SQLite library (macOS/Linux ship one; on Windows add sqlite3.dll to the
// project root or run this test with `flutter test` on an emulator).
import 'package:drift/native.dart';

import 'package:coinpath/data/database/app_database.dart';
import 'package:coinpath/data/database/drift_ledger_repository.dart';

import 'ledger_repository_contract.dart';

void main() {
  runLedgerRepositoryContract(
    'DriftLedgerRepository',
    () async =>
        DriftLedgerRepository(AppDatabase.forTesting(NativeDatabase.memory())),
  );
}
