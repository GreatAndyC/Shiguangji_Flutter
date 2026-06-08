import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/user/user_profile.dart';
import '../services/local_db.dart';

enum HomePageStatus { idle, loading, success, error, empty }

class HomeViewState {
  final HomePageStatus status;
  final DateTime selectedDate;
  final UserProfile? profile;
  final List<FoodRecord> foodRecords;
  final List<WaterLog> waterLogs;
  final List<ExerciseRecord> exerciseRecords;
  final String? errorMessage;

  const HomeViewState({
    this.status = HomePageStatus.idle,
    required this.selectedDate,
    this.profile,
    this.foodRecords = const [],
    this.waterLogs = const [],
    this.exerciseRecords = const [],
    this.errorMessage,
  });

  HomeViewState copyWith({
    HomePageStatus? status,
    DateTime? selectedDate,
    UserProfile? profile,
    List<FoodRecord>? foodRecords,
    List<WaterLog>? waterLogs,
    List<ExerciseRecord>? exerciseRecords,
    String? errorMessage,
  }) {
    return HomeViewState(
      status: status ?? this.status,
      selectedDate: selectedDate ?? this.selectedDate,
      profile: profile ?? this.profile,
      foodRecords: foodRecords ?? this.foodRecords,
      waterLogs: waterLogs ?? this.waterLogs,
      exerciseRecords: exerciseRecords ?? this.exerciseRecords,
      errorMessage: errorMessage,
    );
  }
}

class HomeViewModel extends StateNotifier<HomeViewState> {
  HomeViewModel(DateTime initialDate)
      : super(HomeViewState(selectedDate: initialDate)) {
    loadForDate(initialDate);
  }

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
      final hasAnyData =
          foods.isNotEmpty || waterLogs.isNotEmpty || exercises.isNotEmpty;

      state = state.copyWith(
        status: hasAnyData ? HomePageStatus.success : HomePageStatus.empty,
        selectedDate: normalizedDate,
        profile: profile,
        foodRecords: foods,
        waterLogs: waterLogs,
        exerciseRecords: exercises,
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
}
