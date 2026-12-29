import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/budgets/domain/budget_calculator.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Builds the one JSON document that the Android / iOS home-screen widgets read.
///
/// Design rules (see WIDGET_PLAN.md):
///  * **One key, one document.** The widget never sees half-updated data.
///  * **Pre-formatted money.** Text is formatted here with the same rules as
///    [MoneyFormat], so the widget can never disagree with the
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

  /// How far ahead later states are precomputed, so the widgets roll over to a
  /// new day, month or budget period while the app stays closed.
  static const int horizonDays = 35;

  /// Daily budgets roll over every day; cap precomputed future entries so a
  /// single daily budget never expands 36 synchronous rebuilds on the UI thread.
  static const int maxDailyHorizonDays = 3;

  /// Shown instead of any amount while Privacy Mode is on.
  static const String hiddenAmount = '••••••';

  /// The JSON string handed to the platform layer.
  static String build(
    AppData data, {
    DateTime? now,
    Locale? locale,
    AppLocalizations? l10n,
  }) => jsonEncode(
    buildSchedule(data, now: now ?? DateTime.now(), locale: locale, l10n: l10n),
  );

  /// Today's state plus `future`: each later state and the day it starts.
  static Map<String, Object?> buildSchedule(
    AppData data, {
    required DateTime now,
    Locale? locale,
    AppLocalizations? l10n,
  }) {
    final root = buildMap(data, now: now, locale: locale, l10n: l10n);
    final future = <Map<String, Object?>>[];
    var previous = jsonEncode(root);
    for (final day in _changeDays(data, now)) {
      final snapshot = buildMap(data, now: day, locale: locale, l10n: l10n);
      final encoded = jsonEncode(snapshot);
      if (encoded == previous) continue;
      previous = encoded;
      future.add({'from': epochDay(day), 'snapshot': snapshot});
    }
    return {...root, 'future': future};
  }

  /// Days within the horizon on which something shown can change, in order.
  static List<DateTime> _changeDays(AppData data, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(today.year, today.month, today.day + horizonDays);
    final days = <DateTime>{};
    void add(DateTime d) {
      if (d.isAfter(today) && !d.isAfter(end)) days.add(d);
    }

    add(DateTime(today.year, today.month + 1));
    add(DateTime(today.year, today.month + 2));
    for (final b in data.budgets) {
      final budgetEnd = b.period == BudgetPeriod.daily
          ? DateTime(today.year, today.month, today.day + maxDailyHorizonDays)
          : end;
      var start = BudgetCalculator.periodStart(b.period, today);
      while (!start.isAfter(budgetEnd)) {
        add(start);
        start = BudgetCalculator.nextPeriodStart(b.period, start);
      }
    }
    for (final s in data.subscriptions.where((s) => s.isActive)) {
      var from = today;
      while (!from.isAfter(end)) {
        final due = s.nextBillingDateFrom(from);
        add(DateTime(due.year, due.month, due.day - billLookaheadDays));
        from = DateTime(due.year, due.month, due.day + 1);
        add(from);
      }
    }
    return days.toList()..sort();
  }

  static Map<String, Object?> buildMap(
    AppData data, {
    required DateTime now,
    Locale? locale,
    AppLocalizations? l10n,
  }) {
    final resolvedLocale = resolveAppLocaleList(
      locale == null ? null : <Locale>[locale],
      kSupportedLocales,
    );
    final languageTag = resolvedLocale.toLanguageTag();
    final loc = l10n ?? lookupSafeAppLocalizations(resolvedLocale);
    final privacy = data.isPrivacyMode;
    final money = MoneyFormat(
      code: data.currency,
      symbol: data.currencySymbol,
      hidden: privacy,
      locale: languageTag,
    );
    String fmt(double amount) =>
        money.hidden ? hiddenAmount : money.format(amount);

    // ---- balance + this month (same rules as the app)
    final balance = data.accounts.totalBalance;
    double monthSum(TransactionType type) =>
        data.transactions.monthTotal(type, now);

    // ---- budgets, worst first
    final rated = <_RatedBudget>[];
    for (final b in data.budgets) {
      final status = BudgetCalculator.status(b, data.transactions, now: now);
      final limit = status.limit;
      final ratio = limit > 0
          ? status.spent / limit
          : (status.isOver ? 2.0 : 0.0);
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
                    ? loc.widgetBudgetLeft(fmt(r.status.remaining))
                    : loc.widgetBudgetOver(fmt(-r.status.remaining))),
          // Exclusive end of the budget's current period. Once today reaches
          // it, the widget knows this row is out of date.
          'endEpochDay': epochDay(r.status.periodEnd),
        },
    ];

    // ---- soonest renewal inside the look-ahead window
    Map<String, Object?>? nextBill;
    String? nextBillName;
    String? nextBillAmount;
    var bestDays = billLookaheadDays + 1;
    double bestAmount = 0;
    for (final s in data.subscriptions) {
      if (!s.isActive) continue;
      final days = s.daysUntilRenewalFrom(now);
      if (days < 0 || days > billLookaheadDays) continue;
      if (days < bestDays || (days == bestDays && s.amount > bestAmount)) {
        bestDays = days;
        bestAmount = s.amount;
        nextBillName = s.name;
        nextBillAmount = fmt(s.amount);
        nextBill = {
          'name': nextBillName,
          'dueEpochDay': epochDay(s.nextBillingDateFrom(now)),
          'amount': nextBillAmount,
        };
      }
    }

    final income = monthSum(TransactionType.income);
    final expense = monthSum(TransactionType.expense);
    final net = Money.round2(income - expense);
    final monthLabel = DateText.monthShort(now, locale: languageTag);

    return {
      'v': schemaVersion,
      'locale': languageTag,
      // The app's own Theme setting: 'system' | 'light' | 'dark'.
      'theme': data.themeMode.name,
      'privacy': privacy,
      'balance': {
        'text': fmt(balance),
        // The sign is itself a hint about the balance: hidden in privacy mode.
        'negative': !privacy && balance < 0,
      },
      'month': {
        'key': monthKey(now),
        'label': monthLabel,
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
      // Pre-localized runtime copy so ARB files stay the single source of truth.
      'labels': {
        'expense': loc.widgetExpense,
        'income': loc.widgetIncome,
        'transfer': loc.widgetTransfer,
        'templates': loc.widgetTemplates,
        'totalBalance': loc.widgetTotalBalance,
        'budgets': loc.widgetBudgetsTitle,
        'budgetNear': loc.widgetBudgetNear,
        'budgetOver': loc.widgetBudgetOverChip,
        'noBudgets': loc.widgetNoBudgets,
        'openToLoad': loc.widgetOpenToLoad,
        'newMonth': loc.widgetNewMonth,
        'newPeriod': loc.widgetNewPeriod,
        'incomeMonth': loc.widgetIncomeMonth(monthLabel),
        'spentMonth': loc.widgetSpentMonth(monthLabel),
        'netMonth': loc.widgetNetMonth(monthLabel),
        'budgetCount': loc.widgetBudgetCount(data.budgets.length),
        'moreBudgets': data.budgets.length > 1
            ? loc.widgetMoreBudgets(data.budgets.length - 1)
            : '',
        'nextBillByDays': nextBill == null
            ? null
            : [
                for (var d = 0; d <= billLookaheadDays; d++)
                  loc.widgetNextBillLine(
                    nextBillName!,
                    d == 0
                        ? loc.widgetRelativeToday
                        : (d == 1
                              ? loc.widgetRelativeTomorrow
                              : loc.widgetRelativeInDays(d)),
                    nextBillAmount!,
                  ),
              ],
      },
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
