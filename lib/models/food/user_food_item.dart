import 'dart:typed_data';
import 'food_library_item.dart';

/// 用户自定义食物 - 可同步到云端
class UserFoodItem {
  final String id;
  final String name;
  final String brand; // 品牌 (可选)

  // 营养素 (每100g)
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final double fiber;

  // 图片
  final Uint8List? imageData;

  // 元数据
  final DateTime createdAt;
  final int usageCount; // 使用次数，用于按频率排序

  UserFoodItem({
    String? id,
    this.name = '',
    this.brand = '',
    this.calories = 0,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.fiber = 0,
    this.imageData,
    DateTime? createdAt,
    this.usageCount = 0,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  /// 转换为 FoodLibraryItem 以便复用现有逻辑
  FoodLibraryItem toFoodLibraryItem() => FoodLibraryItem(
        nameEn: '',
        nameCn: name,
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
        fiber: fiber,
        isOfficial: false,
      );

  /// 增加使用次数
  UserFoodItem incrementUsage() => UserFoodItem(
        id: id,
        name: name,
        brand: brand,
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
        fiber: fiber,
        imageData: imageData,
        createdAt: createdAt,
        usageCount: usageCount + 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'calories': calories,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'fiber': fiber,
        'imageData': imageData?.toList(),
        'createdAt': createdAt.toIso8601String(),
        'usageCount': usageCount,
      };

  factory UserFoodItem.fromJson(Map<String, dynamic> json) => UserFoodItem(
        id: json['id'] as String?,
        name: json['name'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        calories: (json['calories'] as num?)?.toDouble() ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        imageData: (json['imageData'] as List?)?.cast<int>().toUint8List(),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        usageCount: json['usageCount'] as int? ?? 0,
      );
}

extension ListExtension on List<int> {
  Uint8List toUint8List() => Uint8List.fromList(this);
}
