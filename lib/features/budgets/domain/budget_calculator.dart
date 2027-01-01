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

  double get _safeSpent => spent.isFinite ? Money.round2(spent) : 0.0;
  double get _safeBaseLimit =>
      baseLimit.isFinite ? Money.round2(baseLimit) : 0.0;
  double get _safeCarriedOver =>
      carriedOver.isFinite ? Money.round2(carriedOver) : 0.0;

  /// Limit available this period for new spending, including carry-over.
  double get limit => Money.round2(_safeBaseLimit + _safeCarriedOver);

  /// Overspending carried in from earlier periods (always >= 0).
  double get carriedInOverspend =>
      _safeCarriedOver < 0 ? Money.round2(-_safeCarriedOver) : 0.0;

  /// Total budget consumption this period: current spending plus any
  /// carried-in overspending from earlier periods.
  double get effectiveSpent => Money.round2(_safeSpent + carriedInOverspend);

  /// Limit used as the denominator for progress and percentage: adds positive
  /// carry-over to [baseLimit], while negative carry-over counts toward
  /// [effectiveSpent] instead of shrinking this value.
  double get totalLimit => _safeCarriedOver > 0
      ? Money.round2(_safeBaseLimit + _safeCarriedOver)
      : _safeBaseLimit;

  double get remaining => Money.round2(limit - _safeSpent);
  bool get isOver => remaining < 0;

  bool get isNear {
    if (isOver || totalLimit <= 0 || effectiveSpent <= 0) return false;
    if (totalLimit > 1e14 || effectiveSpent > 1e14) {
      return effectiveSpent >= totalLimit * 0.8;
    }
    return Money.toMinor(effectiveSpent) * 5 >= Money.toMinor(totalLimit) * 4;
  }

  /// Unclamped usage ratio (`effectiveSpent / totalLimit` when [totalLimit] > 0).
  double get usageRatio {
    final double raw;
    if (totalLimit > 0) {
      raw = effectiveSpent <= 0 ? 0.0 : effectiveSpent / totalLimit;
    } else {
      raw = isOver ? 1.0 : 0.0;
    }
    if (!raw.isFinite || raw < 0) return isOver ? 1.0 : 0.0;
    return raw;
  }

  double get progress => isOver ? 1.0 : usageRatio.clamp(0.0, 1.0);

  /// Unclamped percentage of the budget used (e.g. `125` when 25% over).
  /// Caps at `99` when positive money still remains so it never falsely shows
  /// `100%` before the budget is exhausted.
  int get percentUsed {
    final ratio = usageRatio;
    if (!ratio.isFinite || ratio <= 0) return 0;
    final pct = (ratio * 100).round();
    if (!isOver && remaining > 0 && pct >= 100) return 99;
    return pct;
  }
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
        if (t.amount.isFinite) spent += t.amount;
      }
    }

    final safeBaseLimit = budget.limitAmount.isFinite
        ? Money.round2(budget.limitAmount)
        : 0.0;
    var carry = budget.rolloverEnabled && budget.rolloverAmount.isFinite
        ? Money.round2(budget.rolloverAmount)
        : 0.0;
    if (budget.rolloverEnabled) {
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
            if (past[idx].amount.isFinite) spentInPeriod += past[idx].amount;
            idx++;
          }
          carry = Money.round2(safeBaseLimit + carry - spentInPeriod);
          p = end;
        }
      }
    }

    return BudgetStatus(
      spent: Money.round2(spent),
      baseLimit: safeBaseLimit,
      carriedOver: Money.round2(carry),
      periodStart: curStart,
      periodEnd: curEnd,
    );
  }
}
