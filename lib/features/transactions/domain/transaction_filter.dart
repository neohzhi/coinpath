import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

enum TransactionSort { newest, oldest, highest, lowest }

extension TransactionSortLabel on TransactionSort {
  String get label => switch (this) {
    TransactionSort.newest => 'Newest first',
    TransactionSort.oldest => 'Oldest first',
    TransactionSort.highest => 'Highest amount',
    TransactionSort.lowest => 'Lowest amount',
  };
}

enum DatePreset {
  allTime,
  today,
  thisWeek,
  thisMonth,
  lastMonth,
  last3Months,
  thisYear,
  custom,
}

extension DatePresetLabel on DatePreset {
  String get label => switch (this) {
    DatePreset.allTime => 'All time',
    DatePreset.today => 'Today',
    DatePreset.thisWeek => 'This week',
    DatePreset.thisMonth => 'This month',
    DatePreset.lastMonth => 'Last month',
    DatePreset.last3Months => 'Last 3 months',
    DatePreset.thisYear => 'This year',
    DatePreset.custom => 'Custom range',
  };
}

/// Half-open interval of whole days: `start <= date < endExclusive`.
class DateRange {
  const DateRange(this.start, this.endExclusive);
  final DateTime start;
  final DateTime endExclusive;
  bool contains(DateTime d) => !d.isBefore(start) && d.isBefore(endExclusive);
}

/// One active criterion, for the removable chips under the search bar.
class ActiveFilter {
  const ActiveFilter(this.label, this.removed);

  /// e.g. "This month", "Food +2", "≥ $50".
  final String label;

  /// The same filter with just this criterion removed.
  final TransactionFilter removed;
}

