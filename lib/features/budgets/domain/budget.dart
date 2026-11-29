enum BudgetPeriod { daily, weekly, monthly, yearly }

extension BudgetPeriodExtension on BudgetPeriod {
  String get displayName {
    switch (this) {
      case BudgetPeriod.daily:
        return 'Daily';
      case BudgetPeriod.weekly:
        return 'Weekly';
      case BudgetPeriod.monthly:
        return 'Monthly';
      case BudgetPeriod.yearly:
        return 'Yearly';
    }
  }
}

class Budget {
  final String id;
  final String name;
  final double limitAmount;
  final List<String>
  categoryIds; // categories included; empty means all categories
  final BudgetPeriod period;
  final bool rolloverEnabled;
  final double rolloverAmount; // amount carried over from prior cycle (+ or -)
  final DateTime createdAt;

  const Budget({
    required this.id,
    required this.name,
    required this.limitAmount,
    required this.categoryIds,
    this.period = BudgetPeriod.monthly,
    this.rolloverEnabled = true,
    this.rolloverAmount = 0.0,
    required this.createdAt,
  });

  Budget copyWith({
    String? id,
    String? name,
    double? limitAmount,
    List<String>? categoryIds,
    BudgetPeriod? period,
    bool? rolloverEnabled,
    double? rolloverAmount,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      name: name ?? this.name,
      limitAmount: limitAmount ?? this.limitAmount,
      categoryIds: categoryIds ?? this.categoryIds,
      period: period ?? this.period,
      rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
      rolloverAmount: rolloverAmount ?? this.rolloverAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Effective budget limit accounting for rollover
  double get effectiveLimit =>
      limitAmount + (rolloverEnabled ? rolloverAmount : 0.0);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'limitAmount': limitAmount,
      'categoryIds': categoryIds,
      'period': period.name,
      'rolloverEnabled': rolloverEnabled,
      'rolloverAmount': rolloverAmount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      name: json['name'] as String,
      limitAmount: (json['limitAmount'] as num).toDouble(),
      categoryIds:
          (json['categoryIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      period: BudgetPeriod.values.firstWhere(
        (e) => e.name == json['period'],
        orElse: () => BudgetPeriod.monthly,
      ),
      rolloverEnabled: json['rolloverEnabled'] as bool? ?? true,
      rolloverAmount: (json['rolloverAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
