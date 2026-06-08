import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/core/weight_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum HistoryPageStatus { idle, loading, success, error, empty }

enum HistoryFilterType { all, food, water, weight, exercise }

class HistoryRecordItem {
  final int id;
  final DateTime recordedAt;
  final HistoryFilterType type;
  final String title;
  final String subtitle;
  final String trailing;

  const HistoryRecordItem({
    required this.id,
    required this.recordedAt,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
}

class HistoryViewState {
  final HistoryPageStatus status;
  final HistoryFilterType selectedFilter;
  final List<HistoryRecordItem> allItems;
  final List<HistoryRecordItem> visibleItems;
  final String? errorMessage;

  const HistoryViewState({
    this.status = HistoryPageStatus.idle,
    this.selectedFilter = HistoryFilterType.all,
    this.allItems = const [],
    this.visibleItems = const [],
    this.errorMessage,
  });

  HistoryViewState copyWith({
    HistoryPageStatus? status,
    HistoryFilterType? selectedFilter,
    List<HistoryRecordItem>? allItems,
    List<HistoryRecordItem>? visibleItems,
    String? errorMessage,
  }) {
    return HistoryViewState(
      status: status ?? this.status,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      allItems: allItems ?? this.allItems,
      visibleItems: visibleItems ?? this.visibleItems,
      errorMessage: errorMessage,
    );
  }
}

class HistoryViewModel extends StateNotifier<HistoryViewState> {
  HistoryViewModel(this.ref) : super(const HistoryViewState()) {
    load();
  }

  final Ref ref;

  Future<void> load() async {
    state = state.copyWith(
      status: HistoryPageStatus.loading,
      errorMessage: null,
    );

    try {
      final items = [
        ..._mapFoodItems(LocalDbService.getAllFoodRecords()),
        ..._mapWaterItems(LocalDbService.getAllWaterLogs()),
        ..._mapWeightItems(LocalDbService.getAllWeightRecords()),
        ..._mapExerciseItems(LocalDbService.getAllExerciseRecords()),
      ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

      if (items.isEmpty) {
        state = const HistoryViewState(status: HistoryPageStatus.empty);
        return;
      }

      state = HistoryViewState(
        status: HistoryPageStatus.success,
        selectedFilter: state.selectedFilter,
        allItems: items,
        visibleItems: _applyFilter(items, state.selectedFilter),
      );
    } catch (error) {
      state = state.copyWith(
        status: HistoryPageStatus.error,
        errorMessage: '历史记录加载失败，请稍后重试',
      );
    }
  }

  void updateFilter(HistoryFilterType filter) {
    state = state.copyWith(
      selectedFilter: filter,
      visibleItems: _applyFilter(state.allItems, filter),
      status: state.allItems.isEmpty
          ? HistoryPageStatus.empty
          : HistoryPageStatus.success,
    );
  }

  Future<void> deleteRecord(HistoryRecordItem item) async {
    try {
      switch (item.type) {
        case HistoryFilterType.food:
          await LocalDbService.deleteFoodRecord(item.id);
        case HistoryFilterType.water:
          await LocalDbService.deleteWaterLog(item.id);
        case HistoryFilterType.weight:
          await LocalDbService.deleteWeightRecord(item.id);
        case HistoryFilterType.exercise:
          await LocalDbService.deleteExerciseRecord(item.id);
        case HistoryFilterType.all:
          break;
      }
      ref.read(recordsVersionProvider.notifier).state++;
      await load();
    } catch (error) {
      state = state.copyWith(
        status: HistoryPageStatus.error,
        errorMessage: '删除记录失败，请稍后重试',
      );
    }
  }

  List<HistoryRecordItem> _applyFilter(
    List<HistoryRecordItem> items,
    HistoryFilterType filter,
  ) {
    if (filter == HistoryFilterType.all) {
      return items;
    }
    return items.where((item) => item.type == filter).toList();
  }

  List<HistoryRecordItem> _mapFoodItems(List<FoodRecord> items) {
    return items
        .map(
          (item) => HistoryRecordItem(
            id: item.id,
            recordedAt: item.recordedAt,
            type: HistoryFilterType.food,
            title: item.name,
            subtitle:
                '${_mealLabel(item.mealType)} · ${_formatDateTime(item.recordedAt)}',
            trailing: '${item.calories.toStringAsFixed(0)} kcal',
          ),
        )
        .toList();
  }

  List<HistoryRecordItem> _mapWaterItems(List<WaterLog> items) {
    return items
        .map(
          (item) => HistoryRecordItem(
            id: item.id,
            recordedAt: item.recordedAt,
            type: HistoryFilterType.water,
            title: '饮水记录',
            subtitle: _formatDateTime(item.recordedAt),
            trailing: '${item.amountMl} ml',
          ),
        )
        .toList();
  }

  List<HistoryRecordItem> _mapWeightItems(List<WeightRecord> items) {
    return items
        .map(
          (item) => HistoryRecordItem(
            id: item.id,
            recordedAt: item.recordedAt,
            type: HistoryFilterType.weight,
            title: '体重记录',
            subtitle: _formatDateTime(item.recordedAt),
            trailing: '${item.weight.toStringAsFixed(1)} kg',
          ),
        )
        .toList();
  }

  List<HistoryRecordItem> _mapExerciseItems(List<ExerciseRecord> items) {
    return items
        .map(
          (item) => HistoryRecordItem(
            id: item.id,
            recordedAt: item.recordedAt,
            type: HistoryFilterType.exercise,
            title: item.name,
            subtitle:
                '${item.durationMinutes} 分钟 · ${_formatDateTime(item.recordedAt)}',
            trailing: '${item.caloriesBurned.toStringAsFixed(0)} kcal',
          ),
        )
        .toList();
  }

  String _mealLabel(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast:
        return '早餐';
      case MealType.lunch:
        return '午餐';
      case MealType.dinner:
        return '晚餐';
      case MealType.snack:
        return '加餐';
    }
  }

  String _formatDateTime(DateTime time) {
    return '${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
