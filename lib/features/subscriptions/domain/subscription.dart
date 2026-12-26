enum BillingCycle { monthly, yearly }

extension BillingCycleExtension on BillingCycle {
  String get displayName {
    switch (this) {
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }
}

class Subscription {
  final String id;
  final String name;
  final double amount;
  final BillingCycle cycle;
  final int billingDay; // day of the month (1-31)
  final int? billingMonth; // 1-12, used by yearly subscriptions only
  final String categoryId;
  final String accountId;
  final bool isActive;
  final String? iconName;
  final DateTime? lastPaidDate;

  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.billingDay,
    this.billingMonth,
    required this.categoryId,
    required this.accountId,
    this.isActive = true,
    this.iconName,
    this.lastPaidDate,
  });

  // Calculate normalized monthly cost
  double get monthlyCost {
    if (!isActive) return 0.0;
    switch (cycle) {
      case BillingCycle.monthly:
        return amount;
      case BillingCycle.yearly:
        return amount / 12.0;
    }
  }

  // Next renewal date, counting today as upcoming (not "next month").
  DateTime get nextBillingDate => nextBillingDateFrom(DateTime.now());

  static DateTime _dateIn(int year, int month, int billingDay) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, billingDay.clamp(1, lastDay));
  }

  DateTime _rawNextBillingDateFrom(DateTime today) {
    if (cycle == BillingCycle.monthly) {
      var candidate = _dateIn(today.year, today.month, billingDay);
      if (candidate.isBefore(today)) {
        candidate = _dateIn(today.year, today.month + 1, billingDay);
      }
      return candidate;
    }

    final month = (billingMonth ?? today.month).clamp(1, 12);
    var candidate = _dateIn(today.year, month, billingDay);
    if (candidate.isBefore(today)) {
      candidate = _dateIn(today.year + 1, month, billingDay);
    }
    return candidate;
  }

  /// True if [lastPaidDate] already covers the cycle due at [now].
  bool isPaidForCurrentCycle(DateTime now) {
    final paid = lastPaidDate;
    if (paid == null) return false;
    final due = _rawNextBillingDateFrom(DateTime(now.year, now.month, now.day));
    if (cycle == BillingCycle.monthly) {
      return paid.year == due.year && paid.month == due.month;
    }
    return paid.year == due.year;
  }

  /// Testable core of [nextBillingDate].
  ///
  /// * Days beyond the end of a short month are clamped to its last day (a
  ///   subscription billed on the 31st renews on Feb 28/29), instead of the
  ///   old blanket clamp to 28.
  /// * Yearly subscriptions use [billingMonth]. Legacy data without it keeps
  ///   the old "current month" behaviour.
  /// * If the current cycle has already been paid ([isPaidForCurrentCycle]),
  ///   advances to the following cycle.
  DateTime nextBillingDateFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = _rawNextBillingDateFrom(today);
    if (!isPaidForCurrentCycle(today)) return due;
    if (cycle == BillingCycle.monthly) {
      return _dateIn(due.year, due.month + 1, billingDay);
    }
    return _dateIn(due.year + 1, due.month, billingDay);
  }

  int get daysUntilRenewal => daysUntilRenewalFrom(DateTime.now());

  int daysUntilRenewalFrom(DateTime now) {
    final next = nextBillingDateFrom(now);
    // UTC dates so a DST change (23h/25h day) cannot shift the result by one.
    return DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  }

  Subscription copyWith({
    String? id,
    String? name,
    double? amount,
    BillingCycle? cycle,
    int? billingDay,
    int? billingMonth,
    String? categoryId,
    String? accountId,
    bool? isActive,
    String? iconName,
    DateTime? lastPaidDate,
    bool clearLastPaidDate = false,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cycle: cycle ?? this.cycle,
      billingDay: billingDay ?? this.billingDay,
      billingMonth: billingMonth ?? this.billingMonth,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      isActive: isActive ?? this.isActive,
      iconName: iconName ?? this.iconName,
      lastPaidDate: clearLastPaidDate
          ? null
          : (lastPaidDate ?? this.lastPaidDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'cycle': cycle.name,
      'billingDay': billingDay,
      'billingMonth': billingMonth,
      'categoryId': categoryId,
      'accountId': accountId,
      'isActive': isActive,
      'iconName': iconName,
      'lastPaidDate': lastPaidDate?.toIso8601String(),
    };
  }

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      cycle: BillingCycle.values.firstWhere(
        (e) => e.name == json['cycle'],
        orElse: () => BillingCycle.monthly,
      ),
      billingDay: (json['billingDay'] as num?)?.toInt() ?? 1,
      billingMonth: (json['billingMonth'] as num?)?.toInt(),
      categoryId: json['categoryId'] as String? ?? 'general',
      accountId: json['accountId'] as String? ?? 'default',
      isActive: json['isActive'] as bool? ?? true,
      iconName: json['iconName'] as String?,
      lastPaidDate: json['lastPaidDate'] != null
          ? DateTime.parse(json['lastPaidDate'] as String).toLocal()
          : null,
    );
  }
}
