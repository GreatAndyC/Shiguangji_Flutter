/// 餐次类型
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

/// 食物记录
class FoodRecord {
  int id;
  String name;
  double calories;
  double protein;
  double fat;
  double carbs;
  double quantity;
  MealType mealType;
  DateTime recordedAt;
  String? imagePath;
  bool eaten;
  String? note;

  FoodRecord({
    required this.id,
    required this.name,
    this.calories = 0,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.quantity = 100,
    this.mealType = MealType.breakfast,
    required this.recordedAt,
    this.imagePath,
    this.eaten = true,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'calories': calories,
    'protein': protein,
    'fat': fat,
    'carbs': carbs,
    'quantity': quantity,
    'mealType': mealType.index,
    'recordedAt': recordedAt.toIso8601String(),
    'imagePath': imagePath,
    'eaten': eaten,
    'note': note,
  };

  factory FoodRecord.fromJson(Map<dynamic, dynamic> json) => FoodRecord(
    id: json['id'] as int,
    name: json['name'] as String,
    calories: (json['calories'] as num?)?.toDouble() ?? 0,
    protein: (json['protein'] as num?)?.toDouble() ?? 0,
    fat: (json['fat'] as num?)?.toDouble() ?? 0,
    carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
    quantity: (json['quantity'] as num?)?.toDouble() ?? 100,
    mealType: MealType.values[json['mealType'] as int? ?? 0],
    recordedAt: DateTime.parse(json['recordedAt'] as String),
    imagePath: json['imagePath'] as String?,
    eaten: json['eaten'] as bool? ?? true,
    note: json['note'] as String?,
  );
}
