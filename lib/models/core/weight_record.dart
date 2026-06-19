class WeightRecord {
  int id;
  double weight;
  DateTime recordedAt;
  String? note;

  WeightRecord({
    required this.id,
    required this.weight,
    required this.recordedAt,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'weight': weight,
        'recordedAt': recordedAt.toIso8601String(),
        'note': note,
      };

  factory WeightRecord.fromJson(Map<dynamic, dynamic> json) => WeightRecord(
        id: json['id'] as int,
        weight: (json['weight'] as num).toDouble(),
        recordedAt: DateTime.parse(json['recordedAt'] as String),
        note: json['note'] as String?,
      );
}
