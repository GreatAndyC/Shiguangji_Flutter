import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/weight_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum WeightEntryPageStatus { idle, loading, success, error, empty }

class WeightEntryViewState {
  final WeightEntryPageStatus status;
  final String weightText;
  final String note;
  final DateTime recordedAt;
  final String? errorMessage;

  const WeightEntryViewState({
    this.status = WeightEntryPageStatus.idle,
    this.weightText = '65.0',
    this.note = '',
    required this.recordedAt,
    this.errorMessage,
  });

  WeightEntryViewState copyWith({
    WeightEntryPageStatus? status,
    String? weightText,
    String? note,
    DateTime? recordedAt,
    String? errorMessage,
  }) {
    return WeightEntryViewState(
      status: status ?? this.status,
      weightText: weightText ?? this.weightText,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
      errorMessage: errorMessage,
    );
  }
}

class WeightEntryViewModel extends StateNotifier<WeightEntryViewState> {
  final Ref ref;

  WeightEntryViewModel(this.ref)
      : super(
          WeightEntryViewState(
            weightText: _buildInitialWeightText(),
            recordedAt: DateTime.now(),
          ),
        );

  static String _buildInitialWeightText() {
    final recentRecords = LocalDbService.getRecentWeightRecords(limit: 1);
    if (recentRecords.isNotEmpty) {
      return recentRecords.first.weight.toStringAsFixed(1);
    }
    final profile = LocalDbService.getUserProfile();
    return (profile?.weightKg ?? 65).toStringAsFixed(1);
  }

  void updateWeight(String value) {
    state = state.copyWith(
      weightText: value,
      status: WeightEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void increaseWeight() {
    _adjustWeight(0.1);
  }

  void decreaseWeight() {
    _adjustWeight(-0.1);
  }

  void updateWeightFromSlider(double value) {
    state = state.copyWith(
      weightText: value.toStringAsFixed(1),
      status: WeightEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateNote(String value) {
    state = state.copyWith(
      note: value,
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
          note: state.note.trim().isEmpty ? null : state.note.trim(),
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

  void _adjustWeight(double delta) {
    final current = double.tryParse(state.weightText.trim()) ?? 65;
    final next = (current + delta).clamp(30.0, 200.0);
    state = state.copyWith(
      weightText: next.toStringAsFixed(1),
      status: WeightEntryPageStatus.idle,
      errorMessage: null,
    );
  }
}
