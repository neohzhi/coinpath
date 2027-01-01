import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/home_widget/domain/widget_snapshot.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/locale_config.dart';

Account _acct(String id, double balance, {bool excluded = false}) => Account(
  id: id,
  name: id,
  type: AccountType.bank,
  balance: balance,
  colorValue: 0,
  iconCode: 0,
  isExcludedFromTotal: excluded,
);

Category _cat(String id) =>
    Category(id: id, name: id, iconCode: 0, colorValue: 0);

TransactionItem _tx(
  String id,
  double amount,
  TransactionType type,
  DateTime d,
) => TransactionItem(
  id: id,
  title: id,
  amount: amount,
  type: type,
  accountId: 'a1',
  categoryId: 'c1',
  date: d,
);

Budget _budget(
  String id,
  String name,
  double limit, {
  List<String> cats = const [],
}) => Budget(
  id: id,
  name: name,
  limitAmount: limit,
  categoryIds: cats,
  createdAt: DateTime(2026, 1, 1),
  rolloverEnabled: false,
);

Subscription _sub(
  String id,
  String name,
  double amount,
  int day, {
  bool active = true,
}) => Subscription(
  id: id,
  name: name,
  amount: amount,
  cycle: BillingCycle.monthly,
  billingDay: day,
  categoryId: 'c1',
  accountId: 'a1',
  isActive: active,
);