/// Everything the Activity screen can filter and sort by.
///
/// Semantics (one definition, tested, used by the UI):
///  * Different groups combine with AND; several values inside a group are OR
///    ("Food or Transport" AND "this month").
///  * An empty group means "no restriction".
///  * Account filter matches either side of a transfer.
///  * Amount bounds are inclusive and compared in minor units (no float drift).
///  * Week starts on Monday; "this month/year" are whole calendar periods
///    (so later dates in the current month are included).
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.types = const {},
    this.accountIds = const {},
    this.categoryIds = const {},
    this.tags = const {},
    this.people = const {},
    this.places = const {},
    this.datePreset = DatePreset.allTime,
    this.customStart,
    this.customEnd,
    this.minAmount,
    this.maxAmount,
    this.recurringOnly = false,
    this.attachmentOnly = false,
    this.sort = TransactionSort.newest,
  });

  final String query;
  final Set<TransactionType> types;
  final Set<String> accountIds;
  final Set<String> categoryIds;
  final Set<String> tags;
  final Set<String> people;
  final Set<String> places;
  final DatePreset datePreset;

  /// Only used when [datePreset] is [DatePreset.custom]; the end day is inclusive.
  final DateTime? customStart;
  final DateTime? customEnd;
  final double? minAmount;
  final double? maxAmount;
  final bool recurringOnly;
  final bool attachmentOnly;
  final TransactionSort sort;

  TransactionFilter copyWith({
    String? query,
    Set<TransactionType>? types,
    Set<String>? accountIds,
    Set<String>? categoryIds,
    Set<String>? tags,
    Set<String>? people,
    Set<String>? places,
    DatePreset? datePreset,
    DateTime? customStart,
    DateTime? customEnd,
    double? minAmount,
    double? maxAmount,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
    bool? recurringOnly,
    bool? attachmentOnly,
    TransactionSort? sort,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      types: types ?? this.types,
      accountIds: accountIds ?? this.accountIds,
      categoryIds: categoryIds ?? this.categoryIds,
      tags: tags ?? this.tags,
      people: people ?? this.people,
      places: places ?? this.places,
      datePreset: datePreset ?? this.datePreset,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
      recurringOnly: recurringOnly ?? this.recurringOnly,
      attachmentOnly: attachmentOnly ?? this.attachmentOnly,
      sort: sort ?? this.sort,
    );
  }

  /// All criteria removed; the search text and the sort order are kept.
  TransactionFilter cleared() => TransactionFilter(query: query, sort: sort);

  /// Everything back to default, including the sort order.
  TransactionFilter get reset => TransactionFilter(query: query);

  bool get _customRangeValid =>
      datePreset == DatePreset.custom &&
      customStart != null &&
      customEnd != null;
  bool get hasDate =>
      datePreset != DatePreset.allTime &&
      (datePreset != DatePreset.custom || _customRangeValid);
  bool get hasAmount => minAmount != null || maxAmount != null;

  /// Number of active criteria groups (search text and sort are not counted).
  int get activeCount =>
      (types.isNotEmpty ? 1 : 0) +
      (accountIds.isNotEmpty ? 1 : 0) +
      (categoryIds.isNotEmpty ? 1 : 0) +
      (tags.isNotEmpty ? 1 : 0) +
      (people.isNotEmpty ? 1 : 0) +
      (places.isNotEmpty ? 1 : 0) +
      (hasDate ? 1 : 0) +
      (hasAmount ? 1 : 0) +
      (recurringOnly ? 1 : 0) +
      (attachmentOnly ? 1 : 0);

  bool get isFiltering => activeCount > 0;

  /// The calendar window for [datePreset], or null for "all time".
  DateRange? dateRange(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    switch (datePreset) {
      case DatePreset.allTime:
        return null;
      case DatePreset.today:
        return DateRange(
          today,
          DateTime(today.year, today.month, today.day + 1),
        );
      case DatePreset.thisWeek:
        final monday = DateTime(
          today.year,
          today.month,
          today.day - (today.weekday - 1),
        );
        return DateRange(
          monday,
          DateTime(monday.year, monday.month, monday.day + 7),
        );
      case DatePreset.thisMonth:
        return DateRange(
          DateTime(today.year, today.month, 1),
          DateTime(today.year, today.month + 1, 1),
        );
      case DatePreset.lastMonth:
        return DateRange(
          DateTime(today.year, today.month - 1, 1),
          DateTime(today.year, today.month, 1),
        );
      case DatePreset.last3Months:
        return DateRange(
          DateTime(today.year, today.month - 2, 1),
          DateTime(today.year, today.month + 1, 1),
        );
      case DatePreset.thisYear:
        return DateRange(
          DateTime(today.year, 1, 1),
          DateTime(today.year + 1, 1, 1),
        );
      case DatePreset.custom:
        if (!_customRangeValid) return null;
        var a = DateTime(
          customStart!.year,
          customStart!.month,
          customStart!.day,
        );
        var b = DateTime(customEnd!.year, customEnd!.month, customEnd!.day);
        if (b.isBefore(a)) {
          final t = a;
          a = b;
          b = t;
        }
        return DateRange(a, DateTime(b.year, b.month, b.day + 1));
    }
  }

  bool matches(
    TransactionItem tx, {
    DateTime? now,
    Map<String, String> categoryNames = const {},
    Map<String, String> accountNames = const {},
  }) {
    if (types.isNotEmpty && !types.contains(tx.type)) return false;
    if (accountIds.isNotEmpty &&
        !accountIds.contains(tx.accountId) &&
        !(tx.toAccountId != null && accountIds.contains(tx.toAccountId))) {
      return false;
    }
    if (categoryIds.isNotEmpty && !categoryIds.contains(tx.categoryId)) {
      return false;
    }
    if (tags.isNotEmpty && !tx.tags.any(tags.contains)) return false;
    if (people.isNotEmpty &&
        !(tx.person != null && people.contains(tx.person!.trim()))) {
      return false;
    }
    if (places.isNotEmpty &&
        !(tx.place != null && places.contains(tx.place!.trim()))) {
      return false;
    }
    if (recurringOnly && !tx.isRecurring) return false;
    if (attachmentOnly && !tx.hasAttachment) return false;

    final range = dateRange(now ?? DateTime.now());
    if (range != null && !range.contains(tx.date)) return false;

    final cents = Money.toMinor(tx.amount);
    if (minAmount != null && cents < Money.toMinor(minAmount!)) return false;
    if (maxAmount != null && cents > Money.toMinor(maxAmount!)) return false;

    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final hit =
          tx.title.toLowerCase().contains(q) ||
          tx.notes.toLowerCase().contains(q) ||
          (tx.person?.toLowerCase().contains(q) ?? false) ||
          (tx.place?.toLowerCase().contains(q) ?? false) ||
          tx.tags.any((t) => t.toLowerCase().contains(q)) ||
          (categoryNames[tx.categoryId]?.toLowerCase().contains(q) ?? false) ||
          (accountNames[tx.accountId]?.toLowerCase().contains(q) ?? false);
      if (!hit) return false;
    }
    return true;
  }

  /// Number of matches (no sorting): cheap enough to recompute on every tap in the sheet.
  int count(
    Iterable<TransactionItem> all, {
    DateTime? now,
    Map<String, String> categoryNames = const {},
    Map<String, String> accountNames = const {},
  }) {
    final n = now ?? DateTime.now();
    var c = 0;
    for (final t in all) {
      if (matches(
        t,
        now: n,
        categoryNames: categoryNames,
        accountNames: accountNames,
      )) {
        c++;
      }
    }
    return c;
  }

  /// Matches, ordered by [sort]. Equal keys fall back to newest-first so the
  /// order is deterministic.
  List<TransactionItem> apply(
    Iterable<TransactionItem> all, {
    DateTime? now,
    Map<String, String> categoryNames = const {},
    Map<String, String> accountNames = const {},
  }) {
    final n = now ?? DateTime.now();
    final out = [
      for (final t in all)
        if (matches(
          t,
          now: n,
          categoryNames: categoryNames,
          accountNames: accountNames,
        ))
          t,
    ];
    int byDate(TransactionItem a, TransactionItem b) =>
        b.date.compareTo(a.date);
    switch (sort) {
      case TransactionSort.newest:
        out.sort(byDate);
      case TransactionSort.oldest:
        out.sort((a, b) => a.date.compareTo(b.date));
      case TransactionSort.highest:
        out.sort((a, b) {
          final c = Money.toMinor(b.amount).compareTo(Money.toMinor(a.amount));
          return c != 0 ? c : byDate(a, b);
        });
      case TransactionSort.lowest:
        out.sort((a, b) {
          final c = Money.toMinor(a.amount).compareTo(Money.toMinor(b.amount));
          return c != 0 ? c : byDate(a, b);
        });
    }
    return out;
  }

  /// Labels for the removable chips. Name lookups and formatting are passed in
  /// so this stays free of Flutter/intl.
  List<ActiveFilter> describe({
    Map<String, String> categoryNames = const {},
    Map<String, String> accountNames = const {},
    String Function(double amount)? formatAmount,
    String Function(DateTime day)? formatDay,
  }) {
    final fmtAmount = formatAmount ?? (v) => v.toStringAsFixed(2);
    final fmtDay =
        formatDay ??
        (d) =>
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    String joined(Iterable<String> names) {
      final list = names.toList()..sort();
      return list.length <= 1
          ? (list.isEmpty ? '' : list.first)
          : '${list.first} +${list.length - 1}';
    }

    final out = <ActiveFilter>[];
    if (types.isNotEmpty) {
      final names = TransactionType.values
          .where(types.contains)
          .map((t) => t.name[0].toUpperCase() + t.name.substring(1));
      out.add(ActiveFilter(names.join(', '), copyWith(types: const {})));
    }
    if (hasDate) {
      final range = dateRange(DateTime.now());
      final label = datePreset == DatePreset.custom && range != null
          ? '${fmtDay(range.start)} – ${fmtDay(DateTime(range.endExclusive.year, range.endExclusive.month, range.endExclusive.day - 1))}'
          : datePreset.label;
      out.add(ActiveFilter(label, copyWith(datePreset: DatePreset.allTime)));
    }
    if (hasAmount) {
      final label = minAmount != null && maxAmount != null
          ? '${fmtAmount(minAmount!)} – ${fmtAmount(maxAmount!)}'
          : (minAmount != null
                ? '≥ ${fmtAmount(minAmount!)}'
                : '≤ ${fmtAmount(maxAmount!)}');
      out.add(
        ActiveFilter(
          label,
          copyWith(clearMinAmount: true, clearMaxAmount: true),
        ),
      );
    }
    if (accountIds.isNotEmpty) {
      out.add(
        ActiveFilter(
          joined(accountIds.map((id) => accountNames[id] ?? 'Account')),
          copyWith(accountIds: const {}),
        ),
      );
    }
    if (categoryIds.isNotEmpty) {
      out.add(
        ActiveFilter(
          joined(categoryIds.map((id) => categoryNames[id] ?? 'Category')),
          copyWith(categoryIds: const {}),
        ),
      );
    }
    if (tags.isNotEmpty) {
      out.add(
        ActiveFilter(joined(tags.map((t) => '#$t')), copyWith(tags: const {})),
      );
    }
    if (people.isNotEmpty) {
      out.add(
        ActiveFilter(
          joined(people.map((p) => '@$p')),
          copyWith(people: const {}),
        ),
      );
    }
    if (places.isNotEmpty) {
      out.add(ActiveFilter(joined(places), copyWith(places: const {})));
    }
    if (recurringOnly) {
      out.add(ActiveFilter('Recurring', copyWith(recurringOnly: false)));
    }
    if (attachmentOnly) {
      out.add(ActiveFilter('With attachment', copyWith(attachmentOnly: false)));
    }
    if (sort != TransactionSort.newest) {
      out.add(ActiveFilter(sort.label, copyWith(sort: TransactionSort.newest)));
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is TransactionFilter &&
      other.query == query &&
      _same(other.types, types) &&
      _same(other.accountIds, accountIds) &&
      _same(other.categoryIds, categoryIds) &&
      _same(other.tags, tags) &&
      _same(other.people, people) &&
      _same(other.places, places) &&
      other.datePreset == datePreset &&
      other.customStart == customStart &&
      other.customEnd == customEnd &&
      other.minAmount == minAmount &&
      other.maxAmount == maxAmount &&
      other.recurringOnly == recurringOnly &&
      other.attachmentOnly == attachmentOnly &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    query,
    Object.hashAllUnordered(types),
    Object.hashAllUnordered(accountIds),
    Object.hashAllUnordered(categoryIds),
    Object.hashAllUnordered(tags),
    Object.hashAllUnordered(people),
    Object.hashAllUnordered(places),
    datePreset,
    customStart,
    customEnd,
    minAmount,
    maxAmount,
    recurringOnly,
    attachmentOnly,
    sort,
  );

  static bool _same<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);
}
