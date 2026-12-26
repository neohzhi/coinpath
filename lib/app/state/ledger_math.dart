import 'package:coinpath/app/state/monthly_totals.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

// Pure calculations over ledger data. Anything that depends on "now" takes it
// as a value and is never cached, so it cannot go stale across midnight.

extension AccountsX on List<Account> {
  Account? byId(String id) {
    for (final a in this) {
      if (a.id == id) return a;
    }
    return null;
  }

  double get totalBalance => Money.round2(
    where((a) => !a.isExcludedFromTotal).fold(0.0, (s, a) => s + a.balance),
  );
}

extension CategoriesX on List<Category> {
  Category? byId(String id) {
    for (final c in this) {
      if (c.id == id) return c;
    }
    return null;
  }
}

extension AssetsX on List<AssetItem> {
  double get totalValue => Money.round2(fold(0.0, (s, a) => s + a.value));
}

extension LoansX on List<LoanItem> {
  double outstanding(LoanType type) => Money.round2(
    where((l) => l.type == type && !l.isSettled)
        .fold(0.0, (s, l) => s + l.remainingAmount),
  );
}

extension SubscriptionsX on List<Subscription> {
  double get monthlyCost =>
      Money.round2(fold(0.0, (s, x) => s + x.monthlyCost));
}

extension TransactionsX on List<TransactionItem> {
  double monthTotal(TransactionType type, DateTime now) => Money.round2(
    where(
      (t) =>
          t.type == type &&
          t.date.year == now.year &&
          t.date.month == now.month,
    ).fold(0.0, (s, t) => s + t.amount),
  );

  /// Income and expense for the last [months] calendar months, oldest first.
  List<MonthlyTotals> monthlyTotals({int months = 6, required DateTime now}) {
    final starts = [
      for (var i = months - 1; i >= 0; i--)
        DateTime(now.year, now.month - i, 1),
    ];
    final incomeMinor = List<int>.filled(months, 0);
    final expenseMinor = List<int>.filled(months, 0);
    final index = {
      for (var i = 0; i < starts.length; i++)
        starts[i].year * 12 + starts[i].month: i,
    };
    for (final t in this) {
      final slot = index[t.date.year * 12 + t.date.month];
      if (slot == null) continue;
      if (t.type == TransactionType.income) {
        incomeMinor[slot] += Money.toMinor(t.amount);
      } else if (t.type == TransactionType.expense) {
        expenseMinor[slot] += Money.toMinor(t.amount);
      }
    }
    return [
      for (var i = 0; i < starts.length; i++)
        MonthlyTotals(
          starts[i],
          Money.fromMinor(incomeMinor[i]),
          Money.fromMinor(expenseMinor[i]),
        ),
    ];
  }

  /// The most used titles (case-insensitive), most frequent first.
  List<String> get frequentPayees {
    final counts = <String, int>{};
    final display = <String, String>{};
    for (final tx in this) {
      final name = tx.title.trim();
      if (name.isEmpty) continue;
      final key = name.toLowerCase();
      counts[key] = (counts[key] ?? 0) + 1;
      display.putIfAbsent(key, () => name);
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in sorted.take(8)) display[e.key]!];
  }
}

/// Every tag, person and place in use, with how often; keys are sorted.
class LabelStats {
  LabelStats._(this.tags, this.people, this.places);

  factory LabelStats.of(List<TransactionItem> transactions) {
    final tags = <String, int>{};
    final people = <String, int>{};
    final places = <String, int>{};
    void count(Map<String, int> into, String? raw) {
      final value = raw?.trim();
      if (value != null && value.isNotEmpty) {
        into[value] = (into[value] ?? 0) + 1;
      }
    }

    for (final t in transactions) {
      final seenTags = <String>{};
      for (final rawTag in t.tags) {
        final tag = rawTag.trim();
        if (tag.isNotEmpty && seenTags.add(tag)) {
          tags[tag] = (tags[tag] ?? 0) + 1;
        }
      }
      count(people, t.person);
      count(places, t.place);
    }
    Map<String, int> sorted(Map<String, int> m) =>
        Map.unmodifiable({for (final k in m.keys.toList()..sort()) k: m[k]!});
    return LabelStats._(sorted(tags), sorted(people), sorted(places));
  }

  final Map<String, int> tags;
  final Map<String, int> people;
  final Map<String, int> places;
}
