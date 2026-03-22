/// 食物计量单位
class FoodUnit {
  final String name; // 单位名称，如 "碗"、"个"、"克"
  final double gramWeight; // 对应克重

  const FoodUnit({
    required this.name,
    required this.gramWeight,
  });

  /// 标准克单位
  static const FoodUnit gram = FoodUnit(name: '克', gramWeight: 100);

  Map<String, dynamic> toJson() => {
        'name': name,
        'gramWeight': gramWeight,
      };

  factory FoodUnit.fromJson(Map<String, dynamic> json) => FoodUnit(
        name: json['name'] as String,
        gramWeight: (json['gramWeight'] as num).toDouble(),
      );
}
