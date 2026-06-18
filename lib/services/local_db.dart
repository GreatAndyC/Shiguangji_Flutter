import 'package:hive_flutter/hive_flutter.dart';
import '../models/ai/ai_chat_session.dart';
import '../models/core/food_record.dart';
import '../models/core/exercise_record.dart';
import '../models/core/weight_record.dart';
import '../models/core/water_log.dart';
import '../models/user/user_profile.dart';
import '../models/user/app_settings.dart';

/// 本地数据库服务（Hive 基础 Box，JSON 序列化）
class LocalDbService {
  static const String foodRecordsBox = 'food_records';
  static const String exerciseRecordsBox = 'exercise_records';
  static const String weightRecordsBox = 'weight_records';
  static const String waterLogsBox = 'water_logs';
  static const String aiChatSessionsBox = 'ai_chat_sessions';
  static const String userProfileBox = 'user_profile';
  static const String appSettingsBox = 'app_settings';
  static const String aiConsentGrantedKey = 'ai_consent_granted';

  static int _nextFoodId = 1;
  static int _nextExerciseId = 1;
  static int _nextWeightId = 1;
  static int _nextWaterId = 1;

  /// 初始化数据库
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(foodRecordsBox);
    await Hive.openBox(exerciseRecordsBox);
    await Hive.openBox(weightRecordsBox);
    await Hive.openBox(waterLogsBox);
    await Hive.openBox(aiChatSessionsBox);
    await Hive.openBox(userProfileBox);
    await Hive.openBox(appSettingsBox);

    // 计算下一个可用 ID
    final foodBox = Hive.box(foodRecordsBox);
    if (foodBox.isNotEmpty) {
      _nextFoodId = foodBox.values
              .map((v) => (v as Map)['id'] as int)
              .fold<int>(0, (max, id) => id > max ? id : max) +
          1;
    }

    final exerciseBox = Hive.box(exerciseRecordsBox);
    if (exerciseBox.isNotEmpty) {
      _nextExerciseId = exerciseBox.values
              .map((v) => (v as Map)['id'] as int)
              .fold<int>(0, (max, id) => id > max ? id : max) +
          1;
    }

    final weightBox = Hive.box(weightRecordsBox);
    if (weightBox.isNotEmpty) {
      _nextWeightId = weightBox.values
              .map((v) => (v as Map)['id'] as int)
              .fold<int>(0, (max, id) => id > max ? id : max) +
          1;
    }

