import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/home_widget/domain/widget_snapshot.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/locale_config.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  final data = AppData(
    accounts: const [],
    categories: const [],
    transactions: [
      TransactionItem(
        id: '1',
        title: 'Lunch',
        amount: 12,
        type: TransactionType.expense,
        accountId: 'a',
        categoryId: 'c',
        date: DateTime(2026, 12, 20),
      ),
    ],
    budgets: const [],
    goals: const [],
    subscriptions: const [],
    loans: const [],
    billSplits: const [],
    assets: const [],
    templates: const [],
    currency: 'MYR',
    currencySymbol: 'RM',
    isPrivacyMode: false,
  );

  test('the new month is ready before the app is opened again', () {
    final map = WidgetSnapshotBuilder.buildSchedule(
      data,
      now: DateTime(2026, 12, 23),
    );
    final future = map['future']! as List;
    final next = future.single as Map;
    expect(next['from'], WidgetSnapshotBuilder.epochDay(DateTime(2027)));
    final month = (next['snapshot'] as Map)['month'] as Map;
    expect(month['key'], '2027-01');
    expect(month['expense'], contains('0.00'));
  });

  test('daily budget caps precomputed future entries', () {
    final dailyData = data.copyWith(
      budgets: [
        Budget(
          id: 'b_daily',
          name: 'Daily Coffee',
          limitAmount: 10,
          categoryIds: const [],
          period: BudgetPeriod.daily,
          createdAt: DateTime(2026, 12, 1),
        ),
      ],
    );
    final map = WidgetSnapshotBuilder.buildSchedule(
      dailyData,
      now: DateTime(2026, 12, 10),
    );
    final future = map['future']! as List;
    expect(future.length, lessThanOrEqualTo(5));
  });

  test('future snapshots preserve locale and localized month labels', () {
    const locale = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    final l10n = lookupSafeAppLocalizations(locale);
    final map = WidgetSnapshotBuilder.buildSchedule(
      data,
      now: DateTime(2026, 12, 23),
      locale: locale,
      l10n: l10n,
    );
    final next = ((map['future']! as List).single as Map)['snapshot'] as Map;
    expect(next['locale'], 'zh-Hans');
    final expectedMonth = DateText.monthShort(
      DateTime(2027, 1),
      locale: 'zh-Hans',
    );
    expect((next['month'] as Map)['label'], expectedMonth);
    expect(
      (next['labels'] as Map)['spentMonth'],
      l10n.widgetSpentMonth(expectedMonth),
    );
  });
}
