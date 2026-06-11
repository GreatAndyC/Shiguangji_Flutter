import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/weight_record.dart';
import '../models/user/user_profile.dart';
import '../services/local_db.dart';

enum StatsPageStatus { idle, loading, success, error }

enum StatsTimeRange { week, month, year, all }

class WeightTrendPoint {
  final DateTime date;
  final double weight;

  const WeightTrendPoint({
    required this.date,
    required this.weight,
  });
}

class StatsViewState {
  final StatsPageStatus status;
  final UserProfile? profile;
  final StatsTimeRange selectedRange;
  final List<WeightRecord> allWeightRecords;
  final List<WeightTrendPoint> visibleTrendPoints;
  final double currentWeightKg;
  final double targetWeightKg;
  final double bmiValue;
  final String bmiLabel;
  final double distanceToTargetKg;
  final int basalMetabolism;
  final double trendDeltaKg;
  final String? errorMessage;

  const StatsViewState({
    this.status = StatsPageStatus.idle,
    this.profile,
    this.selectedRange = StatsTimeRange.month,
    this.allWeightRecords = const [],
    this.visibleTrendPoints = const [],
    this.currentWeightKg = 0,
    this.targetWeightKg = 0,
    this.bmiValue = 0,
    this.bmiLabel = '未知',
    this.distanceToTargetKg = 0,
    this.basalMetabolism = 0,
    this.trendDeltaKg = 0,
    this.errorMessage,
  });

  bool get hasWeightData => visibleTrendPoints.isNotEmpty;

