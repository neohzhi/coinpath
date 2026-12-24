import 'package:flutter_test/flutter_test.dart';
import 'package:coinpath/data/import_preview.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

TransactionItem _tx(TransactionType type, double amount, int day) =>
    TransactionItem(
      id: '',
      title: 't',
      amount: amount,
      type: type,
      accountId: 'a',
      categoryId: 'c',
      date: DateTime(2026, 1, day),
    );

void main() {
  test('totals each type separately and spans the dates', () {
    final p = ImportPreview([
      _tx(TransactionType.expense, 0.1, 5),
      _tx(TransactionType.expense, 0.2, 2),
      _tx(TransactionType.income, 10, 9),
    ]);
    expect(p.total(TransactionType.expense), 0.3);
    expect(p.total(TransactionType.income), 10);
    expect(p.first, DateTime(2026, 1, 2));
    expect(p.last, DateTime(2026, 1, 9));
  });

  test('warns about files that do not look like a ledger', () {
    expect(
      ImportPreview.warningFor(['invoiceno', 'date', 'amount']),
      isNotNull,
    );
    expect(ImportPreview.warningFor(['date', 'amount']), isNotNull);
    expect(ImportPreview.warningFor(['date', 'amount', 'category']), isNull);
  });
}
