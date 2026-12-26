enum TransactionType { expense, income, transfer }

extension TransactionTypeExtension on TransactionType {
  String get displayName {
    switch (this) {
      case TransactionType.expense:
        return 'Expense';
      case TransactionType.income:
        return 'Income';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }
}

class TransactionItem {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String accountId;
  final String? toAccountId; // For transfer
  final String categoryId;
  final DateTime date;
  final String notes;
  final List<String> tags;
  final String? person;
  final String? place;
  final bool hasAttachment;
  final bool isRecurring;

  const TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.accountId,
    this.toAccountId,
    required this.categoryId,
    required this.date,
    this.notes = '',
    this.tags = const [],
    this.person,
    this.place,
    this.hasAttachment = false,
    this.isRecurring = false,
  });

  TransactionItem copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? accountId,
    String? toAccountId,
    String? categoryId,
    DateTime? date,
    String? notes,
    List<String>? tags,
    String? person,
    String? place,
    bool? hasAttachment,
    bool? isRecurring,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      person: person ?? this.person,
      place: place ?? this.place,
      hasAttachment: hasAttachment ?? this.hasAttachment,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'accountId': accountId,
      'toAccountId': toAccountId,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'notes': notes,
      'tags': tags,
      'person': person,
      'place': place,
      'hasAttachment': hasAttachment,
      'isRecurring': isRecurring,
    };
  }

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      accountId: json['accountId'] as String,
      toAccountId: json['toAccountId'] as String?,
      categoryId: json['categoryId'] as String? ?? 'general',
      date: DateTime.parse(json['date'] as String).toLocal(),
      notes: json['notes'] as String? ?? '',
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      person: json['person'] as String?,
      place: json['place'] as String?,
      hasAttachment: json['hasAttachment'] as bool? ?? false,
      isRecurring: json['isRecurring'] as bool? ?? false,
    );
  }
}
