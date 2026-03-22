import 'dart:convert';

/// 餐品模板 - 用于保存用户自定义的餐品组合，可重复使用
class MealTemplate {
  final String id;
  String name;
  String notes;
  final DateTime createdAt;

  // 餐品包含的食物 (JSON 序列化存储)
  String? foodItemsData;

  // 总营养信息 (计算好存储，避免每次重新计算)
  int totalCalories;
  double totalProtein;
  double totalFat;
  double totalCarbs;

  // 餐品图片 (Base64 编码)
  String? imageData;

  MealTemplate({
    String? id,
    this.name = '',
    this.notes = '',
    DateTime? createdAt,
    this.foodItemsData,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalFat = 0,
    this.totalCarbs = 0,
    this.imageData,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  /// 设置餐品包含的食物
  void setFoods(List<MealFoodItem> items) {
    foodItemsData = jsonEncode(items.map((e) => e.toJson()).toList());
  }

  /// 获取餐品包含的食物
  List<MealFoodItem> getFoods() {
    if (foodItemsData == null || foodItemsData!.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(foodItemsData!);
      return decoded
          .map((e) => MealFoodItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'foodItemsData': foodItemsData,
        'totalCalories': totalCalories,
        'totalProtein': totalProtein,
        'totalFat': totalFat,
        'totalCarbs': totalCarbs,
        'imageData': imageData,
      };

  factory MealTemplate.fromJson(Map<String, dynamic> json) => MealTemplate(
        id: json['id'] as String?,
        name: json['name'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        foodItemsData: json['foodItemsData'] as String?,
        totalCalories: json['totalCalories'] as int? ?? 0,
        totalProtein: (json['totalProtein'] as num?)?.toDouble() ?? 0,
        totalFat: (json['totalFat'] as num?)?.toDouble() ?? 0,
        totalCarbs: (json['totalCarbs'] as num?)?.toDouble() ?? 0,
        imageData: json['imageData'] as String?,
      );
}

/// 餐品食物项 - 用于序列化存储在 MealTemplate 中
class MealFoodItem {
  final String id;
  String foodName;
  double quantity; // 克
  int calories;
  double protein;
  double fat;
  double carbs;

  // 图片信息
  bool isOfficial;
  String? imageId; // 官方食物图片ID
  String? imageData; // 用户自建食物图片 (Base64)

  MealFoodItem({
    String? id,
    required this.foodName,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.isOfficial = true,
    this.imageId,
    this.imageData,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'id': id,
        'foodName': foodName,
        'quantity': quantity,
        'calories': calories,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'isOfficial': isOfficial,
        'imageId': imageId,
        'imageData': imageData,
      };

  factory MealFoodItem.fromJson(Map<String, dynamic> json) => MealFoodItem(
        id: json['id'] as String?,
        foodName: json['foodName'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        calories: json['calories'] as int? ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        isOfficial: json['isOfficial'] as bool? ?? true,
        imageId: json['imageId'] as String?,
        imageData: json['imageData'] as String?,
      );
}
