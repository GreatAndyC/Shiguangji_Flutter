import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/weight_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum WeightEntryPageStatus { idle, loading, success, error, empty }

class WeightEntryViewState {
  final WeightEntryPageStatus status;
  final String weightText;
  final DateTime recordedAt;
  final String? errorMessage;

  const WeightEntryViewState({
    this.status = WeightEntryPageStatus.idle,
    this.weightText = '',
    required this.recordedAt,
    this.errorMessage,
  });

  WeightEntryViewState copyWith({
    WeightEntryPageStatus? status,
    String? weightText,
    DateTime? recordedAt,
    String? errorMessage,
  }) {
    return WeightEntryViewState(
      status: status ?? this.status,
      weightText: weightText ?? this.weightText,
      recordedAt: recordedAt ?? this.recordedAt,
      errorMessage: errorMessage,
    );
  }
}

class WeightEntryViewModel extends StateNotifier<WeightEntryViewState> {
  final Ref ref;

  WeightEntryViewModel(this.ref)
      : super(WeightEntryViewState(recordedAt: DateTime.now()));

  void updateWeight(String value) {
    state = state.copyWith(
      weightText: value,
      status: WeightEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateRecordedAt(DateTime value) {
    state = state.copyWith(recordedAt: value);
  }

  Future<void> save() async {
    final weight = double.tryParse(state.weightText.trim());
    if (weight == null || weight <= 0) {
      state = state.copyWith(
        status: WeightEntryPageStatus.error,
        errorMessage: '请输入有效的体重数值',
      );
      return;
    }

    state = state.copyWith(
      status: WeightEntryPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.addWeightRecord(
        WeightRecord(
          id: 0,
          weight: weight,
          recordedAt: state.recordedAt,
        ),
      );
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(status: WeightEntryPageStatus.success);
    } catch (error) {
      state = state.copyWith(
        status: WeightEntryPageStatus.error,
        errorMessage: '体重记录保存失败，请稍后重试',
      );
    }
  }
}
