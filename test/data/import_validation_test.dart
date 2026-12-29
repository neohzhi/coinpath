import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/import_rules.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/accounts/domain/account.dart';

void main() {
  const account = Account(
    id: 'a',
    name: 'Cash',
    type: AccountType.cash,
    balance: 0,
    colorValue: 0,
    iconCode: 0,
  );

  CsvImportResult csv(String text) => TransactionCsv.importTransactionsFromCsv(
    csvString: text,
    accounts: const [account],
    categories: const [],
  );

  test('CSV rows that would corrupt data are skipped', () {
    final bad = {
      'impossible date': 'Date,Amount\n2026-13-45,5',
      'year out of range': 'Date,Amount\n+200000-01-01,5',
      'rounds to zero': 'Date,Amount\n2026-01-01,0.001',
      'shifted columns': 'Date,Title,Amount\n2026-01-01,Room 4,2,15.00',
      'unclosed quote': 'Date,Amount,Title\n2026-01-01,5,"a\n2026-01-02,6,b',
      'huge title': 'Date,Amount,Title\n2026-01-01,5,${'A' * 501}',
      'binary': 'Date,Amount\n2026-01-01,5\u0000',
    };
    for (final e in bad.entries) {
      final result = csv(e.value);
      expect(result.transactions, isEmpty, reason: e.key);
      expect(result.skipped, isNotEmpty, reason: e.key);
    }
  });

  test('good CSV rows are kept when others are bad', () {
    final result = csv('Date,Amount\n2026-02-28,5\n2026-02-30,6\n');
    expect(result.transactions.single.amount, 5);
    expect(result.skipped.length, 1);
  });

  test('a file without both Date and Amount columns is refused', () {
    for (final text in ['Amount\n5', 'id,name,amount\n1,User 1,99.95']) {
      final result = csv(text);
      expect(result.transactions, isEmpty, reason: text);
      expect(result.skipped.single.code, CsvIssueCode.missingRequiredColumn);
      expect(result.skipped.single.column, 'Date');
    }
  });

  test('rows with an empty date are imported as today and counted', () {
    final result = csv('Date,Amount\n,5');
    expect(result.transactions.length, 1);
    expect(result.defaultedDate, 1);
  });

  test('ISO dates must exist', () {
    expect(ImportRules.parseIsoDate('2028-02-29'), DateTime(2028, 2, 29));
    expect(ImportRules.parseIsoDate('2027-02-29'), isNull);
    expect(ImportRules.parseIsoDate('2026-01-01T25:00'), isNull);
    expect(ImportRules.parseIsoDate('2026-01-01T12:00:99'), isNull);
  });

  test('a backup with an impossible value is refused', () {
    Map<String, dynamic> tx(String key, Object value) => {
      'id': 't',
      'title': 'x',
      'amount': 5,
      'type': 'expense',
      'accountId': 'a',
      'date': '2026-01-01',
      key: value,
    };
    for (final bad in [
      tx('date', '2026-13-45'),
      tx('title', 'A' * 10001),
      tx('amount', 1e13),
    ]) {
      final file = <String, dynamic>{
        for (final k in [
          'categories',
          'budgets',
          'goals',
          'subscriptions',
          'loans',
          'billSplits',
          'assets',
          'templates',
        ])
          k: <dynamic>[],
        'accounts': [account.toJson()],
        'transactions': [bad],
      };
      expect(
        () => BackupCodec.decode(jsonEncode(file)),
        throwsA(isA<FormatException>()),
      );
    }
  });
}
