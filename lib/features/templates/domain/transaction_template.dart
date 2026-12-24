import 'package:coinpath/features/transactions/domain/transaction_item.dart';

class TransactionTemplate {
  final String id;
  final String name; // e.g. "Morning Coffee"
  final String title;
  final double amount;
  final TransactionType type;
  final String accountId;
  final String categoryId;
  final String notes;

  /// Position in the user's list (0 = first). Older data without it loads as 0
  /// and keeps its stored order (the sort is stable).
  final int sortOrder;

  const TransactionTemplate({
    required this.id,
    required this.name,
    required this.title,
    required this.amount,
    required this.type,
    required this.accountId,
    required this.categoryId,
    this.notes = '',
    this.sortOrder = 0,
  });

  TransactionTemplate copyWith({
    String? id,
    String? name,
    String? title,
    double? amount,
    TransactionType? type,
    String? accountId,
    String? categoryId,
    String? notes,
    int? sortOrder,
  }) {
    return TransactionTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'amount': amount,
      'type': type.name,
      'accountId': accountId,
      'categoryId': categoryId,
      'notes': notes,
      'sortOrder': sortOrder,
    };
  }

  factory TransactionTemplate.fromJson(Map<String, dynamic> json) {
    return TransactionTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      accountId: json['accountId'] as String,
      categoryId: json['categoryId'] as String,
      notes: json['notes'] as String? ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