void main() {
  setUpAll(() async => initializeDateFormatting());

  final now = DateTime(2026, 11, 18, 10);

  AppData sample({bool privacy = false}) => AppData(
    accounts: [_acct('a1', 1234.5), _acct('a2', -300, excluded: true)],
    categories: [_cat('c1')],
    currency: 'MYR',
    currencySymbol: 'RM',
    isPrivacyMode: privacy,
    transactions: [
      _tx('i', 2000, TransactionType.income, DateTime(2026, 11, 2)),
      _tx('e1', 90, TransactionType.expense, DateTime(2026, 11, 3)),
      _tx('e2', 10, TransactionType.expense, DateTime(2026, 10, 30)),
    ],
    budgets: [
      _budget('b1', 'Food', 100),
      _budget('b2', 'Fun', 1000),
      _budget('b3', 'Tiny', 50, cats: ['zzz']),
      _budget('b4', 'Extra', 50, cats: ['zzz']),
    ],
    subscriptions: [
      _sub('s1', 'Netflix', 55, 20),
      _sub('s2', 'Gym', 99, 19),
      _sub('s3', 'Far', 9, 30),
      _sub('s4', 'Off', 9, 18, active: false),
    ],
    templates: [
      const TransactionTemplate(
        id: 't0',
        name: 'Broken',
        title: 'x',
        amount: 5,
        type: TransactionType.expense,
        accountId: 'gone',
        categoryId: 'c1',
      ),
      const TransactionTemplate(
        id: 't1',
        name: 'Coffee',
        title: 'Coffee',
        amount: 5,
        type: TransactionType.expense,
        accountId: 'a1',
        categoryId: 'c1',
      ),
    ],
  );

  Map<String, Object?> build(AppData d) =>
      WidgetSnapshotBuilder.buildMap(d, now: now);

  test(
    'balance ignores accounts excluded from the total, formatted like the app',
    () {
      expect((build(sample())['balance'] as Map)['text'], 'RM1,234.50');
    },
  );

  test('month totals count only the current month', () {
    final month = build(sample())['month'] as Map;
    expect(month['income'], 'RM2,000.00');
    expect(month['expense'], 'RM90.00');
    expect(month['key'], '2026-11');
    expect(month['net'], '+RM1,910.00');
    expect(month['netNegative'], isFalse);
    expect(month['label'], 'Nov');
  });

  test('budgets: worst first, all of them while under the cap, count kept', () {
    final m = build(sample());
    final b = (m['budgets'] as List).cast<Map<Object?, Object?>>();
    expect(b, hasLength(4));
    expect(m['budgetCount'], 4);
    expect(b.first['name'], 'Food');
    expect(b.first['state'], 'near');
    expect(b.first['pct'], 90);
    expect(b.first['left'], 'RM10.00 left');
    expect(
      b.first['endEpochDay'],
      WidgetSnapshotBuilder.epochDay(DateTime(2026, 12, 1)),
    );
  });

  test('budgets: capped at maxBudgets, real count kept', () {
    final many = AppData(
      budgets: [for (var i = 0; i < 15; i++) _budget('b$i', 'B$i', 100)],
    );
    final m = build(many);
    expect((m['budgets'] as List), hasLength(WidgetSnapshotBuilder.maxBudgets));
    expect(m['budgetCount'], 15);
  });

  test('next bill: soonest active one inside the look-ahead window', () {
    final bill = build(sample())['nextBill'] as Map;
    expect(bill['name'], 'Gym');
    expect(
      bill['dueEpochDay'],
      WidgetSnapshotBuilder.epochDay(DateTime(2026, 11, 19)),
    );
  });

  test('snapshot omits unused template metadata', () {
    expect(build(sample()).containsKey('template'), isFalse);
  });

  test('privacy mode never writes real amounts or the balance sign', () {
    final map = build(sample(privacy: true));
    final json = jsonEncode(map);
    expect(json, isNot(contains('1,234')));
    expect(json, isNot(contains('2,000')));
    expect(json, isNot(contains('99.00')));
    expect(json, contains(WidgetSnapshotBuilder.hiddenAmount));
    expect((map['balance'] as Map)['negative'], isFalse);
  });

  test('zero-decimal currency and negative balance', () {
    final map = build(
      AppData(
        accounts: [_acct('a', -1500.4)],
        currency: 'JPY',
        currencySymbol: '¥',
      ),
    );
    expect((map['balance'] as Map)['text'], '-¥1,500');
    expect((map['balance'] as Map)['negative'], isTrue);
  });

  test('carries the app theme setting so the widget can follow it', () {
    expect(build(sample())['theme'], 'system');
    expect(build(AppData(themeMode: AppThemeMode.dark))['theme'], 'dark');
  });

  test('empty data produces an empty but valid snapshot', () {
    final map = build(AppData());
    expect(map['v'], WidgetSnapshotBuilder.schemaVersion);
    expect(map['budgets'] as List, isEmpty);
    expect(map['nextBill'], isNull);
    expect(map.containsKey('template'), isFalse);
  });

  test('rollover deficit budget (limit <= 0, spent == 0) sorts ahead of healthy budgets', () {
    final deficit = Budget(
      id: 'b_def',
      name: 'Deficit',
      limitAmount: 100,
      rolloverEnabled: true,
      rolloverAmount: -150,
      categoryIds: const ['c1'],
      createdAt: DateTime(2026, 11, 1),
    );
    final healthy = Budget(
      id: 'b_ok',
      name: 'Healthy',
      limitAmount: 200,
      rolloverEnabled: false,
      categoryIds: const ['c2'],
      createdAt: DateTime(2026, 11, 1),
    );
    final map = build(
      AppData(
        accounts: [_acct('a', 1000)],
        budgets: [healthy, deficit],
        transactions: [
          TransactionItem(
            id: 't1',
            title: 'Snack',
            amount: 20,
            type: TransactionType.expense,
            accountId: 'a',
            categoryId: 'c2',
            date: DateTime(2026, 11, 10),
          ),
        ],
      ),
    );
    final budgets = map['budgets'] as List;
    expect((budgets.first as Map)['name'], 'Deficit');
    expect((budgets.first as Map)['state'], 'over');
    expect((budgets.first as Map)['pct'], 150);
  });

  test('overspent budgets keep uncapped pct above 100 in widget snapshot', () {
    final map = build(
      AppData(
        accounts: [_acct('a', 1000)],
        budgets: [_budget('b1', 'Dining', 100)],
        transactions: [
          TransactionItem(
            id: 't1',
            title: 'Dinner',
            amount: 125,
            type: TransactionType.expense,
            accountId: 'a',
            categoryId: 'c1',
            date: DateTime(2026, 11, 10),
          ),
        ],
      ),
    );
    final budgets = map['budgets'] as List;
    expect((budgets.first as Map)['state'], 'over');
    expect((budgets.first as Map)['pct'], 125);
  });

  test('localizes month label, budget left/over, labels, and nextBillByDays across all 5 locales', () {
    for (final locale in kSupportedLocales) {
      final tag = locale.toLanguageTag();
      final l10n = lookupSafeAppLocalizations(locale);
      final map = WidgetSnapshotBuilder.buildMap(
        sample(),
        now: now,
        locale: locale,
        l10n: l10n,
      );
      expect(map['locale'], tag);
      final month = map['month'] as Map;
      expect(month['label'], DateText.monthShort(now, locale: tag));
      final labels = map['labels'] as Map;
      expect(labels['expense'], l10n.widgetExpense);
      expect(labels['templates'], l10n.widgetTemplates);
      expect(
        labels['incomeMonth'],
        l10n.widgetIncomeMonth(month['label'] as String),
      );
      final byDays = (labels['nextBillByDays'] as List).cast<String>();
      expect(byDays, hasLength(WidgetSnapshotBuilder.billLookaheadDays + 1));
      expect(byDays.first, contains(l10n.widgetRelativeToday));
      expect(byDays[1], contains(l10n.widgetRelativeTomorrow));
      expect(byDays[3], contains(l10n.widgetRelativeInDays(3)));

      final b = (map['budgets'] as List).cast<Map<Object?, Object?>>();
      expect(b.first['left'], contains(l10n.widgetBudgetLeft('').trim()));
    }
  });

  test('privacy mode masks amounts inside nextBillByDays and budget left', () {
    final map = WidgetSnapshotBuilder.buildMap(
      sample(privacy: true),
      now: now,
      locale: const Locale('ms'),
    );
    final json = jsonEncode(map);
    expect(json, isNot(contains('99.00')));
    expect(json, isNot(contains('1,234')));
    final labels = map['labels'] as Map;
    for (final line in (labels['nextBillByDays'] as List).cast<String>()) {
      expect(line, contains(WidgetSnapshotBuilder.hiddenAmount));
    }
  });
}