  StatsViewState copyWith({
    StatsPageStatus? status,
    UserProfile? profile,
    StatsTimeRange? selectedRange,
    List<WeightRecord>? allWeightRecords,
    List<WeightTrendPoint>? visibleTrendPoints,
    double? currentWeightKg,
    double? targetWeightKg,
    double? bmiValue,
    String? bmiLabel,
    double? distanceToTargetKg,
    int? basalMetabolism,
    double? trendDeltaKg,
    String? errorMessage,
  }) {
    return StatsViewState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      selectedRange: selectedRange ?? this.selectedRange,
      allWeightRecords: allWeightRecords ?? this.allWeightRecords,
      visibleTrendPoints: visibleTrendPoints ?? this.visibleTrendPoints,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      bmiValue: bmiValue ?? this.bmiValue,
      bmiLabel: bmiLabel ?? this.bmiLabel,
      distanceToTargetKg: distanceToTargetKg ?? this.distanceToTargetKg,
      basalMetabolism: basalMetabolism ?? this.basalMetabolism,
      trendDeltaKg: trendDeltaKg ?? this.trendDeltaKg,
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
      final profile = LocalDbService.getUserProfile();
      final weightRecords = LocalDbService.getAllWeightRecords();
      final currentWeightKg = weightRecords.isNotEmpty
          ? weightRecords.first.weight
          : (profile?.weightKg ?? 0);
      final targetWeightKg = profile?.targetWeightKg ?? 0;

      final nextState = _buildState(
        profile: profile,
        allWeightRecords: weightRecords,
        selectedRange: state.selectedRange,
        currentWeightKg: currentWeightKg,
        targetWeightKg: targetWeightKg,
      );

      state = nextState.copyWith(status: StatsPageStatus.success);
    } catch (error) {
      state = state.copyWith(
        status: StatsPageStatus.error,
        errorMessage: '统计数据加载失败，请稍后重试',
      );
    }
  }

  void updateRange(StatsTimeRange range) {
    if (range == state.selectedRange) {
      return;
    }

    state = _buildState(
      profile: state.profile,
      allWeightRecords: state.allWeightRecords,
      selectedRange: range,
      currentWeightKg: state.currentWeightKg,
      targetWeightKg: state.targetWeightKg,
    ).copyWith(status: StatsPageStatus.success);
  }

  StatsViewState _buildState({
    required UserProfile? profile,
    required List<WeightRecord> allWeightRecords,
    required StatsTimeRange selectedRange,
    required double currentWeightKg,
    required double targetWeightKg,
  }) {
    final aggregatedRecords = _aggregateRecordsByDay(allWeightRecords);
    final visibleTrendPoints = _buildVisibleTrendPoints(
      records: aggregatedRecords,
      range: selectedRange,
    );
    final heightCm = profile?.heightCm ?? 0;
    final bmiValue = _calculateBmi(
      heightCm: heightCm,
      weightKg: currentWeightKg,
    );
    final distanceToTargetKg = (currentWeightKg - targetWeightKg).abs();

    return StatsViewState(
      status: StatsPageStatus.success,
      profile: profile,
      selectedRange: selectedRange,
      allWeightRecords: allWeightRecords,
      visibleTrendPoints: visibleTrendPoints,
      currentWeightKg: currentWeightKg,
      targetWeightKg: targetWeightKg,
      bmiValue: bmiValue,
      bmiLabel: _bmiLabel(bmiValue),
      distanceToTargetKg: distanceToTargetKg,
      basalMetabolism: _calculateBmr(
        profile: profile,
        currentWeightKg: currentWeightKg,
      ),
      trendDeltaKg: _calculateTrendDelta(visibleTrendPoints),
      errorMessage: null,
    );
  }

  List<WeightRecord> _aggregateRecordsByDay(List<WeightRecord> records) {
    if (records.isEmpty) {
      return const [];
    }

    final grouped = <DateTime, WeightRecord>{};
    for (final record in records) {
      final day = DateTime(
        record.recordedAt.year,
        record.recordedAt.month,
        record.recordedAt.day,
      );
      final existing = grouped[day];
      if (existing == null || existing.recordedAt.isBefore(record.recordedAt)) {
        grouped[day] = record;
      }
    }

    final aggregated = grouped.values.toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return aggregated;
  }

  List<WeightTrendPoint> _buildVisibleTrendPoints({
    required List<WeightRecord> records,
    required StatsTimeRange range,
  }) {
    if (records.isEmpty) {
      return const [];
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? startDate;

    switch (range) {
      case StatsTimeRange.week:
        startDate = today.subtract(const Duration(days: 6));
      case StatsTimeRange.month:
        startDate = today.subtract(const Duration(days: 29));
      case StatsTimeRange.year:
        startDate = DateTime(today.year - 1, today.month, today.day);
      case StatsTimeRange.all:
        startDate = null;
    }

    final filtered = startDate == null
        ? records
        : records.where((record) {
            final day = DateTime(
              record.recordedAt.year,
              record.recordedAt.month,
              record.recordedAt.day,
            );
            return !day.isBefore(startDate!);
          }).toList();

    return filtered
        .map(
          (record) => WeightTrendPoint(
            date: DateTime(
              record.recordedAt.year,
              record.recordedAt.month,
              record.recordedAt.day,
            ),
            weight: record.weight,
          ),
        )
        .toList();
  }

  double _calculateBmi({
    required double heightCm,
    required double weightKg,
  }) {
    final heightMeter = heightCm / 100;
    if (heightMeter <= 0 || weightKg <= 0) {
      return 0;
    }
    return weightKg / (heightMeter * heightMeter);
  }

  String _bmiLabel(double bmiValue) {
    if (bmiValue <= 0) {
      return '未知';
    }
    if (bmiValue < 18.5) {
      return '偏瘦';
    }
    if (bmiValue < 24) {
      return '正常';
    }
    if (bmiValue < 28) {
      return '偏高';
    }
    return '超标';
  }

  int _calculateBmr({
    required UserProfile? profile,
    required double currentWeightKg,
  }) {
    if (profile == null || profile.heightCm <= 0 || currentWeightKg <= 0) {
      return 0;
    }

    final age = _ageFromBirthday(profile.birthday);
    final bmr = profile.gender == UserGender.female
        ? 10 * currentWeightKg + 6.25 * profile.heightCm - 5 * age - 161
        : 10 * currentWeightKg + 6.25 * profile.heightCm - 5 * age + 5;
    return bmr.round();
  }

  int _ageFromBirthday(DateTime? birthday) {
    if (birthday == null) {
      return 28;
    }

    final now = DateTime.now();
    var age = now.year - birthday.year;
    final birthdayThisYear = DateTime(now.year, birthday.month, birthday.day);
    if (birthdayThisYear.isAfter(now)) {
      age -= 1;
    }
    return age.clamp(18, 80);
  }

  double _calculateTrendDelta(List<WeightTrendPoint> points) {
    if (points.length < 2) {
      return 0;
    }
    return points.last.weight - points.first.weight;
  }
}
