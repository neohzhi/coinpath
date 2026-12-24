class Category {
  final String id;
  final String name;
  final int iconCode;
  final int colorValue;
  final bool isIncome;
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    this.isIncome = false,
    this.isDefault = false,
  });

  Category copyWith({
    String? id,
    String? name,
    int? iconCode,
    int? colorValue,
    bool? isIncome,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      isIncome: isIncome ?? this.isIncome,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCode': iconCode,
      'colorValue': colorValue,
      'isIncome': isIncome,
      'isDefault': isDefault,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCode: json['iconCode'] as int,
      colorValue: json['colorValue'] as int,
      isIncome: json['isIncome'] as bool? ?? false,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
