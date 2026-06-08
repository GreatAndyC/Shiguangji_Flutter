import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/food_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum FoodEntryPageStatus { idle, loading, success, error, empty }

class FoodEntryViewState {
  final FoodEntryPageStatus status;
  final String name;
  final String caloriesText;
  final String proteinText;
  final String fatText;
  final String carbsText;
  final String quantityText;
  final MealType mealType;
  final DateTime recordedAt;
  final String? errorMessage;

  const FoodEntryViewState({
    this.status = FoodEntryPageStatus.idle,
    this.name = '',
    this.caloriesText = '',
    this.proteinText = '',
    this.fatText = '',
    this.carbsText = '',
    this.quantityText = '100',
    this.mealType = MealType.breakfast,
    required this.recordedAt,
    this.errorMessage,
  });

  FoodEntryViewState copyWith({
    FoodEntryPageStatus? status,
    String? name,
    String? caloriesText,
    String? proteinText,
    String? fatText,
    String? carbsText,
    String? quantityText,
    MealType? mealType,
    DateTime? recordedAt,
    String? errorMessage,
  }) {
    return FoodEntryViewState(
      status: status ?? this.status,
      name: name ?? this.name,
      caloriesText: caloriesText ?? this.caloriesText,
      proteinText: proteinText ?? this.proteinText,
      fatText: fatText ?? this.fatText,
      carbsText: carbsText ?? this.carbsText,
      quantityText: quantityText ?? this.quantityText,
      mealType: mealType ?? this.mealType,
      recordedAt: recordedAt ?? this.recordedAt,
      errorMessage: errorMessage,
    );
  }
}

class FoodEntryViewModel extends StateNotifier<FoodEntryViewState> {
  final Ref ref;

  FoodEntryViewModel(this.ref, MealType mealType)
      : super(FoodEntryViewState(
          mealType: mealType,
          recordedAt: DateTime.now(),
        ));

  void updateName(String value) {
    state = state.copyWith(
      name: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateCalories(String value) {
    state = state.copyWith(
      caloriesText: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateProtein(String value) {
    state = state.copyWith(
      proteinText: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateFat(String value) {
    state = state.copyWith(
      fatText: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateCarbs(String value) {
    state = state.copyWith(
      carbsText: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateQuantity(String value) {
    state = state.copyWith(
      quantityText: value,
      status: FoodEntryPageStatus.idle,
      errorMessage: null,
    );
  }

  void updateMealType(MealType value) {
    state = state.copyWith(mealType: value);
  }

  void updateRecordedAt(DateTime value) {
    state = state.copyWith(recordedAt: value);
  }

  Future<void> save() async {
    final calories = double.tryParse(state.caloriesText.trim());
    final protein = double.tryParse(state.proteinText.trim()) ?? 0;
    final fat = double.tryParse(state.fatText.trim()) ?? 0;
    final carbs = double.tryParse(state.carbsText.trim()) ?? 0;
    final quantity = double.tryParse(state.quantityText.trim());

    if (state.name.trim().isEmpty) {
      state = state.copyWith(
        status: FoodEntryPageStatus.error,
        errorMessage: '请输入食物名称',
      );
      return;
    }
    if (calories == null || calories < 0) {
      state = state.copyWith(
        status: FoodEntryPageStatus.error,
        errorMessage: '请输入有效的热量值',
      );
      return;
    }
    if (quantity == null || quantity <= 0) {
      state = state.copyWith(
        status: FoodEntryPageStatus.error,
        errorMessage: '请输入有效的重量',
      );
      return;
    }

    state = state.copyWith(
      status: FoodEntryPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.addFoodRecord(
        FoodRecord(
          id: 0,
          name: state.name.trim(),
          calories: calories,
          protein: protein,
          fat: fat,
          carbs: carbs,
          quantity: quantity,
          mealType: state.mealType,
          recordedAt: state.recordedAt,
        ),
      );
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(status: FoodEntryPageStatus.success);
    } catch (error) {
      state = state.copyWith(
        status: FoodEntryPageStatus.error,
        errorMessage: '饮食记录保存失败，请稍后重试',
      );
    }
  }
}
