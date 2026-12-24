import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/analytics/data/pdf_report_service.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

void main() {
  // The report reads its fonts from the asset bundle.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chunks 45 accounts without TooManyPagesException and handles JPY & transfers', () async {
    final accounts = [
      for (var i = 0; i < 45; i++)
        Account(
          id: 'a$i',
          name: 'Account $i',
          type: AccountType.bank,
          balance: i == 0 ? -1200 : i * 100.0,
          colorValue: 0xFF00897B,
          iconCode: 0,
        ),
    ];
    final categories = [
      const Category(id: 'c1', name: 'Food', iconCode: 0, colorValue: 0),
    ];
    final txs = [
      TransactionItem(
        id: 't1',
        title: 'Dinner',
        amount: 3500,
        type: TransactionType.expense,
        accountId: 'a0',
        categoryId: 'c1',
        date: DateTime(2026, 11, 10),
      ),
      TransactionItem(
        id: 't2',
        title: 'Move',
        amount: 1000,
        type: TransactionType.transfer,
        accountId: 'a0',
        toAccountId: 'a1',
        categoryId: 'c1',
        date: DateTime(2026, 11, 11),
      ),
    ];

    final bytes = await PdfReportService.generateFinancialReport(
      transactions: txs,
      accounts: accounts,
      categories: categories,
      currencySymbol: '¥',
      currencyCode: 'JPY',
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 30),
    );
    expect(bytes.length, greaterThan(1000));
  });

  test(
    'very long and multilingual descriptions still produce a report',
    () async {
      final bytes = await PdfReportService.generateFinancialReport(
        transactions: [
          TransactionItem(
            id: 't1',
            title: 'Kai\u2019s \u5348\u996d ${'word ' * 2000}\n' * 2,
            amount: 1,
            type: TransactionType.expense,
            accountId: 'a0',
            categoryId: 'c1',
            date: DateTime(2026, 11, 10),
          ),
        ],
        accounts: const [],
        categories: const [],
        currencySymbol: 'RM',
        currencyCode: 'MYR',
      );
      expect(bytes.length, greaterThan(1000));
    },
  );
}
