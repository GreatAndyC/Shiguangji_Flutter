import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user/user_profile.dart';
import '../models/user/app_settings.dart';
import '../models/core/food_record.dart';
import 'refresh_providers.dart';
import '../services/local_db.dart';
import '../viewmodels/ai_chat_viewmodel.dart';
import '../viewmodels/exercise_entry_viewmodel.dart';
import '../viewmodels/food_entry_viewmodel.dart';
import '../viewmodels/history_viewmodel.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/stats_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../viewmodels/water_entry_viewmodel.dart';
import '../viewmodels/weight_entry_viewmodel.dart';

/// 用户档案 Provider
final userProfileProvider = Provider<UserProfile?>((ref) {
  return LocalDbService.getUserProfile();
});

/// 应用设置 Provider
final appSettingsProvider = Provider<AppSettings?>((ref) {
  return LocalDbService.getAppSettings();
});

/// 响应式应用设置 Provider
final runtimeAppSettingsProvider = Provider<AppSettings?>((ref) {
  ref.watch(recordsVersionProvider);
  return LocalDbService.getAppSettings();
});

/// 当前日期 Provider
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 某日食物记录 Provider
final dailyFoodRecordsProvider =
    Provider.family<List<FoodRecord>, DateTime>((ref, date) {
  ref.watch(recordsVersionProvider);
  return LocalDbService.getFoodRecordsByDate(date);
});

/// 当日总热量 Provider
final dailyCaloriesProvider = Provider.family<double, DateTime>((ref, date) {
  ref.watch(recordsVersionProvider);
  final records = LocalDbService.getFoodRecordsByDate(date);
  return records.fold<double>(0, (sum, r) => sum + r.calories);
});

/// 是否已完成 Onboarding
final isOnboardingCompleteProvider = Provider<bool>((ref) {
  final profile = LocalDbService.getUserProfile();
  return profile?.hasCompletedOnboarding ?? false;
});

/// 设置页 ViewModel Provider
final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsViewState>((ref) {
  final viewModel = SettingsViewModel(ref);
  ref.listen<int>(recordsVersionProvider, (_, __) {
    viewModel.load();
  });
  return viewModel;
});

/// 首页 ViewModel Provider
final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, HomeViewState>((ref) {
  final viewModel = HomeViewModel(ref);
  ref.listen<DateTime>(selectedDateProvider, (_, next) {
    viewModel.loadForDate(next);
  });
  ref.listen<int>(recordsVersionProvider, (_, __) {
    viewModel.refresh();
  });
  return viewModel;
});

/// 统计页 ViewModel Provider
final statsViewModelProvider =
    StateNotifierProvider<StatsViewModel, StatsViewState>((ref) {
  final viewModel = StatsViewModel();
  ref.listen<int>(recordsVersionProvider, (_, __) {
    viewModel.load();
  });
  return viewModel;
});

/// 历史页 ViewModel Provider
final historyViewModelProvider =
    StateNotifierProvider<HistoryViewModel, HistoryViewState>((ref) {
  final viewModel = HistoryViewModel(ref);
  ref.listen<int>(recordsVersionProvider, (_, __) {
    viewModel.load();
  });
  return viewModel;
});

/// AI 页面 ViewModel Provider
final aiChatViewModelProvider =
    StateNotifierProvider<AiChatViewModel, AiChatViewState>((ref) {
  final viewModel = AiChatViewModel();
  ref.listen<int>(recordsVersionProvider, (_, __) {
    viewModel.load();
  });
  return viewModel;
});

/// 饮水录入 ViewModel Provider
final waterEntryViewModelProvider =
    StateNotifierProvider.autoDispose<WaterEntryViewModel, WaterEntryViewState>(
        (ref) {
  return WaterEntryViewModel(ref);
});

/// 体重录入 ViewModel Provider
final weightEntryViewModelProvider = StateNotifierProvider.autoDispose<
    WeightEntryViewModel, WeightEntryViewState>((ref) {
  return WeightEntryViewModel(ref);
});

/// 运动录入 ViewModel Provider
final exerciseEntryViewModelProvider = StateNotifierProvider.autoDispose<
    ExerciseEntryViewModel, ExerciseEntryViewState>((ref) {
  return ExerciseEntryViewModel(ref);
});

/// 饮食录入 ViewModel Provider
final foodEntryViewModelProvider = StateNotifierProvider.autoDispose
    .family<FoodEntryViewModel, FoodEntryViewState, MealType>((ref, mealType) {
  return FoodEntryViewModel(ref, mealType);
});
