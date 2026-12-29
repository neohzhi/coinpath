import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/capture/domain/capture_review.dart';
import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

final _noon = DateTime(2026, 12, 29, 12);

CapturedExpense _capture({
  String id = '1',
  String appId = 'bank',
  String? merchant = 'Mart',
  double amount = 12.5,
  String currency = 'MYR',
  DateTime? time,
  bool newApp = false,
}) => CapturedExpense(
  id: id,
  appId: appId,
  app: 'Bank',
  amount: amount,
  currency: currency,
  time: time ?? _noon,
  merchant: merchant,
  needsAppApproval: newApp,
);

TransactionItem _past({
  String title = 'Mart',
  double amount = 3,
  String category = 'food',
  String account = 'card',
  DateTime? date,
}) => TransactionItem(
  id: 't',
  title: title,
  amount: amount,
  type: TransactionType.expense,
  accountId: account,
  categoryId: category,
  date: date ?? DateTime(2026, 12, 1),
);

List<ReviewItem> _build(
  List<CapturedExpense> pending, {
  List<TransactionItem> ledger = const [],
  List<String> accounts = const ['cash', 'card'],
  bool hidden = false,
  int decimals = 2,
  Map<String, ReviewChoice> picks = const {},
}) => buildReviewItems(
  pending: pending,
  transactions: ledger,
  expenseCategoryIds: {'food', 'fuel'},
  accountIds: accounts,
  currencyCode: 'MYR',
  decimals: decimals,
  amountsHidden: hidden,
  picks: picks,
);

void main() {
  test('a known merchant is ready with its latest category and account', () {
    final item = _build(
      [_capture()],
      ledger: [
        _past(category: 'fuel', date: DateTime(2026, 11, 1)),
        _past(title: ' mart '),
      ],
    ).single;
    expect(item.block, null);
    expect(item.choice.categoryId, 'food');
    final saved = item.toTransaction()!;
    expect(saved.id, 'cap_1');
    expect(saved.accountId, 'card');
    expect(saved.amount, 12.5);
  });

  test('an unknown merchant needs a category, then an account', () {
    expect(_build([_capture()]).single.block, ReviewBlock.missingCategory);
    final picked = _build(
      [_capture()],
      picks: {'1': (categoryId: 'food', accountId: null)},
    ).single;
    expect(picked.block, ReviewBlock.missingAccount);
    expect(picked.toTransaction(), null);
  });

  test('a single account is chosen automatically', () {
    final item = _build([_capture()], accounts: ['cash']).single;
    expect(item.choice.accountId, 'cash');
  });

  test('an app name is never matched against history', () {
    final item = _build(
      [_capture(merchant: null)],
      ledger: [_past(title: 'Bank')],
    ).single;
    expect(item.choice.categoryId, null);
  });

  test('deleted categories and accounts are not used', () {
    final item = _build(
      [_capture()],
      ledger: [_past(category: 'gone', account: 'gone')],
      picks: {'1': (categoryId: 'gone', accountId: 'gone')},
    ).single;
    expect(item.choice.categoryId, null);
    expect(item.choice.accountId, null);
  });

  test('privacy mode blocks saving', () {
    final item = _build([_capture()], ledger: [_past()], hidden: true).single;
    expect(item.block, ReviewBlock.hiddenAmount);
    expect(item.possibleDuplicate, false);
  });

  test('privacy mode still reports a possible duplicate', () {
    final item = _build(
      [_capture()],
      ledger: [_past(amount: 12.5, date: _noon)],
      hidden: true,
    ).single;
    expect(item.possibleDuplicate, true);
  });

  test('another currency or a zero after rounding needs an amount', () {
    expect(
      _build([_capture(currency: 'USD')]).single.block,
      ReviewBlock.needsAmount,
    );
    expect(
      _build([_capture(amount: 0.2)], decimals: 0).single.block,
      ReviewBlock.needsAmount,
    );
  });

  test('the same amount already recorded that day is flagged', () {
    final item = _build(
      [_capture()],
      ledger: [_past(amount: 12.5, date: _noon)],
    );
    expect(item.single.block, ReviewBlock.possibleDuplicate);
  });

  test('a bank and wallet pair is flagged on both', () {
    final items = _build(
      [
        _capture(),
        _capture(
          id: '2',
          appId: 'wallet',
          time: _noon.add(const Duration(minutes: 2)),
        ),
      ],
      ledger: [_past()],
    );
    expect(items.map((i) => i.block).toSet(), {ReviewBlock.possibleDuplicate});
  });

  test('two payments from one app are not a pair', () {
    final items = _build([_capture(), _capture(id: '2')], ledger: [_past()]);
    expect(items.every((i) => i.canBulkSave), true);
  });

  test('a new app can be saved but never in bulk', () {
    final item = _build([_capture(newApp: true)], ledger: [_past()]).single;
    expect(item.canSave, true);
    expect(item.canBulkSave, false);
  });
}
