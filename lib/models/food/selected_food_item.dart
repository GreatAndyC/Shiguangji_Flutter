import 'food_library_item.dart';
import 'user_food_item.dart';
import 'food_nutrients.dart';
import 'food_unit.dart';

/// 选中的食物项目（添加记录时的包装类型）
/// 可以是官方食物库或用户自定义食物
class SelectedFoodItem {
  final FoodLibraryItem? libraryItem;
  final UserFoodItem? userItem;
  final double grams;
  final FoodUnit selectedUnit;

  SelectedFoodItem({
    this.libraryItem,
    this.userItem,
    required this.grams,
    required this.selectedUnit,
  });

  /// 是否来自官方食物库
  bool get isFromLibrary => libraryItem != null;

  /// 是否来自用户自定义
  bool get isFromUser => userItem != null;

  /// 获取名称
  String get name {
    if (libraryItem != null) return libraryItem!.displayName;
    if (userItem != null) return userItem!.name;
    return '';
  }

  /// 获取基础营养素（每100g）
  FoodNutrients get baseNutrients {
    if (libraryItem != null) return libraryItem!.nutrients;
    if (userItem != null) {
      return FoodNutrients(
        calories: userItem!.calories,
        protein: userItem!.protein,
        fat: userItem!.fat,
        carbs: userItem!.carbs,
        fiber: userItem!.fiber,
      );
    }
    return const FoodNutrients();
  }

  /// 根据实际重量计算营养素
  FoodNutrients get scaledNutrients {
    final actualGrams = selectedUnit.gramWeight * (grams / 100);
    return baseNutrients.scaledBy(actualGrams);
  }

  /// 获取总热量
  double get totalCalories => scaledNutrients.calories;
}
