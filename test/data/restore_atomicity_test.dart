import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/state/restore_preview.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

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
      final base = sampleData();
      final file = BackupData(
        accounts: [acct('f1', name: 'File Account')],
        categories: base.categories,
        transactions: [tx('ft1', accountId: 'f1')],
        budgets: const [],
        goals: const [],
        subscriptions: const [],
        loans: const [],
        billSplits: const [],
        assets: const [],
        templates: const [],
        currency: 'EUR',
        currencySymbol: '€',
      );
      final keptSplit = BillSplit(
        id: 'bs1',
        title: 'Dinner',
        totalAmount: 40,
        createdAt: DateTime(2026, 11, 1),
        participants: const [
          BillParticipant(id: 'p1', name: 'Alex', amountOwed: 20),
        ],
      );
      const keptTemplate = TransactionTemplate(
        id: 'tpl1',
        name: 'Morning Coffee',
        title: 'Coffee',
        amount: 4.5,
        type: TransactionType.expense,
        accountId: 'a1',
        categoryId: 'c1',
      );
      final current = BackupData(
        accounts: base.accounts,
        categories: base.categories,
        transactions: base.transactions,
        budgets: const [],
        goals: const [],
        subscriptions: const [],
        loans: const [],
        billSplits: [keptSplit],
        assets: const [],
        templates: [keptTemplate],
        currency: 'USD',
        currencySymbol: r'$',
      );

      final merged = file.carryOver(current, const ['billSplits', 'templates']);
      expect(merged.accounts.map((a) => a.id), equals(['f1']));
      expect(merged.currency, equals('EUR'));
      expect(merged.billSplits.map((b) => b.id), equals(['bs1']));
      expect(merged.templates.map((t) => t.id), equals(['tpl1']));
    });
  });

  group('restore preview text', () {
    setUpAll(() async => initializeDateFormatting());

    test('shows what is inside, what gets replaced and the undo promise', () {
      final parsed = BackupCodec.decode(BackupCodec.encode(sampleData()));
      final text = RestorePreview(
        result: parsed,
        current: {'accounts': 1, 'transactions': 80},
      ).summaryLocalized(lookupSafeAppLocalizations(const Locale('en')), 'en');
      expect(text, contains('2 accounts'));
      expect(text, contains('2 transactions'));
      expect(text, contains('1 account'));
      expect(text, contains('80 transactions'));
      expect(text, contains('REPLACE'));
      expect(text, contains('undo'));

      final ms = RestorePreview(
        result: parsed,
        current: {'accounts': 1, 'transactions': 80},
      ).summaryLocalized(lookupSafeAppLocalizations(const Locale('ms')), 'ms');
      expect(ms, isNot(text));
      expect(ms, isNotEmpty);
    });
  });
}
