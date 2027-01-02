import '../support/in_memory_ledger_repository.dart';

import '../support/ledger_repository_contract.dart';

void main() {
  runLedgerRepositoryContract(
    'InMemoryLedgerRepository',
    () async => InMemoryLedgerRepository(),
  );
}
