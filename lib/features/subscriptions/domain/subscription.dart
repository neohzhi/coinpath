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

  /// Testable core of [nextBillingDate].
  ///
  /// * Days beyond the end of a short month are clamped to its last day (a
  ///   subscription billed on the 31st renews on Feb 28/29), instead of the
  ///   old blanket clamp to 28.
  /// * Yearly subscriptions use [billingMonth]. Legacy data without it keeps
  ///   the old "current month" behaviour.
  DateTime nextBillingDateFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    DateTime dateIn(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, billingDay.clamp(1, lastDay));
    }

    if (cycle == BillingCycle.monthly) {
      var candidate = dateIn(today.year, today.month);
      if (candidate.isBefore(today)) {
        candidate = dateIn(today.year, today.month + 1);
      }
      return candidate;
    }

    final month = (billingMonth ?? today.month).clamp(1, 12);
    var candidate = dateIn(today.year, month);
    if (candidate.isBefore(today)) {
      candidate = dateIn(today.year + 1, month);
    }
    return candidate;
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
    );
  }
}
