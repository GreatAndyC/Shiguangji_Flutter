/// 食物营养成分数据类
/// 用于存储每100g食物的营养成分
class FoodNutrients {
  final double calories; // 能量 (kcal)
  final double protein; // 蛋白质 (g)
  final double fat; // 脂肪 (g)
  final double carbs; // 碳水化合物 (g)
  final double fiber; // 膳食纤维 (g)
  final double sodium; // 钠 (mg)
  final double potassium; // 钾 (mg)

  // 额外营养素
  final double sugar; // 糖 (g)
  final double calcium; // 钙 (mg)
  final double iron; // 铁 (mg)
  final double magnesium; // 镁 (mg)
  final double phosphorus; // 磷 (mg)
  final double zinc; // 锌 (mg)
  final double vitaminA; // 维生素A (µg)
  final double vitaminB1; // 维生素B1 (mg)
  final double vitaminB2; // 维生素B2 (mg)
  final double vitaminB6; // 维生素B6 (mg)
  final double vitaminB12; // 维生素B12 (µg)
  final double vitaminC; // 维生素C (mg)

  const FoodNutrients({
    this.calories = 0,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.potassium = 0,
    this.sugar = 0,
    this.calcium = 0,
    this.iron = 0,
    this.magnesium = 0,
    this.phosphorus = 0,
    this.zinc = 0,
    this.vitaminA = 0,
    this.vitaminB1 = 0,
    this.vitaminB2 = 0,
    this.vitaminB6 = 0,
    this.vitaminB12 = 0,
    this.vitaminC = 0,
  });

  /// 根据重量计算实际营养素
  FoodNutrients scaledBy(double grams) {
    final factor = grams / 100;
    return FoodNutrients(
      calories: calories * factor,
      protein: protein * factor,
      fat: fat * factor,
      carbs: carbs * factor,
      fiber: fiber * factor,
      sodium: sodium * factor,
      potassium: potassium * factor,
      sugar: sugar * factor,
      calcium: calcium * factor,
      iron: iron * factor,
      magnesium: magnesium * factor,
      phosphorus: phosphorus * factor,
      zinc: zinc * factor,
      vitaminA: vitaminA * factor,
      vitaminB1: vitaminB1 * factor,
      vitaminB2: vitaminB2 * factor,
      vitaminB6: vitaminB6 * factor,
      vitaminB12: vitaminB12 * factor,
      vitaminC: vitaminC * factor,
    );
  }

  /// 合并两个营养素对象
  FoodNutrients operator +(FoodNutrients other) {
    return FoodNutrients(
      calories: calories + other.calories,
      protein: protein + other.protein,
      fat: fat + other.fat,
      carbs: carbs + other.carbs,
      fiber: fiber + other.fiber,
      sodium: sodium + other.sodium,
      potassium: potassium + other.potassium,
      sugar: sugar + other.sugar,
      calcium: calcium + other.calcium,
      iron: iron + other.iron,
      magnesium: magnesium + other.magnesium,
      phosphorus: phosphorus + other.phosphorus,
      zinc: zinc + other.zinc,
      vitaminA: vitaminA + other.vitaminA,
      vitaminB1: vitaminB1 + other.vitaminB1,
      vitaminB2: vitaminB2 + other.vitaminB2,
      vitaminB6: vitaminB6 + other.vitaminB6,
      vitaminB12: vitaminB12 + other.vitaminB12,
      vitaminC: vitaminC + other.vitaminC,
    );
  }

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'fiber': fiber,
        'sodium': sodium,
        'potassium': potassium,
        'sugar': sugar,
        'calcium': calcium,
        'iron': iron,
        'magnesium': magnesium,
        'phosphorus': phosphorus,
        'zinc': zinc,
        'vitaminA': vitaminA,
        'vitaminB1': vitaminB1,
        'vitaminB2': vitaminB2,
        'vitaminB6': vitaminB6,
        'vitaminB12': vitaminB12,
        'vitaminC': vitaminC,
      };

  factory FoodNutrients.fromJson(Map<String, dynamic> json) => FoodNutrients(
        calories: (json['calories'] as num?)?.toDouble() ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        sodium: (json['sodium'] as num?)?.toDouble() ?? 0,
        potassium: (json['potassium'] as num?)?.toDouble() ?? 0,
        sugar: (json['sugar'] as num?)?.toDouble() ?? 0,
        calcium: (json['calcium'] as num?)?.toDouble() ?? 0,
        iron: (json['iron'] as num?)?.toDouble() ?? 0,
        magnesium: (json['magnesium'] as num?)?.toDouble() ?? 0,
        phosphorus: (json['phosphorus'] as num?)?.toDouble() ?? 0,
        zinc: (json['zinc'] as num?)?.toDouble() ?? 0,
        vitaminA: (json['vitaminA'] as num?)?.toDouble() ?? 0,
        vitaminB1: (json['vitaminB1'] as num?)?.toDouble() ?? 0,
        vitaminB2: (json['vitaminB2'] as num?)?.toDouble() ?? 0,
        vitaminB6: (json['vitaminB6'] as num?)?.toDouble() ?? 0,
        vitaminB12: (json['vitaminB12'] as num?)?.toDouble() ?? 0,
        vitaminC: (json['vitaminC'] as num?)?.toDouble() ?? 0,
      );
}
