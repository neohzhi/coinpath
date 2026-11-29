import 'package:coinpath/data/in_memory_ledger_repository.dart';

import 'ledger_repository_contract.dart';

void main() {
  runLedgerRepositoryContract(
    'InMemoryLedgerRepository',
    () async => InMemoryLedgerRepository(),
  );
}
