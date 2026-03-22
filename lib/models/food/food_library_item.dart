import 'food_nutrients.dart';
import '../enums/model_enums.dart';

/// 食物库条目 - 官方食物数据
class FoodLibraryItem {
  final String id;
  final String nameEn;
  final String nameCn;

  // 核心营养素 (每100g)
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final double fiber;
  final double sodium;
  final double potassium;

  // 额外营养素
  final double sugar;
  final double calcium;
  final double iron;
  final double magnesium;
  final double phosphorus;
  final double zinc;
  final double vitaminA;
  final double vitaminB1;
  final double vitaminB2;
  final double vitaminB6;
  final double vitaminB12;
  final double vitaminC;

  // 分类与标记
  final FoodCategory category;
  final bool isOfficial;

  // 图片标识
  final String? imageId;

  FoodLibraryItem({
    String? id,
    this.nameEn = '',
    this.nameCn = '',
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
    this.category = FoodCategory.other,
    this.isOfficial = true,
    this.imageId,
  }) : id = id ?? _generateId(nameCn);

  static String _generateId(String nameCn) {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  /// 获取营养成分
  FoodNutrients get nutrients => FoodNutrients(
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
        fiber: fiber,
        sodium: sodium,
        potassium: potassium,
        sugar: sugar,
        calcium: calcium,
        iron: iron,
        magnesium: magnesium,
        phosphorus: phosphorus,
        zinc: zinc,
        vitaminA: vitaminA,
        vitaminB1: vitaminB1,
        vitaminB2: vitaminB2,
        vitaminB6: vitaminB6,
        vitaminB12: vitaminB12,
        vitaminC: vitaminC,
      );

  /// 根据英文名生成 imageId
  String get generatedImageId {
    var name = nameEn.toLowerCase();
    // 替换常见分隔符为下划线
    final separators = RegExp(r'[, -/\\]');
    name = name.split(separators).join('_');
    // 只保留字母、数字、下划线
    name = name.replaceAll(RegExp(r'[^a-z0-9_]'), '');
    // 合并多个下划线
    while (name.contains('__')) {
      name = name.replaceAll('__', '_');
    }
    // 去除首尾下划线
    name = name.trim().replaceAll(RegExp(r'^_+|_+$'), '');
    // 限制长度
    if (name.length > 50) {
      name = name.substring(0, 50).trim().replaceAll(RegExp(r'^_+|_+$'), '');
    }
    return name;
  }

  /// 获取图片名称
  String get imageName => imageId?.isNotEmpty == true ? imageId! : generatedImageId;

  /// 显示名称
  String get displayName => nameCn.isNotEmpty ? nameCn : nameEn;

  /// 是否本地有图片
  bool get hasLocalImage => imageId != null && imageId!.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameCn': nameCn,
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
        'category': category.label,
        'isOfficial': isOfficial,
        'imageId': imageId,
      };

  factory FoodLibraryItem.fromJson(Map<String, dynamic> json) => FoodLibraryItem(
        id: json['id'] as String?,
        nameEn: json['nameEn'] as String? ?? '',
        nameCn: json['nameCn'] as String? ?? '',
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
        category: FoodCategory.fromLabel(json['category'] as String? ?? '其他'),
        isOfficial: json['isOfficial'] as bool? ?? true,
        imageId: json['imageId'] as String?,
      );
}
