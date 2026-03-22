import '../enums/model_enums.dart';
import 'food_nutrients.dart';

/// 饮食记录 - 记录每餐吃的食物
class FoodRecord {
  final String id;
  final String name; // 食物名称
  final MealType mealType; // 餐食类型
  final DateTime recordDate; // 记录日期
  final double grams; // 重量（克）
  final double calories; // 热量 (kcal)
  final double protein; // 蛋白质 (g)
  final double fat; // 脂肪 (g)
  final double carbs; // 碳水化合物 (g)
  final double fiber; // 膳食纤维 (g)
  final String? imageId; // 图片ID
  final bool isFromUserFood; // 是否来自用户自定义食物
  final String? userFoodId; // 用户食物ID（如果是用户自定义）
  final DateTime createdAt;

  FoodRecord({
    String? id,
    required this.name,
    required this.mealType,
    required this.recordDate,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.fiber = 0,
    this.imageId,
    this.isFromUserFood = false,
    this.userFoodId,
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  /// 获取营养成分
  FoodNutrients get nutrients => FoodNutrients(
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
        fiber: fiber,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mealType': mealType.label,
        'recordDate': recordDate.toIso8601String(),
        'grams': grams,
        'calories': calories,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'fiber': fiber,
        'imageId': imageId,
        'isFromUserFood': isFromUserFood,
        'userFoodId': userFoodId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FoodRecord.fromJson(Map<String, dynamic> json) => FoodRecord(
        id: json['id'] as String?,
        name: json['name'] as String,
        mealType: MealType.values.firstWhere(
          (m) => m.label == json['mealType'],
          orElse: () => MealType.snack,
        ),
        recordDate: DateTime.parse(json['recordDate'] as String),
        grams: (json['grams'] as num).toDouble(),
        calories: (json['calories'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        imageId: json['imageId'] as String?,
        isFromUserFood: json['isFromUserFood'] as bool? ?? false,
        userFoodId: json['userFoodId'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}
