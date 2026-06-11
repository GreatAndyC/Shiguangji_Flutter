import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/home/home_meal_section.dart';
import '../models/user/app_settings.dart';
import '../models/user/user_profile.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum HomePageStatus { idle, loading, success, error, empty }

class HomeMacroTargets {
  final int carbs;
  final int protein;
  final int fat;

  const HomeMacroTargets({
    required this.carbs,
    required this.protein,
    required this.fat,
  });
}

class HomeViewState {
  final HomePageStatus status;
  final DateTime selectedDate;
  final UserProfile? profile;
  final AppSettings? settings;
  final List<FoodRecord> foodRecords;
  final List<FoodRecord> timelineFoodRecords;
  final List<HomeMealSection> mealSections;
  final List<WaterLog> waterLogs;
  final List<ExerciseRecord> exerciseRecords;
  final int consumedCalories;
  final int burnedCalories;
  final int remainingCalories;
  final int waterMl;
  final int exerciseMinutes;
  final int consumedCarbs;
  final int consumedProtein;
  final int consumedFat;
  final HomeMacroTargets macroTargets;
  final MealType suggestedMealType;
  final String suggestedMealTitle;
  final String? errorMessage;

  const HomeViewState({
    this.status = HomePageStatus.idle,
    required this.selectedDate,
    this.profile,
    this.settings,
    this.foodRecords = const [],
    this.timelineFoodRecords = const [],
    this.mealSections = const [],
    this.waterLogs = const [],
    this.exerciseRecords = const [],
    this.consumedCalories = 0,
    this.burnedCalories = 0,
    this.remainingCalories = 0,
    this.waterMl = 0,
    this.exerciseMinutes = 0,
    this.consumedCarbs = 0,
    this.consumedProtein = 0,
    this.consumedFat = 0,
    this.macroTargets = const HomeMacroTargets(
      carbs: 250,
      protein: 100,
      fat: 67,
    ),
    this.suggestedMealType = MealType.breakfast,
    this.suggestedMealTitle = '记录饮食',
    this.errorMessage,
  });

  HomeViewState copyWith({
    HomePageStatus? status,
    DateTime? selectedDate,
    UserProfile? profile,
    AppSettings? settings,
    List<FoodRecord>? foodRecords,
    List<FoodRecord>? timelineFoodRecords,
    List<HomeMealSection>? mealSections,
    List<WaterLog>? waterLogs,
    List<ExerciseRecord>? exerciseRecords,
    int? consumedCalories,
    int? burnedCalories,
    int? remainingCalories,
    int? waterMl,
    int? exerciseMinutes,
    int? consumedCarbs,
    int? consumedProtein,
    int? consumedFat,
    HomeMacroTargets? macroTargets,
    MealType? suggestedMealType,
    String? suggestedMealTitle,
    String? errorMessage,
  }) {
    return HomeViewState(
      status: status ?? this.status,
      selectedDate: selectedDate ?? this.selectedDate,
      profile: profile ?? this.profile,
      settings: settings ?? this.settings,
      foodRecords: foodRecords ?? this.foodRecords,
      timelineFoodRecords: timelineFoodRecords ?? this.timelineFoodRecords,
      mealSections: mealSections ?? this.mealSections,
      waterLogs: waterLogs ?? this.waterLogs,
      exerciseRecords: exerciseRecords ?? this.exerciseRecords,
      consumedCalories: consumedCalories ?? this.consumedCalories,
      burnedCalories: burnedCalories ?? this.burnedCalories,
      remainingCalories: remainingCalories ?? this.remainingCalories,
      waterMl: waterMl ?? this.waterMl,
      exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
      consumedCarbs: consumedCarbs ?? this.consumedCarbs,
      consumedProtein: consumedProtein ?? this.consumedProtein,
      consumedFat: consumedFat ?? this.consumedFat,
      macroTargets: macroTargets ?? this.macroTargets,
      suggestedMealType: suggestedMealType ?? this.suggestedMealType,
      suggestedMealTitle: suggestedMealTitle ?? this.suggestedMealTitle,
      errorMessage: errorMessage,
    );
  }
}

class HomeViewModel extends StateNotifier<HomeViewState> {
  HomeViewModel(this.ref)
      : super(
          HomeViewState(
            selectedDate: DateTime.now(),
          ),
        ) {
    loadForDate(state.selectedDate);
  }

  final Ref ref;

