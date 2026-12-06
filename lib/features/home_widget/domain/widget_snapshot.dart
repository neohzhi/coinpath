import 'dart:convert';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/budgets/domain/budget_calculator.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// Builds the one JSON document that the Android / iOS home-screen widgets read.
///
/// Design rules (see WIDGET_PLAN.md):
///  * **One key, one document.** The widget never sees half-updated data.
///  * **Pre-formatted money.** Text is formatted here with the same rules as
///    `AppController.formatAmount`, so the widget can never disagree with the
///    app (currency symbol, decimals, grouping, minus sign).
///  * **Privacy by construction.** With Privacy Mode on, real amounts are never
///    written to widget storage at all; only masked text is.
///  * **Absolute dates, not "in 3 days".** The widget can be hours or days old
///    when it is drawn, so it stores due dates / period ends as epoch days and
///    recomputes "today" itself.
///
/// Pure Dart: no Flutter, no platform calls, fully unit-testable.
class WidgetSnapshotBuilder {
  WidgetSnapshotBuilder._();

  static const int schemaVersion = 1;

  /// Most budgets written to the snapshot (worst first). The Android widget
  /// shows as many as its current size has room for, so this is only a safety
  /// bound on the payload, not a design limit. (The iOS widget takes its own
  /// prefix of the list, so it is unaffected.)
  static const int maxBudgets = 12;

  /// Only bills renewing within this many days appear on the Overview widget.
  static const int billLookaheadDays = 7;

  /// Shown instead of any amount while Privacy Mode is on.
  static const String hiddenAmount = '••••••';

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// The JSON string handed to the platform layer.
  static String build(AppData data, {DateTime? now}) =>
      jsonEncode(buildMap(data, now: now ?? DateTime.now()));

  static Map<String, Object?> buildMap(AppData data, {required DateTime now}) {
    final privacy = data.isPrivacyMode;
    final decimals = AppController.decimalsFor(data.currency);

    String fmt(double amount) {
      if (privacy) return hiddenAmount;
      final body = Money.formatGrouped(amount, decimals: decimals);
      final sign = amount < 0 && amount.abs() >= 0.005 ? '-' : '';
      return '$sign${data.currencySymbol}$body';
    }

    // ---- balance + this month (same rules as AppController)
    final balance = Money.round2(
      data.accounts
          .where((a) => !a.isExcludedFromTotal)
          .fold(0.0, (s, a) => s + a.balance),
    );
    double monthSum(TransactionType type) => Money.round2(
      data.transactions
          .where(
            (t) =>
                t.type == type &&
                t.date.year == now.year &&
                t.date.month == now.month,
          )
          .fold(0.0, (s, t) => s + t.amount),
    );

    // ---- budgets, worst first
    final rated = <_RatedBudget>[];
    for (final b in data.budgets) {
      final status = BudgetCalculator.status(b, data.transactions, now: now);
      final limit = status.limit;
      final ratio = limit > 0
          ? status.spent / limit
          : (status.spent > 0 ? 2.0 : 0.0);
      rated.add(_RatedBudget(b.name, status, ratio));
    }
    rated.sort((a, b) {
      final c = b.ratio.compareTo(a.ratio);
      return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    final budgets = <Map<String, Object?>>[
      for (final r in rated.take(maxBudgets))
        {
          'name': r.name,
          'pct': (r.status.progress * 100).toInt(),
          'state': r.status.isOver ? 'over' : (r.status.isNear ? 'near' : 'ok'),
          'left': privacy
              ? hiddenAmount
              : (r.status.remaining >= 0
                    ? '${fmt(r.status.remaining)} left'
                    : '${fmt(-r.status.remaining)} over'),
          // Exclusive end of the budget's current period. Once today reaches
          // it, the widget knows this row is out of date.
          'endEpochDay': epochDay(r.status.periodEnd),
        },
    ];

    // ---- soonest renewal inside the look-ahead window
    Map<String, Object?>? nextBill;
    var bestDays = billLookaheadDays + 1;
    double bestAmount = 0;
    for (final s in data.subscriptions) {
      if (!s.isActive) continue;
      final days = s.daysUntilRenewalFrom(now);
      if (days < 0 || days > billLookaheadDays) continue;
      if (days < bestDays || (days == bestDays && s.amount > bestAmount)) {
        bestDays = days;
        bestAmount = s.amount;
        nextBill = {
          'name': s.name,
          'dueEpochDay': epochDay(s.nextBillingDateFrom(now)),
          'amount': fmt(s.amount),
        };
      }
    }

    // ---- first template that can actually be logged
    Map<String, Object?>? template;
    for (final t in data.templates) {
      final issues = templateIssues(
        t,
        accounts: data.accounts,
        categories: data.categories,
      );
      if (issues.isEmpty) {
        template = {'id': t.id, 'name': t.name};
        break;
      }
    }

    final income = monthSum(TransactionType.income);
    final expense = monthSum(TransactionType.expense);
    final net = Money.round2(income - expense);

    return {
      'v': schemaVersion,
      // The app's own Theme setting: 'system' | 'light' | 'dark'. The widget
      // follows it, so it matches the app even when the phone's theme differs.
      'theme': data.themeMode.name,
      'privacy': privacy,
      'balance': {
        'text': fmt(balance),
        // The sign is itself a hint about the balance: hidden in privacy mode.
        'negative': !privacy && balance < 0,
      },
      'month': {
        'key': monthKey(now),
        'label': _months[now.month - 1],
        'income': fmt(income),
        'expense': fmt(expense),
        // Income minus spending this month, with an explicit "+" so a gain
        // and a loss read differently at a glance. Hidden in privacy mode.
        'net': privacy ? hiddenAmount : '${net > 0 ? '+' : ''}${fmt(net)}',
        'netNegative': !privacy && net < 0,
      },
      'nextBill': nextBill,
      'budgets': budgets,
      'budgetCount': data.budgets.length,
      'template': template,
    };
  }

  /// "2026-11". The widget compares it with its own current month.
  static String monthKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

  /// Days since 1970-01-01 of the *calendar date* (time of day and time zone
  /// offset ignored), so Dart and the native side agree on "today".
  static int epochDay(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

class _RatedBudget {
  _RatedBudget(this.name, this.status, this.ratio);
  final String name;
  final BudgetStatus status;
  final double ratio;
}
