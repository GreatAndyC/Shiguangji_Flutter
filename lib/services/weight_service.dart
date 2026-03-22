import 'package:hive/hive.dart';

/// Weight Service for managing weight records
class WeightService {
  static final WeightService shared = WeightService();

  WeightService();

  /// Save a new weight record
  Future<void> saveWeight({
    required double weight,
    required DateTime date,
    String? note,
  }) async {
    final box = await Hive.openBox<dynamic>('weight_records');

    final record = WeightRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      weight: weight,
      date: date,
      note: note,
    );

    await box.add(record);

    // Sync to user profile
    await _syncWeightToProfile(weight);

    debugPrint('Weight record saved: ${weight}kg at $date');
  }

  /// Get all weight records
  Future<List<WeightRecord>> getAllRecords() async {
    final box = await Hive.openBox<dynamic>('weight_records');
    return box.values
        .whereType<WeightRecord>()
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get the latest weight record
  Future<WeightRecord?> getLatestRecord() async {
    final records = await getAllRecords();
    return records.isNotEmpty ? records.first : null;
  }

  /// Delete a weight record
  Future<void> deleteRecord(String id) async {
    final box = await Hive.openBox<dynamic>('weight_records');
    final index = box.values.toList().indexWhere((r) => (r as WeightRecord).id == id);
    if (index != -1) {
      await box.deleteAt(index);
    }
  }

  /// Sync weight to user profile
  Future<void> _syncWeightToProfile(double weight) async {
    try {
      final profileBox = await Hive.openBox<dynamic>('user_profile');
      if (profileBox.isNotEmpty) {
        final profile = profileBox.getAt(0);
        if (profile != null) {
          profile.weight = weight;
          await profile.save();
        }
      }
    } catch (e) {
      debugPrint('Failed to sync weight to profile: $e');
    }
  }
}

/// Weight Record model
class WeightRecord {
  final String id;
  final double weight;
  final DateTime date;
  final String? note;

  WeightRecord({
    required this.id,
    required this.weight,
    required this.date,
    this.note,
  });
}

// Extension for debugPrint since we don't have Flutter import here
void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
