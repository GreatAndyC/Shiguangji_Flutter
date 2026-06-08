import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/food_record.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum HistoryPageStatus { idle, loading, success, error }

enum HistoryFilterType { all, food, water, weight, exercise }

class HistoryCalendarDay {
  final DateTime? date;
  final bool hasData;
  final bool isToday;
  final bool isSelected;

  const HistoryCalendarDay({
    required this.date,
    required this.hasData,
    required this.isToday,
    required this.isSelected,
  });

  bool get isPlaceholder => date == null;
}

class HistoryDaySummary {
  final double caloriesIn;
  final double caloriesOut;
  final int waterTotalMl;
  final double? latestWeightKg;
  final int foodCount;
  final int waterCount;
  final int weightCount;
  final int exerciseCount;

  const HistoryDaySummary({
    this.caloriesIn = 0,
    this.caloriesOut = 0,
    this.waterTotalMl = 0,
    this.latestWeightKg,
    this.foodCount = 0,
    this.waterCount = 0,
    this.weightCount = 0,
    this.exerciseCount = 0,
  });

  bool get hasData {
    return foodCount > 0 ||
        waterCount > 0 ||
        weightCount > 0 ||
        exerciseCount > 0;
  }

  int get totalCount {
    return foodCount + waterCount + weightCount + exerciseCount;
  }

  HistoryDaySummary copyWith({
    double? caloriesIn,
    double? caloriesOut,
    int? waterTotalMl,
    double? latestWeightKg,
    bool clearLatestWeight = false,
    int? foodCount,
    int? waterCount,
    int? weightCount,
    int? exerciseCount,
  }) {
    return HistoryDaySummary(
      caloriesIn: caloriesIn ?? this.caloriesIn,
      caloriesOut: caloriesOut ?? this.caloriesOut,
      waterTotalMl: waterTotalMl ?? this.waterTotalMl,
      latestWeightKg:
          clearLatestWeight ? null : latestWeightKg ?? this.latestWeightKg,
      foodCount: foodCount ?? this.foodCount,
      waterCount: waterCount ?? this.waterCount,
      weightCount: weightCount ?? this.weightCount,
      exerciseCount: exerciseCount ?? this.exerciseCount,
    );
  }
}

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
  final DateTime currentMonth;
  final DateTime selectedDate;
  final List<HistoryCalendarDay> calendarDays;
  final Map<String, List<HistoryRecordItem>> itemsByDate;
  final Map<String, HistoryDaySummary> daySummaries;
  final List<HistoryRecordItem> visibleItems;
  final HistoryDaySummary selectedDaySummary;
  final bool hasAnyRecord;
  final String? errorMessage;

  const HistoryViewState({
    required this.status,
    required this.selectedFilter,
    required this.currentMonth,
    required this.selectedDate,
    required this.calendarDays,
    required this.itemsByDate,
    required this.daySummaries,
    required this.visibleItems,
    required this.selectedDaySummary,
    required this.hasAnyRecord,
    required this.errorMessage,
  });

  factory HistoryViewState.initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return HistoryViewState(
      status: HistoryPageStatus.idle,
      selectedFilter: HistoryFilterType.all,
      currentMonth: DateTime(today.year, today.month),
      selectedDate: today,
      calendarDays: const [],
      itemsByDate: const {},
      daySummaries: const {},
      visibleItems: const [],
      selectedDaySummary: const HistoryDaySummary(),
      hasAnyRecord: false,
      errorMessage: null,
    );
  }

  HistoryViewState copyWith({
    HistoryPageStatus? status,
    HistoryFilterType? selectedFilter,
    DateTime? currentMonth,
    DateTime? selectedDate,
    List<HistoryCalendarDay>? calendarDays,
    Map<String, List<HistoryRecordItem>>? itemsByDate,
    Map<String, HistoryDaySummary>? daySummaries,
    List<HistoryRecordItem>? visibleItems,
    HistoryDaySummary? selectedDaySummary,
    bool? hasAnyRecord,
    String? errorMessage,
  }) {
    return HistoryViewState(
      status: status ?? this.status,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      currentMonth: currentMonth ?? this.currentMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      calendarDays: calendarDays ?? this.calendarDays,
      itemsByDate: itemsByDate ?? this.itemsByDate,
      daySummaries: daySummaries ?? this.daySummaries,
      visibleItems: visibleItems ?? this.visibleItems,
      selectedDaySummary: selectedDaySummary ?? this.selectedDaySummary,
      hasAnyRecord: hasAnyRecord ?? this.hasAnyRecord,
      errorMessage: errorMessage,
    );
  }
}

class HistoryViewModel extends StateNotifier<HistoryViewState> {
  HistoryViewModel(this.ref) : super(HistoryViewState.initial()) {
    load();
  }

