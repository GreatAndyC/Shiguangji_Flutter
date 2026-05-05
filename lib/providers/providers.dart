import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user/user_profile.dart';
import '../models/user/app_settings.dart';
import '../models/core/food_record.dart';
import '../services/local_db.dart';

/// 用户档案 Provider
final userProfileProvider = Provider<UserProfile?>((ref) {
  return LocalDbService.getUserProfile();
});

/// 应用设置 Provider
final appSettingsProvider = Provider<AppSettings?>((ref) {
  return LocalDbService.getAppSettings();
});

/// 当前日期 Provider
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 某日食物记录 Provider
final dailyFoodRecordsProvider =
    Provider.family<List<FoodRecord>, DateTime>((ref, date) {
  return LocalDbService.getFoodRecordsByDate(date);
});

/// 当日总热量 Provider
final dailyCaloriesProvider =
    Provider.family<double, DateTime>((ref, date) {
  final records = LocalDbService.getFoodRecordsByDate(date);
  return records.fold<double>(0, (sum, r) => sum + r.calories);
});

/// 是否已初始化（完成 Onboarding）
final isOnboardingCompleteProvider = Provider<bool>((ref) {
  final profile = LocalDbService.getUserProfile();
  return profile?.hasCompletedOnboarding ?? false;
});
