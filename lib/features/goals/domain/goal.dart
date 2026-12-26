class GoalContribution {
  final String id;
  final double amount;
  final DateTime date;
  final String note;

  const GoalContribution({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory GoalContribution.fromJson(Map<String, dynamic> json) =>
      GoalContribution(
        id: json['id'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String).toLocal(),
        note: json['note'] as String? ?? '',
      );
}

class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final int colorValue;
  final int iconCode;
  final String notes;
  final List<GoalContribution> contributions;

  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.colorValue,
    required this.iconCode,
    this.notes = '',
    this.contributions = const [],
  });

  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    final pct = currentAmount / targetAmount;
    return pct.clamp(0.0, 1.0);
  }

  /// Calendar days remaining from [now] (UTC date subtraction avoids DST/time skew).
  int daysLeftFrom(DateTime now) => DateTime.utc(
    targetDate.year,
    targetDate.month,
    targetDate.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
    int? colorValue,
    int? iconCode,
    String? notes,
    List<GoalContribution>? contributions,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      colorValue: colorValue ?? this.colorValue,
      iconCode: iconCode ?? this.iconCode,
      notes: notes ?? this.notes,
      contributions: contributions ?? this.contributions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': targetDate.toIso8601String(),
      'colorValue': colorValue,
      'iconCode': iconCode,
      'notes': notes,
      'contributions': contributions.map((e) => e.toJson()).toList(),
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as String,
      name: json['name'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num).toDouble(),
      targetDate: DateTime.parse(json['targetDate'] as String).toLocal(),
      colorValue: json['colorValue'] as int? ?? 0xFF00897B,
      iconCode: json['iconCode'] as int? ?? 0xe553, // Icons.savings
      notes: json['notes'] as String? ?? '',
      contributions:
          (json['contributions'] as List<dynamic>?)
              ?.map((e) => GoalContribution.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
