import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/core/weight_record.dart';
import '../models/user/user_profile.dart';
import '../services/local_db.dart';

enum StatsPageStatus { idle, loading, success, error, empty }

class DailyStatPoint {
  final DateTime date;
  final double calories;
  final int waterMl;
  final double exerciseCalories;

  const DailyStatPoint({
    required this.date,
    required this.calories,
    required this.waterMl,
    required this.exerciseCalories,
  });
}

class StatsViewState {
  final StatsPageStatus status;
  final List<DailyStatPoint> dailyPoints;
  final List<WeightRecord> weightRecords;
  final UserProfile? profile;
  final double averageCalories;
  final int averageWaterMl;
  final double totalExerciseCalories;
  final double averageProtein;
  final String? errorMessage;

  const StatsViewState({
    this.status = StatsPageStatus.idle,
    this.dailyPoints = const [],
    this.weightRecords = const [],
    this.profile,
    this.averageCalories = 0,
    this.averageWaterMl = 0,
    this.totalExerciseCalories = 0,
    this.averageProtein = 0,
    this.errorMessage,
  });

  StatsViewState copyWith({
    StatsPageStatus? status,
    List<DailyStatPoint>? dailyPoints,
    List<WeightRecord>? weightRecords,
    UserProfile? profile,
    double? averageCalories,
    int? averageWaterMl,
    double? totalExerciseCalories,
    double? averageProtein,
    String? errorMessage,
  }) {
    return StatsViewState(
      status: status ?? this.status,
      dailyPoints: dailyPoints ?? this.dailyPoints,
      weightRecords: weightRecords ?? this.weightRecords,
      profile: profile ?? this.profile,
      averageCalories: averageCalories ?? this.averageCalories,
      averageWaterMl: averageWaterMl ?? this.averageWaterMl,
      totalExerciseCalories:
          totalExerciseCalories ?? this.totalExerciseCalories,
      averageProtein: averageProtein ?? this.averageProtein,
      errorMessage: errorMessage,
    );
  }
}

class StatsViewModel extends StateNotifier<StatsViewState> {
  StatsViewModel() : super(const StatsViewState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(
      status: StatsPageStatus.loading,
      errorMessage: null,
    );

    try {
      final today = DateTime.now();
      final end = DateTime(today.year, today.month, today.day + 1);
      final start = DateTime(today.year, today.month, today.day - 6);

      final foods = LocalDbService.getFoodRecordsByDateRange(start, end);
      final waterLogs = LocalDbService.getWaterLogsByDateRange(start, end);
      final exercises =
          LocalDbService.getExerciseRecordsByDateRange(start, end);
      final weightRecords = LocalDbService.getRecentWeightRecords();
      final profile = LocalDbService.getUserProfile();

      if (foods.isEmpty &&
          waterLogs.isEmpty &&
          exercises.isEmpty &&
          weightRecords.isEmpty) {
        state = StatsViewState(
          status: StatsPageStatus.empty,
          profile: profile,
        );
        return;
      }

      final dailyPoints = _buildDailyPoints(
        start: start,
        foods: foods,
        waterLogs: waterLogs,
        exercises: exercises,
      );

      final totalCalories = foods.fold<double>(
        0,
        (sum, record) => sum + record.calories,
      );
      final totalWaterMl = waterLogs.fold<int>(
        0,
        (sum, log) => sum + log.amountMl,
      );
      final totalExerciseCalories = exercises.fold<double>(
        0,
        (sum, record) => sum + record.caloriesBurned,
      );
      final totalProtein = foods.fold<double>(
        0,
        (sum, record) => sum + record.protein,
      );

      state = StatsViewState(
        status: StatsPageStatus.success,
        dailyPoints: dailyPoints,
        weightRecords: weightRecords,
        profile: profile,
        averageCalories: totalCalories / 7,
        averageWaterMl: (totalWaterMl / 7).round(),
        totalExerciseCalories: totalExerciseCalories,
        averageProtein: totalProtein / 7,
      );
    } catch (error) {
      state = StatsViewState(
        status: StatsPageStatus.error,
        errorMessage: '统计数据加载失败，请稍后重试',
      );
    }
  }

  List<DailyStatPoint> _buildDailyPoints({
    required DateTime start,
    required List<FoodRecord> foods,
    required List<WaterLog> waterLogs,
    required List<ExerciseRecord> exercises,
  }) {
    final points = <DailyStatPoint>[];

    for (var index = 0; index < 7; index++) {
      final currentDate = DateTime(
        start.year,
        start.month,
        start.day + index,
      );
      final nextDate = currentDate.add(const Duration(days: 1));

      final calories = foods
          .where(
            (record) =>
                !record.recordedAt.isBefore(currentDate) &&
                record.recordedAt.isBefore(nextDate),
          )
          .fold<double>(0, (sum, record) => sum + record.calories);

      final waterMl = waterLogs
          .where(
            (log) =>
                !log.recordedAt.isBefore(currentDate) &&
                log.recordedAt.isBefore(nextDate),
          )
          .fold<int>(0, (sum, log) => sum + log.amountMl);

      final exerciseCalories = exercises
          .where(
            (record) =>
                !record.recordedAt.isBefore(currentDate) &&
                record.recordedAt.isBefore(nextDate),
          )
          .fold<double>(0, (sum, record) => sum + record.caloriesBurned);

      points.add(
        DailyStatPoint(
          date: currentDate,
          calories: calories,
          waterMl: waterMl,
          exerciseCalories: exerciseCalories,
        ),
      );
    }

    return points.reversed.toList();
  }
}