  Future<void> loadForDate(DateTime date) async {
    state = state.copyWith(
      status: HomePageStatus.loading,
      selectedDate: date,
      errorMessage: null,
    );

    try {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final foods = LocalDbService.getFoodRecordsByDate(normalizedDate);
      final waterLogs = LocalDbService.getWaterLogsByDate(normalizedDate);
      final exercises = LocalDbService.getExerciseRecordsByDate(normalizedDate);
      final profile = LocalDbService.getUserProfile();
      final settings = LocalDbService.getAppSettings();

      final consumedCalories =
          foods.fold<double>(0, (sum, item) => sum + item.calories).round();
      final burnedCalories = exercises
          .fold<double>(0, (sum, item) => sum + item.caloriesBurned)
          .round();
      final waterMl =
          waterLogs.fold<int>(0, (sum, item) => sum + item.amountMl);
      final exerciseMinutes =
          exercises.fold<int>(0, (sum, item) => sum + item.durationMinutes);
      final consumedCarbs =
          foods.fold<double>(0, (sum, item) => sum + item.carbs).round();
      final consumedProtein =
          foods.fold<double>(0, (sum, item) => sum + item.protein).round();
      final consumedFat =
          foods.fold<double>(0, (sum, item) => sum + item.fat).round();
      final macroTargets = _buildMacroTargets(profile);
      final suggestedMealType = _resolveSuggestedMealType(settings);
      final timelineFoodRecords = _sortTimelineFoodRecords(foods);
      final mealSections = _buildMealSections(timelineFoodRecords);
      final hasAnyData =
          foods.isNotEmpty || waterLogs.isNotEmpty || exercises.isNotEmpty;

      state = state.copyWith(
        status: hasAnyData ? HomePageStatus.success : HomePageStatus.empty,
        selectedDate: normalizedDate,
        profile: profile,
        settings: settings,
        foodRecords: foods,
        timelineFoodRecords: timelineFoodRecords,
        mealSections: mealSections,
        waterLogs: waterLogs,
        exerciseRecords: exercises,
        consumedCalories: consumedCalories,
        burnedCalories: burnedCalories,
        remainingCalories: (profile?.dailyCalorieTarget ?? 2000) -
            consumedCalories +
            burnedCalories,
        waterMl: waterMl,
        exerciseMinutes: exerciseMinutes,
        consumedCarbs: consumedCarbs,
        consumedProtein: consumedProtein,
        consumedFat: consumedFat,
        macroTargets: macroTargets,
        suggestedMealType: suggestedMealType,
        suggestedMealTitle: _mealTitle(suggestedMealType),
      );
    } catch (error) {
      state = state.copyWith(
        status: HomePageStatus.error,
        errorMessage: '首页数据加载失败，请稍后重试',
      );
    }
  }

  Future<void> refresh() async {
    await loadForDate(state.selectedDate);
  }

  Future<void> quickAddWater(int amountMl) async {
    final selectedDate = state.selectedDate;
    final now = DateTime.now();
    final recordedAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      now.hour,
      now.minute,
      now.second,
    );

    await LocalDbService.addWaterLog(
      WaterLog(
        id: 0,
        amountMl: amountMl,
        recordedAt: recordedAt,
      ),
    );
    ref.read(recordsVersionProvider.notifier).state++;
    await loadForDate(state.selectedDate);
  }

  List<FoodRecord> _sortTimelineFoodRecords(List<FoodRecord> records) {
    final sortedRecords = [...records];
    sortedRecords.sort(
      (left, right) => left.recordedAt.compareTo(right.recordedAt),
    );
    return sortedRecords;
  }

  List<HomeMealSection> _buildMealSections(List<FoodRecord> records) {
    return MealType.values.map((mealType) {
      final mealRecords =
          records.where((record) => record.mealType == mealType).toList();
      final totalCalories = mealRecords
          .fold<double>(0, (sum, record) => sum + record.calories)
          .round();
      return HomeMealSection(
        mealType: mealType,
        records: mealRecords,
        totalCalories: totalCalories,
      );
    }).toList();
  }

  HomeMacroTargets _buildMacroTargets(UserProfile? profile) {
    final goalCalories = profile?.dailyCalorieTarget ?? 2000;
    return HomeMacroTargets(
      carbs: (goalCalories * 0.5 / 4).round(),
      protein: (goalCalories * 0.2 / 4).round(),
      fat: (goalCalories * 0.3 / 9).round(),
    );
  }

  MealType _resolveSuggestedMealType(AppSettings? settings) {
    final now = DateTime.now();
    final breakfastHour = settings?.breakfastStartHour ?? 7;
    final lunchHour = settings?.lunchStartHour ?? 12;
    final dinnerHour = settings?.dinnerStartHour ?? 18;

    if (now.hour >= dinnerHour) {
      return MealType.dinner;
    }
    if (now.hour >= lunchHour) {
      return MealType.lunch;
    }
    if (now.hour >= breakfastHour) {
      return MealType.breakfast;
    }
    return MealType.snack;
  }

  String _mealTitle(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast:
        return '记录早餐';
      case MealType.lunch:
        return '记录午餐';
      case MealType.dinner:
        return '记录晚餐';
      case MealType.snack:
        return '记录加餐';
    }
  }
}
