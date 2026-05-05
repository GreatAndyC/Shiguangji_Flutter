class WaterLog {
  int id;
  int amountMl;
  DateTime recordedAt;

  WaterLog({
    required this.id,
    required this.amountMl,
    required this.recordedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory WaterLog.fromJson(Map<dynamic, dynamic> json) => WaterLog(
    id: json['id'] as int,
    amountMl: json['amountMl'] as int,
    recordedAt: DateTime.parse(json['recordedAt'] as String),
  );
}
