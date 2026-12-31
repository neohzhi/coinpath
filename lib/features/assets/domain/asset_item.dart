enum AssetType {
  stocks,
  crypto,
  realEstate,
  cashEquivalent,
  vehicle,
  gold,
  other,
}

class AssetItem {
  final String id;
  final String name;
  final double value;
  final AssetType type;
  final int iconCode;
  final int colorValue;
  final DateTime updatedAt;

  const AssetItem({
    required this.id,
    required this.name,
    required this.value,
    required this.type,
    required this.iconCode,
    required this.colorValue,
    required this.updatedAt,
  });

  AssetItem copyWith({
    String? id,
    String? name,
    double? value,
    AssetType? type,
    int? iconCode,
    int? colorValue,
    DateTime? updatedAt,
  }) {
    return AssetItem(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      type: type ?? this.type,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'type': type.name,
      'iconCode': iconCode,
      'colorValue': colorValue,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AssetItem.fromJson(Map<String, dynamic> json) {
    return AssetItem(
      id: json['id'] as String,
      name: json['name'] as String,
      value: (json['value'] as num).toDouble(),
      type: AssetType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AssetType.other,
      ),
      iconCode: json['iconCode'] as int? ?? 0xe67f, // Icons.trending_up
      colorValue: json['colorValue'] as int? ?? 0xFF00897B,
      updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
    );
  }
}
