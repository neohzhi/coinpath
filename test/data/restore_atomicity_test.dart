import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/restore_preview.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/in_memory_ledger_repository.dart';
import 'package:coinpath/data/ledger_repository.dart';

import '../support/ledger_fixtures.dart';

void main() {
  group('replaceAll / clearData with an undo snapshot', () {
    test('the snapshot is stored together with the replacement', () async {
      final repo = InMemoryLedgerRepository();
      await repo.replaceAll(sampleData(), undoSnapshot: 'SNAP');
      expect(
        (await repo.loadSettings())[SettingKeys.preRestoreSnapshot],
        equals('SNAP'),
      );
      expect((await repo.loadData()).accounts, hasLength(2));
    });

    test('an inconsistent restore throws and leaves data AND the earlier undo point untouched', () async {
      final repo = InMemoryLedgerRepository();
      await repo.replaceAll(sampleData(), undoSnapshot: 'FIRST');
      final broken = BackupCodec.decode(BackupCodec.encode(sampleData())).data
          .carryOver(
            // transactions that point at accounts which do not exist
            BackupData(
              accounts: [acct('only')],
              categories: [cat('c1')],
              transactions: [tx('bad', accountId: 'ghost')],
              budgets: const [],
              goals: const [],
              subscriptions: const [],
              loans: const [],
              billSplits: const [],
              assets: const [],
              templates: const [],
            ),
            ['accounts', 'transactions'],
          );
      Object? thrown;
      try {
        await repo.replaceAll(broken, undoSnapshot: 'SECOND');
      } catch (e) {
        thrown = e;
      }
      expect(thrown, isA<StateError>());
      expect(
        (await repo.loadSettings())[SettingKeys.preRestoreSnapshot],
        equals('FIRST'),
      );
      expect((await repo.loadData()).transactions, hasLength(2));
    });

    test('clearData stores the snapshot too; an empty string clears the undo point', () async {
      final repo = InMemoryLedgerRepository();
      await repo.replaceAll(sampleData());
      await repo.clearData(undoSnapshot: 'BEFORE_RESET');
      expect(
        (await repo.loadSettings())[SettingKeys.preRestoreSnapshot],
        equals('BEFORE_RESET'),
      );
      expect((await repo.loadData()).accounts, isEmpty);
      await repo.replaceAll(sampleData(), undoSnapshot: '');
      expect(
        (await repo.loadSettings())[SettingKeys.preRestoreSnapshot],
        equals(''),
      );
    });

    test(
      'omitting the snapshot leaves a previous one alone (seeding, tests)',
      () async {
        final repo = InMemoryLedgerRepository();
        await repo.setSetting(SettingKeys.preRestoreSnapshot, 'KEEP');
        await repo.replaceAll(sampleData());
        expect(
          (await repo.loadSettings())[SettingKeys.preRestoreSnapshot],
          equals('KEEP'),
        );
      },
    );
  });

  group('older backups never erase what they do not know about', () {
    test('carryOver keeps current bill splits / templates, takes the rest from the file', () {
      final file = sampleData();
      final current = sampleData().carryOver(sampleData(), const []);
      final merged = file.carryOver(current, ['billSplits', 'templates']);
      expect(merged.accounts.length, equals(file.accounts.length));
      expect(merged.currency, equals('USD'));
    });
  });

  group('restore preview text', () {
    test('shows what is inside, what gets replaced and the undo promise', () {
      final parsed = BackupCodec.decode(BackupCodec.encode(sampleData()));
      final text = RestorePreview(
        result: parsed,
        current: {'accounts': 1, 'transactions': 80},
      ).summary();
      expect(text, contains('2 accounts'));
      expect(text, contains('2 transactions'));
      expect(text, contains('1 account'));
      expect(text, contains('80 transactions'));
      expect(text, contains('REPLACE'));
      expect(text, contains('undo'));
    });

    test(
      'an older backup says that current records of missing kinds are kept',
      () {
        final j = sampleJson()
          ..remove('schemaVersion')
          ..remove('counts')
          ..remove('billSplits')
          ..remove('templates');
        final text = RestorePreview(
          result: BackupCodec.decode(asText(j)),
          current: const {},
        ).summary();
        expect(text, contains('bill splits or templates'));
        expect(text, contains('yours are kept'));
      },
    );
  });
}
