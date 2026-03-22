/// 菜品记录 DTO - 匹配后端 /upload 接口返回的 DishResponse 结构
class DishRecordDTO {
  // 对应后端 PostgreSQL 的 ID
  final int id;

  // 对应后端返回的图片 URL 路径，例如 /uploads/xxxx.jpg
  final String imageUrl;

  // 以下字段用于更新本地记录
  final String dishName;
  final double? calories;
  final String? foodDescription;
  final DateTime recognizedAt;
  final bool eaten;

  DishRecordDTO({
    required this.id,
    required this.imageUrl,
    required this.dishName,
    this.calories,
    this.foodDescription,
    required this.recognizedAt,
    required this.eaten,
  });

  /// 从 JSON 创建，处理 snake_case 键名映射
  factory DishRecordDTO.fromJson(Map<String, dynamic> json) {
    // 处理 calories 可能是 String 或 Number 的情况
    double? parseCalories(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return DishRecordDTO(
      id: json['id'] as int,
      imageUrl: json['image_url'] as String? ?? json['imageUrl'] as String? ?? '',
      dishName: json['dish_name'] as String? ?? json['dishName'] as String? ?? '',
      calories: parseCalories(json['calories']),
      foodDescription: json['description'] as String? ?? json['foodDescription'] as String?,
      recognizedAt: json['recognized_at'] != null
          ? DateTime.parse(json['recognized_at'] as String)
          : json['recognizedAt'] != null
              ? DateTime.parse(json['recognizedAt'] as String)
              : DateTime.now(),
      eaten: json['eaten'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'image_url': imageUrl,
        'dish_name': dishName,
        'calories': calories,
        'description': foodDescription,
        'recognized_at': recognizedAt.toIso8601String(),
        'eaten': eaten,
      };
}
