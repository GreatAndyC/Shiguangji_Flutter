import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum ExerciseEntryPageStatus { idle, loading, success, error, empty }

class ExerciseEntryViewState {
  final ExerciseEntryPageStatus status;
  final String name;
  final String durationMinutesText;
  final String caloriesText;
  final DateTime recordedAt;
  final String? errorMessage;

  const ExerciseEntryViewState({
    this.status = ExerciseEntryPageStatus.idle,
    this.name = '',
    this.durationMinutesText = '',
    this.caloriesText = '',
    required this.recordedAt,
    this.errorMessage,
  });

  ExerciseEntryViewState copyWith({
    ExerciseEntryPageStatus? status,
    String? name,
    String? durationMinutesText,
    String? caloriesText,
    DateTime? recordedAt,
    String? errorMessage,
  }) {
    return ExerciseEntryViewState(
      status: status ?? this.status,
      name: name ?? this.name,
      durationMinutesText: durationMinutesText ?? this.durationMinutesText,
      caloriesText: caloriesText ?? this.caloriesText,
      recordedAt: recordedAt ?? this.recordedAt,
      errorMessage: errorMessage,
    );
  }
}

class ExerciseEntryViewModel extends StateNotifier<ExerciseEntryViewState> {
  final Ref ref;

  ExerciseEntryViewModel(this.ref)
      : super(ExerciseEntryViewState(recordedAt: DateTime.now()));

  void updateName(String value) {
    state = state.copyWith(
      name: value,
      status: ExerciseEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateDuration(String value) {
    state = state.copyWith(
      durationMinutesText: value,
      status: ExerciseEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateCalories(String value) {
    state = state.copyWith(
      caloriesText: value,
      status: ExerciseEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateRecordedAt(DateTime value) {
    state = state.copyWith(recordedAt: value);
  }

  Future<void> save() async {
    final duration = int.tryParse(state.durationMinutesText.trim());
    final calories = double.tryParse(state.caloriesText.trim());
    if (state.name.trim().isEmpty) {
      state = state.copyWith(
        status: ExerciseEntryPageStatus.error,
        errorMessage: '请输入运动名称',
      );
      return;
    }
    if (duration == null || duration <= 0) {
      state = state.copyWith(
        status: ExerciseEntryPageStatus.error,
        errorMessage: '请输入有效的运动时长',
      );
      return;
    }
    if (calories == null || calories < 0) {
      state = state.copyWith(
        status: ExerciseEntryPageStatus.error,
        errorMessage: '请输入有效的消耗热量',
      );
      return;
    }

    state = state.copyWith(
      status: ExerciseEntryPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.addExerciseRecord(
        ExerciseRecord(
          id: 0,
          name: state.name.trim(),
          caloriesBurned: calories,
          durationMinutes: duration,
          recordedAt: state.recordedAt,
        ),
      );
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(status: ExerciseEntryPageStatus.success);
    } catch (error) {
      state = state.copyWith(
        status: ExerciseEntryPageStatus.error,
        errorMessage: '运动记录保存失败，请稍后重试',
      );
    }
  }
}
