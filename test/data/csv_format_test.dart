import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/data/transaction_csv.dart';

const _acc = [
  Account(
    id: 'a1',
    name: 'Checking',
    type: AccountType.bank,
    balance: 0,
    colorValue: 0,
    iconCode: 0,
  ),
  Account(
    id: 'a2',
    name: 'Savings',
    type: AccountType.savings,
    balance: 0,
    colorValue: 0,
    iconCode: 0,
  ),
];
const _cat = [
  Category(id: 'c_food', name: 'Food', iconCode: 0, colorValue: 0),
  Category(
    id: 'c_sal',
    name: 'Salary',
    iconCode: 0,
    colorValue: 0,
    isIncome: true,
  ),
];

CsvImportResult imp(String csv) => TransactionCsv.importTransactionsFromCsv(
  csvString: csv,
  accounts: _acc,
  categories: _cat,
);

void main() {
  group('parseCsv', () {
    test('quotes, escaped quotes, embedded newlines', () {
      final rows = TransactionCsv.parseCsv(
        'a,"b ""x"" c","line1\nline2"\r\n1,2,3\r\n',
      );
      expect(rows, [
        ['a', 'b "x" c', 'line1\nline2'],
        ['1', '2', '3'],
      ]);
    });
    test('BOM, CR-only endings and blank lines', () {
      expect(TransactionCsv.parseCsv('\uFEFFa,b\r1,2\r\r3,4'), [
        ['a', 'b'],
        ['1', '2'],
        ['3', '4'],
      ]);
    });
    test('semicolon delimiter (common in EU Excel exports)', () {
      expect(TransactionCsv.parseCsv('a;b;c\n1;2,5;3'), [
        ['a', 'b', 'c'],
        ['1', '2,5', '3'],
      ]);
    });
    test('a quote in the middle of an unquoted field is literal', () {
      expect(TransactionCsv.parseCsv('5" pipe,x'), [
        ['5" pipe', 'x'],
      ]);
    });
  });

  group('round trip', () {
    test('export -> import preserves multi-line notes, commas, quotes, tags, transfers', () {
      final original = [
        TransactionItem(
          id: 't1',
          title: 'Lunch, with "friends"',
          amount: 12.5,
          type: TransactionType.expense,
          accountId: 'a1',
          categoryId: 'c_food',
          date: DateTime(2026, 11, 3, 13, 45),
          notes: 'line one\nline two',
          tags: const ['team', 'fun'],
          person: 'Alex',
          place: 'Cafe',
        ),
        TransactionItem(
          id: 't2',
          title: 'Move to savings',
          amount: 500,
          type: TransactionType.transfer,
          accountId: 'a1',
          toAccountId: 'a2',
          categoryId: 'c_food',
          date: DateTime(2026, 11, 2, 9, 0),
        ),
        TransactionItem(
          id: 't3',
          title: 'Pay',
          amount: 3000,
          type: TransactionType.income,
          accountId: 'a1',
          categoryId: 'c_sal',
          date: DateTime(2026, 11, 1, 8, 30),
        ),
      ];
      final csv = TransactionCsv.exportTransactionsToCsv(
        transactions: original,
        accounts: _acc,
        categories: _cat,
      );
      final r = imp(csv);
      expect(r.skipped, isEmpty);
      expect(r.transactions.length, 3);

      final a = r.transactions[0];
      expect(a.title, 'Lunch, with "friends"');
      expect(a.notes, 'line one\nline two');
      expect(a.tags, ['team', 'fun']);
      expect(a.person, 'Alex');
      expect(a.date, DateTime(2026, 11, 3, 13, 45));
      expect(a.amount, 12.5);
      expect(a.accountId, 'a1');

      final b = r.transactions[1];
      expect(b.type, TransactionType.transfer);
      expect(b.toAccountId, 'a2');

      final c = r.transactions[2];
      expect(c.type, TransactionType.income);
      expect(c.categoryId, 'c_sal');
    });
  });

  group('CSV injection', () {
    test('export neutralises formulas and import restores the text', () {
      final tx = [
        TransactionItem(
          id: 'x',
          title: '=HYPERLINK("http://evil","click")',
          amount: 1,
          type: TransactionType.expense,
          accountId: 'a1',
          categoryId: 'c_food',
          date: DateTime(2026, 1, 1),
          notes: '-2+3',
        ),
      ];
      final csv = TransactionCsv.exportTransactionsToCsv(
        transactions: tx,
        accounts: _acc,
        categories: _cat,
      );
      expect(csv.contains(",=HYPERLINK"), isFalse);
      expect(csv.contains("'=HYPERLINK"), isTrue);
      final back = imp(csv).transactions.single;
      expect(back.title, '=HYPERLINK("http://evil","click")');
      expect(back.notes, '-2+3');
    });
  });

  group('import validation', () {
    test(
      'zero / non-numeric amounts are skipped and reported, not imported as 0',
      () {
        final r = imp('title,amount,date\nOk,5,\nBad,abc,\nZero,0,\n');
        expect(r.transactions.length, 1);
        expect(r.skipped.length, 2);
        expect(r.skipped.first.code, CsvIssueCode.invalidAmount);
        expect(r.skipped.first.row, 3);
      },
    );
    test('transfer without a valid destination is skipped (would corrupt balances)', () {
      final r = imp(
        'date,title,amount,type,account,toaccount\n,T,10,transfer,Checking,Nowhere\n,U,10,transfer,Checking,Checking\n,V,10,transfer,Checking,Savings',
      );
      expect(r.transactions.length, 1);
      expect(r.transactions.single.toAccountId, 'a2');
      expect(r.skipped.length, 2);
    });
    test('unknown account / category fall back and are counted', () {
      final r = imp(
        'date,title,amount,type,account,category\n,A,5,expense,Mystery,Nothing\n,B,5,income,Mystery,Nothing',
      );
      expect(r.defaultedAccount, 2);
      expect(r.defaultedCategory, 2);
      expect(r.transactions[0].categoryId, 'c_food'); // first EXPENSE category
      expect(r.transactions[1].categoryId, 'c_sal'); // first INCOME category
      expect(r.transactions[0].accountId, 'a1');
    });
    test('European amounts, day-first dates, and amounts with symbols', () {
      final r = imp(
        'title;amount;date\nRent;1.250,50;31/12/2026\nFee;\$3,5;05-01-2026',
      );
      expect(r.transactions[0].amount, 1250.5);
      expect(r.transactions[0].date, DateTime(2026, 12, 31));
      expect(r.transactions[1].amount, 3.5);
      expect(r.transactions[1].date, DateTime(2026, 1, 5));
    });
    test('invalid calendar date is reported', () {
      final r = imp('title,amount,date\nX,5,31/02/2026');
      expect(r.transactions, isEmpty);
      expect(r.skipped.length, 1);
    });
    test('negative amounts are stored as positive magnitudes', () {
      expect(
        imp('date,title,amount\n,X,-45.00').transactions.single.amount,
        45.0,
      );
    });
    test('no accounts -> clear message, no crash', () {
      final r = TransactionCsv.importTransactionsFromCsv(
        csvString: 'date,title,amount\n,X,5',
        accounts: const [],
        categories: _cat,
      );
      expect(r.transactions, isEmpty);
      expect(r.skipped.length, 1);
      expect(r.skipped.single.code, CsvIssueCode.noAccounts);
    });
    test('header only / empty', () {
      expect(imp('title,amount').transactions, isEmpty);
      expect(imp('').transactions, isEmpty);
    });
  });
}
