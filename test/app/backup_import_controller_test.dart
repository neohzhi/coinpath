import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/backup_codec.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

TransactionItem tx(String id, double amount) => TransactionItem(
  id: id,
  title: id,
  amount: amount,
  type: TransactionType.expense,
  accountId: 'acc_cash',
  categoryId: 'cat_food',
  date: DateTime(2026, 11, 1),
);

/// Fails on demand, like a full disk.
class _FlakyRepo extends InMemoryLedgerRepository {
  bool failInserts = false;
  bool failReplace = false;

  @override
  Future<void> insertTransactions(List<TransactionItem> items) => failInserts
      ? throw StateError('disk full')
      : super.insertTransactions(items);

  @override
  Future<void> replaceAll(BackupData d, {String? undoSnapshot}) => failReplace
      ? throw Exception('disk full')
      : super.replaceAll(d, undoSnapshot: undoSnapshot);
}

class _Harness {
  _Harness(this.container, this.repo);
  final ProviderContainer container;
  final _FlakyRepo repo;
  AppController get ctl => container.read(appControllerProvider.notifier);
  AppData get data => container.read(appControllerProvider);
  double get cash =>
      data.accounts.firstWhere((a) => a.id == 'acc_cash').balance;
}

Future<_Harness> _boot() async {
  final repo = _FlakyRepo();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  var n = 0;
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
      idGeneratorProvider.overrideWithValue(() => 'id${++n}'),
    ],
  );
  addTearDown(container.dispose);
  return _Harness(container, repo);
}

void main() {
  group('restore: two steps, nothing happens before the user confirms', () {
    test(
      'prepareRestore validates and previews without changing anything',
      () async {
        final h = await _boot();
        await h.ctl.addTransaction(tx('keep', 10));
        final backup = h.ctl.exportBackup();
        await h.ctl.addTransaction(tx('later', 5));

        final prep = await h.ctl.prepareRestore(backup);
        expect(prep.error, isNull);
        expect(prep.preview!.incoming['transactions'], 1);
        expect(prep.preview!.current['transactions'], 2);
        expect(h.data.transactions.length, 2);
        expect(h.data.hasUndoSnapshot, isFalse);
      },
    );

    test(
      'empty, partial and broken files are refused with a message',
      () async {
        final h = await _boot();
        expect(
          (await h.ctl.prepareRestore('{"accounts": []}')).error,
          contains('incomplete'),
        );
        expect((await h.ctl.prepareRestore('not json')).error, isNotNull);
        expect((await h.ctl.restoreBackup('{}')), isNotNull);
        expect(h.data.accounts, isNotEmpty);
      },
    );

    test(
      'a failed restore changes nothing and keeps the EARLIER undo point',
      () async {
        final h = await _boot();
        await h.ctl.addTransaction(tx('one', 10));
        final backup = h.ctl.exportBackup();
        await h.ctl.addTransaction(tx('two', 5));
        expect(
          await h.ctl.restoreBackup(backup),
          isNull,
        ); // first restore: undo point A
        final undoA = (await h.repo
            .loadSettings())[SettingKeys.preRestoreSnapshot];
        expect(undoA, isNotNull);

        h.repo.failReplace = true;
        expect(await h.ctl.restoreBackup(backup), isNotNull);
        expect(
          (await h.repo.loadSettings())[SettingKeys.preRestoreSnapshot],
          undoA,
        );
        expect(h.data.transactions.map((t) => t.id), ['one']);
      },
    );

    test('undo consumes the undo point', () async {
      final h = await _boot();
      await h.ctl.addTransaction(tx('a', 5));
      await h.ctl.resetAll();
      expect(h.data.hasUndoSnapshot, isTrue);
      expect(await h.ctl.undoLastRestore(), isTrue);
      expect(h.data.transactions.length, 1);
      expect(h.data.hasUndoSnapshot, isFalse);
      expect(await h.ctl.undoLastRestore(), isFalse);
    });
  });

  group('importing transactions', () {
    test('reports success, changes balances, and can be undone', () async {
      final h = await _boot();
      final before = h.cash;
      final outcome = await h.ctl.importTransactions([tx('', 10), tx('', 5)]);
      expect(outcome.saved, isTrue);
      expect(outcome.ids.length, 2);
      expect(h.cash, before - 15);

      await h.ctl.removeTransactions(outcome.ids);
      expect(h.cash, before);
      expect(h.data.transactions, isEmpty);
    });

    test('tells the truth when the database write fails', () async {
      final h = await _boot();
      final before = h.cash;
      h.repo.failInserts = true;
      final outcome = await h.ctl.importTransactions([tx('', 10)]);
      expect(outcome.saved, isFalse);
      expect(h.cash, before); // the app shows what is actually stored
      expect(h.data.transactions, isEmpty);
    });
  });
}