    final waterBox = Hive.box(waterLogsBox);
    if (waterBox.isNotEmpty) {
      _nextWaterId = waterBox.values
              .map((v) => (v as Map)['id'] as int)
              .fold<int>(0, (max, id) => id > max ? id : max) +
          1;
    }
  }

  // ─── FoodRecord ───

  static Future<void> addFoodRecord(FoodRecord record) async {
    record.id = _nextFoodId++;
    final box = Hive.box(foodRecordsBox);
    await box.put(record.id.toString(), record.toJson());
  }

  static List<FoodRecord> getFoodRecordsByDate(DateTime date) {
    final box = Hive.box(foodRecordsBox);
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return box.values
        .map((v) => FoodRecord.fromJson(v as Map))
        .where((r) => r.recordedAt.isAfter(start) && r.recordedAt.isBefore(end))
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static Future<void> deleteFoodRecord(int id) async {
    final box = Hive.box(foodRecordsBox);
    await box.delete(id.toString());
  }

  static List<FoodRecord> getAllFoodRecords() {
    final box = Hive.box(foodRecordsBox);
    return box.values.map((v) => FoodRecord.fromJson(v as Map)).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  // ─── ExerciseRecord ───

  static Future<void> addExerciseRecord(ExerciseRecord record) async {
    record.id = _nextExerciseId++;
    final box = Hive.box(exerciseRecordsBox);
    await box.put(record.id.toString(), record.toJson());
  }

  static List<ExerciseRecord> getExerciseRecordsByDateRange(
    DateTime start,
    DateTime end,
  ) {
    final box = Hive.box(exerciseRecordsBox);
    return box.values
        .map((v) => ExerciseRecord.fromJson(v as Map))
        .where(
          (record) =>
              !record.recordedAt.isBefore(start) &&
              record.recordedAt.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static List<ExerciseRecord> getExerciseRecordsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return getExerciseRecordsByDateRange(start, end);
  }

  static List<ExerciseRecord> getAllExerciseRecords() {
    final box = Hive.box(exerciseRecordsBox);
    return box.values.map((v) => ExerciseRecord.fromJson(v as Map)).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static Future<void> deleteExerciseRecord(int id) async {
    final box = Hive.box(exerciseRecordsBox);
    await box.delete(id.toString());
  }

  // ─── WeightRecord ───

  static Future<void> addWeightRecord(WeightRecord record) async {
    record.id = _nextWeightId++;
    final box = Hive.box(weightRecordsBox);
    await box.put(record.id.toString(), record.toJson());
  }

  static List<WeightRecord> getRecentWeightRecords({int limit = 7}) {
    final box = Hive.box(weightRecordsBox);
    final records = box.values
        .map((v) => WeightRecord.fromJson(v as Map))
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return records.take(limit).toList();
  }

  static List<WeightRecord> getAllWeightRecords() {
    final box = Hive.box(weightRecordsBox);
    return box.values.map((v) => WeightRecord.fromJson(v as Map)).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static Future<void> deleteWeightRecord(int id) async {
    final box = Hive.box(weightRecordsBox);
    await box.delete(id.toString());
  }

  // ─── WaterLog ───

  static Future<void> addWaterLog(WaterLog log) async {
    log.id = _nextWaterId++;
    final box = Hive.box(waterLogsBox);
    await box.put(log.id.toString(), log.toJson());
  }

  static List<WaterLog> getWaterLogsByDateRange(DateTime start, DateTime end) {
    final box = Hive.box(waterLogsBox);
    return box.values
        .map((v) => WaterLog.fromJson(v as Map))
        .where(
          (log) =>
              !log.recordedAt.isBefore(start) && log.recordedAt.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static List<WaterLog> getWaterLogsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return getWaterLogsByDateRange(start, end);
  }

  static List<WaterLog> getAllWaterLogs() {
    final box = Hive.box(waterLogsBox);
    return box.values.map((v) => WaterLog.fromJson(v as Map)).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static Future<void> deleteWaterLog(int id) async {
    final box = Hive.box(waterLogsBox);
    await box.delete(id.toString());
  }

  // ─── AiChatSession ───

  static List<AiChatSession> getAllAiChatSessions() {
    final box = Hive.box(aiChatSessionsBox);
    return box.values.map((v) => AiChatSession.fromJson(v as Map)).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  static Future<void> saveAiChatSession(AiChatSession session) async {
    final box = Hive.box(aiChatSessionsBox);
    await box.put(session.id, session.toJson());
  }

  static Future<void> deleteAiChatSession(String id) async {
    final box = Hive.box(aiChatSessionsBox);
    await box.delete(id);
  }

  static List<FoodRecord> getFoodRecordsByDateRange(
      DateTime start, DateTime end) {
    final box = Hive.box(foodRecordsBox);
    return box.values
        .map((v) => FoodRecord.fromJson(v as Map))
        .where(
          (record) =>
              !record.recordedAt.isBefore(start) &&
              record.recordedAt.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  // ─── UserProfile ───

  static UserProfile? getUserProfile() {
    final box = Hive.box(userProfileBox);
    final data = box.get('profile');
    if (data == null) return null;
    return UserProfile.fromJson(data as Map);
  }

  static Future<void> saveUserProfile(UserProfile profile) async {
    final box = Hive.box(userProfileBox);
    await box.put('profile', profile.toJson());
  }

  // ─── AppSettings ───

  static AppSettings? getAppSettings() {
    final box = Hive.box(appSettingsBox);
    final data = box.get('settings');
    if (data == null) return null;
    return AppSettings.fromJson(data as Map);
  }

  static Future<void> saveAppSettings(AppSettings settings) async {
    final box = Hive.box(appSettingsBox);
    await box.put('settings', settings.toJson());
  }

  static bool getAiConsentGranted() {
    final box = Hive.box(appSettingsBox);
    return box.get(aiConsentGrantedKey, defaultValue: false) as bool? ?? false;
  }

  static Future<void> saveAiConsentGranted(bool granted) async {
    final box = Hive.box(appSettingsBox);
    await box.put(aiConsentGrantedKey, granted);
  }

  /// 清空全部本地数据，供 UI 基线测试与调试脚本复用
  static Future<void> resetAllData() async {
    await Hive.box(foodRecordsBox).clear();
    await Hive.box(exerciseRecordsBox).clear();
    await Hive.box(weightRecordsBox).clear();
    await Hive.box(waterLogsBox).clear();
    await Hive.box(aiChatSessionsBox).clear();
    await Hive.box(userProfileBox).clear();
    await Hive.box(appSettingsBox).clear();

    _nextFoodId = 1;
    _nextExerciseId = 1;
    _nextWeightId = 1;
    _nextWaterId = 1;
  }
}