  final Ref ref;

  Future<void> load() async {
    state = state.copyWith(
      status: HistoryPageStatus.loading,
      errorMessage: null,
    );

    try {
      final foodRecords = LocalDbService.getAllFoodRecords();
      final waterLogs = LocalDbService.getAllWaterLogs();
      final weightRecords = LocalDbService.getAllWeightRecords();
      final exerciseRecords = LocalDbService.getAllExerciseRecords();

      final itemsByDate = <String, List<HistoryRecordItem>>{};
      final daySummaries = <String, HistoryDaySummary>{};

      void appendItem(HistoryRecordItem item) {
        final key = _dateKey(item.recordedAt);
        final nextItems = List<HistoryRecordItem>.from(itemsByDate[key] ?? []);
        nextItems.add(item);
        nextItems.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
        itemsByDate[key] = nextItems;
      }

      for (final record in foodRecords) {
        appendItem(
          HistoryRecordItem(
            id: record.id,
            recordedAt: record.recordedAt,
            type: HistoryFilterType.food,
            title: record.name,
            subtitle:
                '${_mealLabel(record.mealType)} · ${_formatTime(record.recordedAt)}',
            trailing: '${record.calories.toStringAsFixed(0)} kcal',
          ),
        );
        final key = _dateKey(record.recordedAt);
        final summary = daySummaries[key] ?? const HistoryDaySummary();
        daySummaries[key] = summary.copyWith(
          caloriesIn: summary.caloriesIn + record.calories,
          foodCount: summary.foodCount + 1,
        );
      }

      for (final log in waterLogs) {
        appendItem(
          HistoryRecordItem(
            id: log.id,
            recordedAt: log.recordedAt,
            type: HistoryFilterType.water,
            title: '饮水记录',
            subtitle: _formatTime(log.recordedAt),
            trailing: '${log.amountMl} ml',
          ),
        );
        final key = _dateKey(log.recordedAt);
        final summary = daySummaries[key] ?? const HistoryDaySummary();
        daySummaries[key] = summary.copyWith(
          waterTotalMl: summary.waterTotalMl + log.amountMl,
          waterCount: summary.waterCount + 1,
        );
      }

      for (final record in weightRecords) {
        appendItem(
          HistoryRecordItem(
            id: record.id,
            recordedAt: record.recordedAt,
            type: HistoryFilterType.weight,
            title: '体重记录',
            subtitle: _formatTime(record.recordedAt),
            trailing: '${record.weight.toStringAsFixed(1)} kg',
          ),
        );
        final key = _dateKey(record.recordedAt);
        final summary = daySummaries[key] ?? const HistoryDaySummary();
        final latestWeight = summary.latestWeightKg ?? record.weight;
        daySummaries[key] = summary.copyWith(
          latestWeightKg: latestWeight,
          weightCount: summary.weightCount + 1,
        );
      }

      for (final record in exerciseRecords) {
        appendItem(
          HistoryRecordItem(
            id: record.id,
            recordedAt: record.recordedAt,
            type: HistoryFilterType.exercise,
            title: record.name,
            subtitle:
                '${record.durationMinutes} 分钟 · ${_formatTime(record.recordedAt)}',
            trailing: '${record.caloriesBurned.toStringAsFixed(0)} kcal',
          ),
        );
        final key = _dateKey(record.recordedAt);
        final summary = daySummaries[key] ?? const HistoryDaySummary();
        daySummaries[key] = summary.copyWith(
          caloriesOut: summary.caloriesOut + record.caloriesBurned,
          exerciseCount: summary.exerciseCount + 1,
        );
      }

      final nextState = _buildState(
        currentMonth: state.currentMonth,
        selectedDate: _resolveSelectedDate(
          itemsByDate: itemsByDate,
          currentMonth: state.currentMonth,
          candidateDate: state.selectedDate,
        ),
        selectedFilter: state.selectedFilter,
        itemsByDate: itemsByDate,
        daySummaries: daySummaries,
        status: HistoryPageStatus.success,
      );
      state = nextState;
    } catch (error) {
      state = state.copyWith(
        status: HistoryPageStatus.error,
        errorMessage: '历史记录加载失败，请稍后重试',
      );
    }
  }

  void previousMonth() {
    final nextMonth = DateTime(
      state.currentMonth.year,
      state.currentMonth.month - 1,
    );
    _updateMonth(nextMonth);
  }

  void nextMonth() {
    final nextMonth = DateTime(
      state.currentMonth.year,
      state.currentMonth.month + 1,
    );
    _updateMonth(nextMonth);
  }

  void jumpToToday() {
    final today = _normalizeDate(DateTime.now());
    _replaceSelection(
      currentMonth: DateTime(today.year, today.month),
      selectedDate: today,
    );
  }

