/// 运动记录
class ExerciseRecord {
  final String id;
  final String name; // 运动名称
  final double duration; // 持续时间（分钟）
  final double calories; // 消耗热量 (kcal)
  final DateTime recordDate;
  final DateTime createdAt;

  ExerciseRecord({
    String? id,
    required this.name,
    required this.duration,
    required this.calories,
    required this.recordDate,
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'duration': duration,
        'calories': calories,
        'recordDate': recordDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory ExerciseRecord.fromJson(Map<String, dynamic> json) => ExerciseRecord(
        id: json['id'] as String?,
        name: json['name'] as String,
        duration: (json['duration'] as num).toDouble(),
        calories: (json['calories'] as num).toDouble(),
        recordDate: DateTime.parse(json['recordDate'] as String),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}

/// 健康记录（体重、饮水等）
class HealthRecord {
  final String id;
  final double? weight; // 体重 (kg)
  final double? waterIntake; // 饮水量 (ml)
  final String? note; // 备注
  final DateTime recordDate;
  final DateTime createdAt;

  HealthRecord({
    String? id,
    this.weight,
    this.waterIntake,
    this.note,
    required this.recordDate,
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'weight': weight,
        'waterIntake': waterIntake,
        'note': note,
        'recordDate': recordDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
        id: json['id'] as String?,
        weight: (json['weight'] as num?)?.toDouble(),
        waterIntake: (json['waterIntake'] as num?)?.toDouble(),
        note: json['note'] as String?,
        recordDate: DateTime.parse(json['recordDate'] as String),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}
