import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/core/utils/money.dart';

/// Result of evaluating a budget for the period containing "now".
class BudgetStatus {
  const BudgetStatus({
    required this.spent,
    required this.baseLimit,
    required this.carriedOver,
    required this.periodStart,
    required this.periodEnd,
  });

  /// Spent in the current period (expenses in the budget's categories).
  final double spent;

  /// The limit the user configured.
  final double baseLimit;

  /// Unspent (positive) or overspent (negative) amount brought in from earlier
  /// periods plus the opening rollover entered by the user. Zero when rollover
  /// is disabled.
  final double carriedOver;

  final DateTime periodStart;

  /// Exclusive end of the period.
  final DateTime periodEnd;

  /// Limit available this period, including carry-over.
  double get limit => Money.round2(baseLimit + carriedOver);
  double get remaining => Money.round2(limit - spent);
  bool get isOver => spent > limit;
  bool get isNear => !isOver && limit > 0 && spent >= limit * 0.8;
  double get progress =>
      isOver ? 1.0 : (limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0);

  /// Unclamped usage ratio (`spent / limit` when [limit] > 0; falls back to
  /// `(spent - carriedOver) / baseLimit` when negative rollover exhausts the
  /// effective limit so overspent budgets report >= 100% instead of `—`).
  double get usageRatio {
    final double raw;
    if (limit > 0) {
      raw = spent <= 0 ? 0.0 : spent / limit;
    } else if (baseLimit > 0) {
      final consumed = spent - carriedOver;
      raw = consumed > baseLimit ? consumed / baseLimit : 1.0;
    } else {
      raw = isOver ? 1.0 : 0.0;
    }
    if (!raw.isFinite || raw < 0) return isOver ? 1.0 : 0.0;
    return raw;
  }

  /// Unclamped percentage of the budget used (e.g. `125` when 25% over).
  int get percentUsed => (usageRatio * 100).round();
}

/// Pure budget maths (no Flutter) so it can be unit-tested.
///
/// Rollover semantics (matches the common expense-tracker behaviour):
///   carry(first period)   = opening rollover typed by the user
///   carry(next period)    = limit + carry(this period) - spent(this period)
/// so unspent money carries forward and overspending reduces the next limit.
class BudgetCalculator {
  BudgetCalculator._();

  /// Rollover history is limited to this many past periods to bound work.
  static const int maxHistoryPeriods = 120;

  static DateTime periodStart(BudgetPeriod period, DateTime d) {
    switch (period) {
      case BudgetPeriod.daily:
        return DateTime(d.year, d.month, d.day);
      case BudgetPeriod.weekly:
        // Weeks start on Monday. DateTime() normalises day overflow, which
        // stays correct across DST changes (unlike subtracting Durations).
        return DateTime(d.year, d.month, d.day - (d.weekday - 1));
      case BudgetPeriod.monthly:
        return DateTime(d.year, d.month, 1);
      case BudgetPeriod.yearly:
        return DateTime(d.year, 1, 1);
    }
  }

  static DateTime nextPeriodStart(BudgetPeriod period, DateTime start) {
    switch (period) {
      case BudgetPeriod.daily:
        return DateTime(start.year, start.month, start.day + 1);
      case BudgetPeriod.weekly:
        return DateTime(start.year, start.month, start.day + 7);
      case BudgetPeriod.monthly:
        return DateTime(start.year, start.month + 1, 1);
      case BudgetPeriod.yearly:
        return DateTime(start.year + 1, 1, 1);
    }
  }

  static bool _matches(Budget b, TransactionItem tx) =>
      tx.type == TransactionType.expense &&
      (b.categoryIds.isEmpty || b.categoryIds.contains(tx.categoryId));

  static BudgetStatus status(
    Budget budget,
    Iterable<TransactionItem> transactions, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final curStart = periodStart(budget.period, today);
    final curEnd = nextPeriodStart(budget.period, curStart);

    final relevant = transactions.where((t) => _matches(budget, t)).toList();

    var spent = 0.0;
    for (final t in relevant) {
      if (!t.date.isBefore(curStart) && t.date.isBefore(curEnd)) {
        spent += t.amount;
      }
    }

    var carry = 0.0;
    if (budget.rolloverEnabled) {
      carry = budget.rolloverAmount; // opening balance
      var first = periodStart(budget.period, budget.createdAt);

      // Bound the history we walk in O(1) (e.g. a daily budget created years ago).
      final earliest = switch (budget.period) {
        BudgetPeriod.daily => DateTime(
          curStart.year,
          curStart.month,
          curStart.day - maxHistoryPeriods,
        ),
        BudgetPeriod.weekly => DateTime(
          curStart.year,
          curStart.month,
          curStart.day - 7 * maxHistoryPeriods,
        ),
        BudgetPeriod.monthly => DateTime(
          curStart.year,
          curStart.month - maxHistoryPeriods,
          1,
        ),
        BudgetPeriod.yearly => DateTime(
          curStart.year - maxHistoryPeriods,
          1,
          1,
        ),
      };
      if (first.isBefore(earliest)) {
        first = earliest;
      }

      if (first.isBefore(curStart)) {
        final past =
            relevant
                .where(
                  (t) => !t.date.isBefore(first) && t.date.isBefore(curStart),
                )
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date));
        var idx = 0;
        var p = first;
        while (p.isBefore(curStart)) {
          final end = nextPeriodStart(budget.period, p);
          var spentInPeriod = 0.0;
          while (idx < past.length && past[idx].date.isBefore(end)) {
            spentInPeriod += past[idx].amount;
            idx++;
          }
          carry = Money.round2(budget.limitAmount + carry - spentInPeriod);
          p = end;
        }
      }
    }

    return BudgetStatus(
      spent: Money.round2(spent),
      baseLimit: budget.limitAmount,
      carriedOver: Money.round2(carry),
      periodStart: curStart,
      periodEnd: curEnd,
    );
  }
}