  void selectMonth(DateTime month) {
    final normalizedMonth = DateTime(month.year, month.month);
    _updateMonth(normalizedMonth);
  }

  void selectDate(DateTime date) {
    final normalizedDate = _normalizeDate(date);
    _replaceSelection(selectedDate: normalizedDate);
  }

  void updateFilter(HistoryFilterType filter) {
    _replaceSelection(selectedFilter: filter);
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

  void _updateMonth(DateTime month) {
    final selectedDate = _defaultSelectedDateForMonth(month);
    _replaceSelection(
      currentMonth: month,
      selectedDate: _resolveSelectedDate(
        itemsByDate: state.itemsByDate,
        currentMonth: month,
        candidateDate: selectedDate,
      ),
    );
  }

  void _replaceSelection({
    DateTime? currentMonth,
    DateTime? selectedDate,
    HistoryFilterType? selectedFilter,
  }) {
    state = _buildState(
      currentMonth: currentMonth ?? state.currentMonth,
      selectedDate: selectedDate ?? state.selectedDate,
      selectedFilter: selectedFilter ?? state.selectedFilter,
      itemsByDate: state.itemsByDate,
      daySummaries: state.daySummaries,
      status: state.status == HistoryPageStatus.idle
          ? HistoryPageStatus.success
          : state.status,
      errorMessage: state.errorMessage,
    );
  }

  HistoryViewState _buildState({
    required DateTime currentMonth,
    required DateTime selectedDate,
    required HistoryFilterType selectedFilter,
    required Map<String, List<HistoryRecordItem>> itemsByDate,
    required Map<String, HistoryDaySummary> daySummaries,
    required HistoryPageStatus status,
    String? errorMessage,
  }) {
    final normalizedSelectedDate = _normalizeDate(selectedDate);
    final selectedKey = _dateKey(normalizedSelectedDate);
    final selectedItems = itemsByDate[selectedKey] ?? const [];

    return HistoryViewState(
      status: status,
      selectedFilter: selectedFilter,
      currentMonth: DateTime(currentMonth.year, currentMonth.month),
      selectedDate: normalizedSelectedDate,
      calendarDays: _buildCalendarDays(
        month: currentMonth,
        selectedDate: normalizedSelectedDate,
        datesWithData: itemsByDate.keys.toSet(),
      ),
      itemsByDate: itemsByDate,
      daySummaries: daySummaries,
      visibleItems: _applyFilter(selectedItems, selectedFilter),
      selectedDaySummary:
          daySummaries[selectedKey] ?? const HistoryDaySummary(),
      hasAnyRecord: itemsByDate.isNotEmpty,
      errorMessage: errorMessage,
    );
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

  List<HistoryCalendarDay> _buildCalendarDays({
    required DateTime month,
    required DateTime selectedDate,
    required Set<String> datesWithData,
  }) {
    final monthStart = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingPlaceholders = monthStart.weekday % 7;
    final days = <HistoryCalendarDay>[];
    final today = _normalizeDate(DateTime.now());

    for (var index = 0; index < leadingPlaceholders; index++) {
      days.add(
        const HistoryCalendarDay(
          date: null,
          hasData: false,
          isToday: false,
          isSelected: false,
        ),
      );
    }

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final key = _dateKey(date);
      days.add(
        HistoryCalendarDay(
          date: date,
          hasData: datesWithData.contains(key),
          isToday: date == today,
          isSelected: date == selectedDate,
        ),
      );
    }

    final trailingPlaceholders = (7 - (days.length % 7)) % 7;
    for (var index = 0; index < trailingPlaceholders; index++) {
      days.add(
        const HistoryCalendarDay(
          date: null,
          hasData: false,
          isToday: false,
          isSelected: false,
        ),
      );
    }

    return days;
  }

  DateTime _resolveSelectedDate({
    required Map<String, List<HistoryRecordItem>> itemsByDate,
    required DateTime currentMonth,
    required DateTime candidateDate,
  }) {
    final normalizedCandidate = _normalizeDate(candidateDate);
    if (normalizedCandidate.year == currentMonth.year &&
        normalizedCandidate.month == currentMonth.month) {
      return normalizedCandidate;
    }
    return _defaultSelectedDateForMonth(currentMonth);
  }

  DateTime _defaultSelectedDateForMonth(DateTime month) {
    final today = _normalizeDate(DateTime.now());
    if (today.year == month.year && today.month == month.month) {
      return today;
    }
    return DateTime(month.year, month.month, 1);
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _dateKey(DateTime date) {
    final normalized = _normalizeDate(date);
    final year = normalized.year.toString().padLeft(4, '0');
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
