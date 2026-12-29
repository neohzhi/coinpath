import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

import '../support/ledger_fixtures.dart';

final accounts = [acct('a1', name: 'Cash'), acct('a2', name: 'Bank')];
final categories = [cat('c1'), cat('c2', income: true)];

CsvImportResult run(String csv, {List<TransactionItem> existing = const []}) =>
    TransactionCsv.importTransactionsFromCsv(
      csvString: csv,
      accounts: accounts,
      categories: categories,
      existing: existing,
    );

void main() {
  group('duplicates', () {
    test('re-importing the app\'s own export adds nothing', () {
      final mine = [
        tx('t1'),
        tx(
          't2',
          amount: 25,
          type: TransactionType.income,
          categoryId: 'c2',
          title: 'Salary',
        ),
      ];
      final csv = TransactionCsv.exportTransactionsToCsv(
        transactions: mine,
        accounts: accounts,
        categories: categories,
      );
      final r = run(csv, existing: mine);
      expect(r.transactions, isEmpty);
      expect(r.duplicates, equals(2));
    });

    test('importing the same file twice only adds it once', () {
      const csv =
          'Date,Title,Amount,Type\n2026-05-01,Rent,500,expense\n2026-05-02,Pay,900,income\n';
      final first = run(csv);
      expect(first.transactions, hasLength(2));
      final stored = [
        for (var i = 0; i < first.transactions.length; i++)
          first.transactions[i].copyWith(id: 'n$i'),
      ];
      final second = run(csv, existing: stored);
      expect(second.transactions, isEmpty);
      expect(second.duplicates, equals(2));
    });

    test('two genuinely identical purchases in the file are NOT collapsed into one', () {
      const csv =
          'Date,Time,Title,Amount,Type\n2026-05-01,09:30,Coffee,3.50,expense\n2026-05-01,09:30,Coffee,3.50,expense\n';
      expect(run(csv).transactions, hasLength(2));
    });

    test('counts matter: file has 2 identical rows, app already has 1', () {
      const csv =
          'Date,Time,Title,Amount,Type,Account\n2026-05-01,09:30,Coffee,3.50,expense,Cash\n2026-05-01,09:30,Coffee,3.50,expense,Cash\n';
      final r = run(
        csv,
        existing: [
          tx(
            'x',
            amount: 3.5,
            date: DateTime(2026, 5, 1, 9, 30),
            title: 'Coffee',
          ),
        ],
      );
      expect(r.transactions, hasLength(1));
      expect(r.duplicates, equals(1));
    });
  });

  group('income vs expense without a Type column', () {
    test('mixed signs: negative = expense, positive = income', () {
      final r = run(
        'Date,Title,Amount\n2026-05-01,Rent,-500\n2026-05-02,Pay,900\n',
      );
      expect(r.transactions[0].type, equals(TransactionType.expense));
      expect(r.transactions[0].amount, equals(500));
      expect(r.transactions[1].type, equals(TransactionType.income));
      expect(r.signInferred, equals(2));
      expect(r.signInferenceUnavailable, isFalse);
    });

    test('all one sign: cannot tell, imported as expenses and flagged', () {
      final r = run('Date,Title,Amount\n2026-05-01,A,10\n2026-05-02,B,20\n');
      expect(
        r.transactions.every((t) => t.type == TransactionType.expense),
        isTrue,
      );
      expect(r.signInferenceUnavailable, isTrue);
      expect(r.signInferred, equals(0));
    });

    test('an explicit Type always wins over the sign', () {
      final r = run(
        'Date,Title,Amount,Type\n2026-05-01,A,-10,income\n2026-05-02,B,20,expense\n',
      );
      expect(r.transactions[0].type, equals(TransactionType.income));
      expect(r.transactions[1].type, equals(TransactionType.expense));
    });
  });

  group('limits and bad rows', () {
    test('absurd amounts are skipped', () {
      final r = run(
        'Date,Title,Amount,Type\n2026-05-01,A,99999999999999,expense\n2026-05-01,B,5,expense\n',
      );
      expect(r.transactions, hasLength(1));
      expect(r.skipped, hasLength(1));
      expect(r.skipped.first.code, CsvIssueCode.amountTooLarge);
      expect(r.skipped.first.row, 2);
    });

    test('too many rows is refused up front', () {
      final b = StringBuffer('Date,Title,Amount,Type\n');
      for (var i = 0; i < TransactionCsv.maxRows + 1; i++) {
        b.writeln('2026-05-01,Row $i,1,expense');
      }
      final r = run(b.toString());
      expect(r.transactions, isEmpty);
      expect(r.skipped.first.code, CsvIssueCode.tooManyRows);
      expect(r.skipped.first.limit, TransactionCsv.maxRows);
    });

    test('no Amount column, no accounts, transfers without destination', () {
      final missingAmount = run('Date,Title\n2026-05-01,A\n').skipped.first;
      expect(missingAmount.code, CsvIssueCode.missingRequiredColumn);
      expect(missingAmount.column, 'Amount');
      final none = TransactionCsv.importTransactionsFromCsv(
        csvString: 'Date,Title,Amount\n2026-05-01,A,5\n',
        accounts: const [],
        categories: categories,
      );
      expect(none.skipped.first.code, CsvIssueCode.noAccounts);
      final t = run(
        'Date,Title,Amount,Type,Account,To Account\n2026-05-01,Move,50,transfer,Cash,Cash\n2026-05-01,Move,50,transfer,Cash,Bank\n',
      );
      expect(t.transactions, hasLength(1));
      expect(t.skipped, hasLength(1));
      expect(t.skipped.first.code, CsvIssueCode.invalidTransferDestination);
      expect(t.skipped.first.row, 2);
    });

    test('untitled rows store empty title, deduplicate across languages, and preserve literal "Imported item"', () {
      const csv =
          'Date,Time,Title,Amount,Type,Account\n'
          '2026-05-01,09:30,,4.50,expense,Cash\n'
          '2026-05-01,10:00,Imported item,6.00,expense,Cash\n';
      final first = run(csv);
      expect(first.transactions, hasLength(2));
      expect(first.transactions[0].title, '');
      expect(first.transactions[1].title, 'Imported item');

      final stored = [
        for (var i = 0; i < first.transactions.length; i++)
          first.transactions[i].copyWith(id: 'u$i'),
      ];
      final reimported = run(csv, existing: stored);
      expect(reimported.transactions, isEmpty);
      expect(reimported.duplicates, 2);

      final exported = TransactionCsv.exportTransactionsToCsv(
        transactions: stored,
        accounts: accounts,
        categories: categories,
      );
      final reimportedExport = run(exported, existing: stored);
      expect(reimportedExport.transactions, isEmpty);
      expect(reimportedExport.duplicates, 2);
    });

    test('formula-injection guard round-trips', () {
      final csv = TransactionCsv.exportTransactionsToCsv(
        transactions: [tx('t1', title: '=SUM(A1)')],
        accounts: accounts,
        categories: categories,
      );
      expect(csv, contains("'=SUM(A1)"));
      expect(run(csv).transactions.first.title, equals('=SUM(A1)'));
    });

    test(
      'guards formula-like id and leading whitespace, and unguards names',
      () {
        final specialAccounts = [
          acct('a1', name: '+Main'),
          acct('a2', name: '-Sav'),
        ];
        final specialCats = [cat('c1').copyWith(name: '@Food')];
        final exported = TransactionCsv.exportTransactionsToCsv(
          transactions: [
            tx(
              '=HYPERLINK("x")',
              title: ' =1+1',
              accountId: 'a1',
              categoryId: 'c1',
            ),
          ],
          accounts: specialAccounts,
          categories: specialCats,
        );
        expect(exported, contains("'=HYPERLINK"));
        expect(exported, contains("' =1+1"));
        final reimported = TransactionCsv.importTransactionsFromCsv(
          csvString: exported,
          accounts: specialAccounts,
          categories: specialCats,
        );
        expect(reimported.defaultedAccount, 0);
        expect(reimported.defaultedCategory, 0);
        expect(reimported.transactions.single.title, ' =1+1');
      },
    );

    test('infers file-wide US MM/DD order and handles space before quote', () {
      const csv =
          'Date, Title, Amount, Type\n'
          '03/15/2026, "Coffee, Large", 5.00, expense\n'
          '03/05/2026, Tea, 3.00, expense\n';
      final r = run(csv);
      expect(r.transactions, hasLength(2));
      expect(r.transactions[0].date, DateTime(2026, 3, 15));
      expect(r.transactions[0].title, 'Coffee, Large');
      expect(r.transactions[1].date, DateTime(2026, 3, 5));
    });

    test(
      'ID-matched skip decrements existingCounts so identical new row imports',
      () {
        final existing = [
          tx(
            'e1',
            title: 'Coffee',
            amount: 3.5,
            date: DateTime(2026, 5, 1, 9, 30),
          ),
        ];
        const csv =
            'ID,Date,Time,Title,Amount,Type,Account\n'
            'e1,2026-05-01,09:30,Coffee,3.50,expense,Cash\n'
            ',2026-05-01,09:30,Coffee,3.50,expense,Cash\n';
        final r = run(csv, existing: existing);
        expect(r.duplicates, 1);
        expect(r.transactions, hasLength(1));
      },
    );

    test('parses non-ISO timestamps with seconds and applies Time when Date is empty', () {
      const csv =
          'Date,Time,Title,Amount,Type,Tags\n'
          '31/12/2026 14:30:45,,Lunch,12.00,expense,Work;Work\n'
          ',08:15,Coffee,4.00,expense, Morning ;Morning\n';
      final r = run(csv);
      expect(r.transactions, hasLength(2));
      expect(r.transactions[0].date, DateTime(2026, 12, 31, 14, 30, 45));
      expect(r.transactions[0].tags, ['Work']);
      expect(r.transactions[1].date.hour, 8);
      expect(r.transactions[1].date.minute, 15);
      expect(r.transactions[1].tags, ['Morning']);
    });

    test('matches same-named expense and income categories by polarity', () {
      const cats = [
        Category(
          id: 'cat_bonus_exp',
          name: 'Bonus',
          iconCode: 0,
          colorValue: 0,
          isIncome: false,
        ),
        Category(
          id: 'cat_bonus_inc',
          name: 'Bonus',
          iconCode: 0,
          colorValue: 0,
          isIncome: true,
        ),
      ];
      const csv =
          'Date,Title,Amount,Type,Category\n'
          '2026-05-01,Gift,10.00,expense,Bonus\n'
          '2026-05-02,Award,100.00,income,Bonus\n';
      final r = TransactionCsv.importTransactionsFromCsv(
        csvString: csv,
        accounts: accounts,
        categories: cats,
      );
      expect(r.transactions[0].categoryId, 'cat_bonus_exp');
      expect(r.transactions[1].categoryId, 'cat_bonus_inc');
    });
  });
}
