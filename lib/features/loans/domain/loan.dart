enum LoanType {
  lent, // Money lent to someone (Receivable: they owe me)
  borrowed, // Money borrowed from someone (Payable: I owe them)
}

extension LoanTypeExtension on LoanType {
  String get displayName {
    switch (this) {
      case LoanType.lent:
        return 'Lent (They owe me)';
      case LoanType.borrowed:
        return 'Borrowed (I owe them)';
    }
  }
}

class LoanPayment {
  final String id;
  final double amount;
  final DateTime date;
  final String notes;

  const LoanPayment({
    required this.id,
    required this.amount,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'notes': notes,
  };

  factory LoanPayment.fromJson(Map<String, dynamic> json) => LoanPayment(
    id: json['id'] as String,
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String).toLocal(),
    notes: json['notes'] as String? ?? '',
  );
}

class LoanItem {
  final String id;
  final String contactName;
  final double amount;
  final double remainingAmount;
  final LoanType type;
  final DateTime? dueDate;
  final String note;
  final List<LoanPayment> payments;
  final bool isSettled;

  const LoanItem({
    required this.id,
    required this.contactName,
    required this.amount,
    required this.remainingAmount,
    required this.type,
    this.dueDate,
    this.note = '',
    this.payments = const [],
    this.isSettled = false,
  });

  double get paidAmount => amount - remainingAmount;

  LoanItem copyWith({
    String? id,
    String? contactName,
    double? amount,
    double? remainingAmount,
    LoanType? type,
    DateTime? dueDate,
    String? note,
    List<LoanPayment>? payments,
    bool? isSettled,
  }) {
    return LoanItem(
      id: id ?? this.id,
      contactName: contactName ?? this.contactName,
      amount: amount ?? this.amount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      payments: payments ?? this.payments,
      isSettled: isSettled ?? this.isSettled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contactName': contactName,
      'amount': amount,
      'remainingAmount': remainingAmount,
      'type': type.name,
      'dueDate': dueDate?.toIso8601String(),
      'note': note,
      'payments': payments.map((e) => e.toJson()).toList(),
      'isSettled': isSettled,
    };
  }

  factory LoanItem.fromJson(Map<String, dynamic> json) {
    return LoanItem(
      id: json['id'] as String,
      contactName: json['contactName'] as String,
      amount: (json['amount'] as num).toDouble(),
      remainingAmount: (json['remainingAmount'] as num).toDouble(),
      type: LoanType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LoanType.lent,
      ),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String).toLocal()
          : null,
      note: json['note'] as String? ?? '',
      payments:
          (json['payments'] as List<dynamic>?)
              ?.map((e) => LoanPayment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }
}
