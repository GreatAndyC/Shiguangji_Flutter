class ExerciseRecord {
  int id;
  String name;
  double caloriesBurned;
  int durationMinutes;
  DateTime recordedAt;

  ExerciseRecord({
    required this.id,
    required this.name,
    this.caloriesBurned = 0,
    this.durationMinutes = 0,
    required this.recordedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'caloriesBurned': caloriesBurned,
    'durationMinutes': durationMinutes,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory ExerciseRecord.fromJson(Map<dynamic, dynamic> json) => ExerciseRecord(
    id: json['id'] as int,
    name: json['name'] as String,
    caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
    durationMinutes: json['durationMinutes'] as int? ?? 0,
    recordedAt: DateTime.parse(json['recordedAt'] as String),
  );
}
