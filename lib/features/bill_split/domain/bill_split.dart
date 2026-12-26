import 'package:coinpath/core/utils/money.dart';

class BillParticipant {
  final String id;
  final String name;
  final double amountOwed;
  final bool hasPaid;

  const BillParticipant({
    required this.id,
    required this.name,
    required this.amountOwed,
    this.hasPaid = false,
  });

  BillParticipant copyWith({
    String? id,
    String? name,
    double? amountOwed,
    bool? hasPaid,
  }) {
    return BillParticipant(
      id: id ?? this.id,
      name: name ?? this.name,
      amountOwed: amountOwed ?? this.amountOwed,
      hasPaid: hasPaid ?? this.hasPaid,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amountOwed': amountOwed,
    'hasPaid': hasPaid,
  };

  factory BillParticipant.fromJson(Map<String, dynamic> json) =>
      BillParticipant(
        id: json['id'] as String,
        name: json['name'] as String,
        amountOwed: (json['amountOwed'] as num).toDouble(),
        hasPaid: json['hasPaid'] as bool? ?? false,
      );
}

class BillSplit {
  final String id;
  final String title;
  final double totalAmount;
  final DateTime createdAt;
  final List<BillParticipant> participants;
  final bool isSettled;

  const BillSplit({
    required this.id,
    required this.title,
    required this.totalAmount,
    required this.createdAt,
    required this.participants,
    this.isSettled = false,
  });

  double get totalCollected => Money.round2(
    participants
        .where((p) => p.hasPaid)
        .fold(0.0, (sum, p) => sum + p.amountOwed),
  );

  BillSplit copyWith({
    String? id,
    String? title,
    double? totalAmount,
    DateTime? createdAt,
    List<BillParticipant>? participants,
    bool? isSettled,
  }) {
    return BillSplit(
      id: id ?? this.id,
      title: title ?? this.title,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      participants: participants ?? this.participants,
      isSettled: isSettled ?? this.isSettled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      'participants': participants.map((p) => p.toJson()).toList(),
      'isSettled': isSettled,
    };
  }

  factory BillSplit.fromJson(Map<String, dynamic> json) {
    return BillSplit(
      id: json['id'] as String,
      title: json['title'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      participants:
          (json['participants'] as List<dynamic>?)
              ?.map((p) => BillParticipant.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }
}
