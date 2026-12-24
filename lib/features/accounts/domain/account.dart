enum AccountType { bank, cash, creditCard, wallet, savings, investment }

extension AccountTypeExtension on AccountType {
  String get displayName {
    switch (this) {
      case AccountType.bank:
        return 'Bank Account';
      case AccountType.cash:
        return 'Cash';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.wallet:
        return 'Digital Wallet';
      case AccountType.savings:
        return 'Savings';
      case AccountType.investment:
        return 'Investment';
    }
  }
}

class Account {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final int colorValue;
  final int iconCode;
  final bool isExcludedFromTotal;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.colorValue,
    required this.iconCode,
    this.isExcludedFromTotal = false,
  });

  Account copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    int? colorValue,
    int? iconCode,
    bool? isExcludedFromTotal,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      colorValue: colorValue ?? this.colorValue,
      iconCode: iconCode ?? this.iconCode,
      isExcludedFromTotal: isExcludedFromTotal ?? this.isExcludedFromTotal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'balance': balance,
      'colorValue': colorValue,
      'iconCode': iconCode,
      'isExcludedFromTotal': isExcludedFromTotal,
    };
  }

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      name: json['name'] as String,
      type: AccountType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AccountType.bank,
      ),
      balance: (json['balance'] as num).toDouble(),
      colorValue: json['colorValue'] as int? ?? 0xFF00897B,
      iconCode:
          json['iconCode'] as int? ?? 0xe040, // default account balance icon
      isExcludedFromTotal: json['isExcludedFromTotal'] as bool? ?? false,
    );
  }
}
