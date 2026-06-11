import '../core/food_record.dart';

class HomeMealSection {
  final MealType mealType;
  final List<FoodRecord> records;
  final int totalCalories;

  const HomeMealSection({
    required this.mealType,
    required this.records,
    required this.totalCalories,
  });
}
