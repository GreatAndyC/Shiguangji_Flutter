import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user/app_settings.dart';
import '../models/food/food_record.dart';
import '../models/user/user_profile.dart';

/// 本地存储服务
class StorageService {
  static final StorageService shared = StorageService();

  late SharedPreferences _prefs;
  bool _initialized = false;

  StorageService();

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // MARK: - App Settings

  static const String _settingsKey = 'app_settings';

  Future<void> saveSettings(AppSettings settings) async {
    await init();
    final json = jsonEncode(settings.toJson());
    await _prefs.setString(_settingsKey, json);
  }

  AppSettings? loadSettings() {
    final json = _prefs.getString(_settingsKey);
    if (json == null) return null;
    try {
      return AppSettings.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }

  // MARK: - User Profile

  static const String _profileKey = 'user_profile';

  Future<void> saveProfile(UserProfile profile) async {
    await init();
    final json = jsonEncode(profile.toJson());
    await _prefs.setString(_profileKey, json);
  }

  UserProfile? loadProfile() {
    final json = _prefs.getString(_profileKey);
    if (json == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }

  // MARK: - Food Records

  static const String _recordsKey = 'food_records';

  Future<void> saveFoodRecords(List<FoodRecord> records) async {
    await init();
    final json = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs.setString(_recordsKey, json);
  }

  List<FoodRecord> loadFoodRecords() {
    final json = _prefs.getString(_recordsKey);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((e) => FoodRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addFoodRecord(FoodRecord record) async {
    final records = loadFoodRecords();
    records.add(record);
    await saveFoodRecords(records);
  }

  // MARK: - Onboarding

  static const String _onboardingKey = 'has_completed_onboarding';

  Future<void> setOnboardingComplete(bool complete) async {
    await init();
    await _prefs.setBool(_onboardingKey, complete);
  }

  bool hasCompletedOnboarding() {
    return _prefs.getBool(_onboardingKey) ?? false;
  }

  // MARK: - Generic Methods

  Future<void> setString(String key, String value) async {
    await init();
    await _prefs.setString(key, value);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setBool(String key, bool value) async {
    await init();
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setDouble(String key, double value) async {
    await init();
    await _prefs.setDouble(key, value);
  }

  double? getDouble(String key) => _prefs.getDouble(key);

  Future<void> remove(String key) async {
    await init();
    await _prefs.remove(key);
  }

  Future<void> clear() async {
    await init();
    await _prefs.clear();
  }
}
