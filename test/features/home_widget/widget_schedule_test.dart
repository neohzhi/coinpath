import 'package:flutter_test/flutter_test.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/home_widget/domain/widget_snapshot.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

void main() {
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
}
