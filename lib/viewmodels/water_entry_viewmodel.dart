import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/water_log.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum WaterEntryPageStatus { idle, loading, success, error, empty }

class WaterEntryViewState {
  final WaterEntryPageStatus status;
  final int? selectedQuickAmount;
  final String customAmountText;
  final DateTime recordedAt;
  final String? errorMessage;

  const WaterEntryViewState({
    this.status = WaterEntryPageStatus.idle,
    this.selectedQuickAmount,
    this.customAmountText = '',
    required this.recordedAt,
    this.errorMessage,
  });

  WaterEntryViewState copyWith({
    WaterEntryPageStatus? status,
    int? selectedQuickAmount,
    bool clearQuickAmount = false,
    String? customAmountText,
    DateTime? recordedAt,
    String? errorMessage,
  }) {
    return WaterEntryViewState(
      status: status ?? this.status,
      selectedQuickAmount: clearQuickAmount
          ? null
          : (selectedQuickAmount ?? this.selectedQuickAmount),
      customAmountText: customAmountText ?? this.customAmountText,
      recordedAt: recordedAt ?? this.recordedAt,
      errorMessage: errorMessage,
    );
  }
}

class WaterEntryViewModel extends StateNotifier<WaterEntryViewState> {
  final Ref ref;

  WaterEntryViewModel(this.ref)
      : super(WaterEntryViewState(recordedAt: DateTime.now()));

  void selectQuickAmount(int amount) {
    state = state.copyWith(
      selectedQuickAmount: amount,
      customAmountText: amount.toString(),
      status: WaterEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateCustomAmount(String value) {
    state = state.copyWith(
      customAmountText: value,
      clearQuickAmount: true,
      status: WaterEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateRecordedAt(DateTime value) {
    state = state.copyWith(recordedAt: value);
  }

  Future<void> save() async {
    final amount = int.tryParse(state.customAmountText.trim());
    if (amount == null || amount <= 0) {
      state = state.copyWith(
        status: WaterEntryPageStatus.error,
        errorMessage: '请输入有效的饮水毫升数',
      );
      return;
    }

    state = state.copyWith(
      status: WaterEntryPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.addWaterLog(
        WaterLog(
          id: 0,
          amountMl: amount,
          recordedAt: state.recordedAt,
        ),
      );
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(status: WaterEntryPageStatus.success);
    } catch (error) {
      state = state.copyWith(
        status: WaterEntryPageStatus.error,
        errorMessage: '饮水记录保存失败，请稍后重试',
      );
    }
  }
}
