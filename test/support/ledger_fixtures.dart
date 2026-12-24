import 'dart:convert';

import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

Account acct(String id, {double balance = 100, String? name}) => Account(
  id: id,
  name: name ?? 'Account $id',
  type: AccountType.bank,
  balance: balance,
  colorValue: 0xFF00897B,
  iconCode: 0xe040,
);

Category cat(String id, {bool income = false}) => Category(
  id: id,
  name: 'Category $id',
  iconCode: 0xe040,
  colorValue: 0xFF00897B,
  isIncome: income,
);

TransactionItem tx(
  String id, {
  double amount = 10,
  TransactionType type = TransactionType.expense,
  String accountId = 'a1',
  String? toAccountId,
  String categoryId = 'c1',
  DateTime? date,
  String title = 'Coffee',
}) => TransactionItem(
  id: id,
  title: title,
  amount: amount,
  type: type,
  accountId: accountId,
  toAccountId: toAccountId,
  categoryId: categoryId,
  date: date ?? DateTime(2026, 5, 4, 9, 30),
);

/// 2 accounts, 2 categories, 2 transactions: a complete, valid ledger.
BackupData sampleData() => BackupData(
  accounts: [acct('a1'), acct('a2')],
  categories: [cat('c1'), cat('c2', income: true)],
  transactions: [
    tx('t1'),
    tx('t2', amount: 25, categoryId: 'c2', type: TransactionType.income),
  ],
  budgets: const [],
  goals: const [],
  subscriptions: const [],
  loans: const [],
  billSplits: const [],
  assets: const [],
  templates: const [],
  currency: 'USD',
  currencySymbol: r'$',
);

Map<String, dynamic> sampleJson() =>
    jsonDecode(BackupCodec.encode(sampleData())) as Map<String, dynamic>;

String asText(Map<String, dynamic> json) => jsonEncode(json);
