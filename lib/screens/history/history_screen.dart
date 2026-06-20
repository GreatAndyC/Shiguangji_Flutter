import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_list_item.dart';

final NumberFormat _numberFormat = NumberFormat('#,##0');

String _formatNumber(num value) => _numberFormat.format(value);

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static const List<String> _weekdayLabels = [
    '日',
    '一',
    '二',
    '三',
    '四',
    '五',
    '六',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyViewModelProvider);
    final viewModel = ref.read(historyViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: switch (state.status) {
        HistoryPageStatus.loading when state.calendarDays.isEmpty =>
          const SafeArea(child: AppLoadingView()),
        HistoryPageStatus.error when state.calendarDays.isEmpty => SafeArea(
            child: AppErrorView(
              message: state.errorMessage ?? '历史记录加载失败',
              onRetry: viewModel.load,
            ),
          ),
        _ => SafeArea(
            child: RefreshIndicator(
              onRefresh: viewModel.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.base,
                  AppSpacing.pageHorizontal,
                  AppSpacing.huge,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MonthHeader(
                      title: _monthTitle(state.currentMonth),
                      isCurrentMonth: _isCurrentMonth(state.currentMonth),
                      onPrevious: viewModel.previousMonth,
                      onNext: viewModel.nextMonth,
                      onResetToCurrent: () {
                        final now = DateTime.now();
                        viewModel.selectMonth(DateTime(now.year, now.month));
                      },
                      onSelectMonth: () =>
                          _pickMonth(context, viewModel, state),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _WeekdayRow(labels: _weekdayLabels),
                    const SizedBox(height: AppSpacing.base),
                    _CalendarGrid(
                      days: state.calendarDays,
                      onTapDay: (day) async {
                        viewModel.selectDate(day.date!);
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                HistoryDayDetailScreen(initialDate: day.date!),
                          ),
                        );
                      },
                    ),
                    if (state.status == HistoryPageStatus.error &&
                        state.errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      AppInlineErrorBanner(message: state.errorMessage!),
                    ],
                  ],
                ),
              ),
            ),
          ),
      },
    );
  }

  Future<void> _pickMonth(
    BuildContext context,
    HistoryViewModel viewModel,
    HistoryViewState state,
  ) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: state.currentMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030, 12, 31),
      helpText: '选择月份',
      cancelText: '取消',
      confirmText: '确定',
      fieldLabelText: '日期',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                  surface: AppColors.cardBg,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (pickedDate == null) {
      return;
    }

    viewModel.selectMonth(DateTime(pickedDate.year, pickedDate.month));
  }

  String _monthTitle(DateTime month) {
    return '${month.year}年${month.month}月';
  }

  bool _isCurrentMonth(DateTime month) {
    final now = DateTime.now();
    return month.year == now.year && month.month == now.month;
  }
}

class HistoryDayDetailScreen extends ConsumerStatefulWidget {
  final DateTime initialDate;

  const HistoryDayDetailScreen({
    super.key,
    required this.initialDate,
  });

  @override
  ConsumerState<HistoryDayDetailScreen> createState() =>
      _HistoryDayDetailScreenState();
}

class _HistoryDayDetailScreenState
    extends ConsumerState<HistoryDayDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(historyViewModelProvider.notifier)
          .selectDate(_normalizeDate(widget.initialDate));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyViewModelProvider);
    final viewModel = ref.read(historyViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(_screenTitle(state.selectedDate)),
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.pageTop,
            AppSpacing.pageHorizontal,
            AppSpacing.huge,
          ),
          children: [
            _HistoryDaySummaryCard(
              summary: state.selectedDaySummary,
              hasData: state.selectedDaySummary.hasData,
            ),
            const SizedBox(height: AppSpacing.sectionSpacing),
            Text(
              '记录明细',
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _HistoryFilterBar(
              selectedFilter: state.selectedFilter,
              onSelected: viewModel.updateFilter,
            ),
            const SizedBox(height: AppSpacing.base),
            if (!state.selectedDaySummary.hasData)
              const _SelectedDayEmptyView(
                title: '这一天还没有记录',
                description: '换一个日期看看，或者回到首页添加新的饮食、饮水、体重和运动记录。',
              )
            else if (state.visibleItems.isEmpty)
              const _SelectedDayEmptyView(
                title: '当前筛选下没有记录',
                description: '试试切换到“全部”，或选择其他记录类型。',
              )
            else
              ...state.visibleItems.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.base),
                  child: Dismissible(
                    key: ValueKey('${item.type.name}-${item.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: AppColors.cardBg,
                      ),
                    ),
                    onDismissed: (_) => viewModel.deleteRecord(item),
                    child: RecordListItem(
                      icon: _iconForType(item.type),
                      color: _colorForType(item.type),
                      title: item.title,
                      subtitle: item.subtitle,
                      trailing: item.trailing,
                    ),
                  ),
                );
              }),
            if (state.status == HistoryPageStatus.error &&
                state.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sectionSpacing),
              AppInlineErrorBanner(message: state.errorMessage!),
            ],
          ],
        ),
      ),
    );
  }

  String _screenTitle(DateTime date) {
    return '${date.month}月${date.day}日';
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

class _MonthHeader extends StatelessWidget {
  final String title;
  final bool isCurrentMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onResetToCurrent;
  final VoidCallback onSelectMonth;

  const _MonthHeader({
    required this.title,
    required this.isCurrentMonth,
    required this.onPrevious,
    required this.onNext,
    required this.onResetToCurrent,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _HeaderCircleButton(
          icon: Icons.chevron_left,
          onTap: onPrevious,
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: onSelectMonth,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.title2.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.stackXs),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!isCurrentMonth) ...[
          const SizedBox(width: AppSpacing.base),
          GestureDetector(
            onTap: onResetToCurrent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Text(
                '今日',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
        _HeaderCircleButton(
          icon: Icons.chevron_right,
          onTap: onNext,
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fill,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  final List<String> labels;

  const _WeekdayRow({
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: labels.map((label) {
        return Expanded(
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final List<HistoryCalendarDay> days;
  final ValueChanged<HistoryCalendarDay> onTapDay;

  const _CalendarGrid({
    required this.days,
    required this.onTapDay,
  });

  @override
  Widget build(BuildContext context) {
    final rowCount = (days.length / 7).ceil();
    return SizedBox(
      height: rowCount * 64,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: days.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: AppSpacing.stackSm,
          crossAxisSpacing: AppSpacing.stackXs,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (context, index) {
          final day = days[index];
          return _CalendarCell(
            day: day,
            onTap: day.isPlaceholder ? null : () => onTapDay(day),
          );
        },
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  final HistoryCalendarDay day;
  final VoidCallback? onTap;

  const _CalendarCell({
    required this.day,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (day.isPlaceholder) {
      return const SizedBox.shrink();
    }

    final foregroundColor = day.isToday || day.isSelected
        ? AppColors.primary
        : AppColors.textPrimary;
    final backgroundColor = day.isToday || day.isSelected
        ? AppColors.primary.withValues(alpha: 0.12)
        : Colors.transparent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(color: backgroundColor),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(minWidth: 40, minHeight: 50),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.date!.day}',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 17,
                      color: foregroundColor,
                      fontWeight: day.isToday || day.isSelected
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.stackSm),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color:
                          day.hasData ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryDaySummaryCard extends StatelessWidget {
  final HistoryDaySummary summary;
  final bool hasData;

  const _HistoryDaySummaryCard({
    required this.summary,
    required this.hasData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '当天概览',
            style: AppTextStyles.headline.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            hasData
                ? '共 ${summary.totalCount} 条记录，已汇总当天的摄入、消耗、饮水和体重信息。'
                : '这一天还没有记录。',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.base,
            runSpacing: AppSpacing.base,
            children: [
              _SummaryMetric(
                label: '摄入',
                value: '${_formatNumber(summary.caloriesIn)} kcal',
                color: AppColors.primary,
                icon: Icons.restaurant_outlined,
              ),
              _SummaryMetric(
                label: '消耗',
                value: '${_formatNumber(summary.caloriesOut)} kcal',
                color: AppColors.success,
                icon: Icons.local_fire_department_outlined,
              ),
              _SummaryMetric(
                label: '饮水',
                value: '${_formatNumber(summary.waterTotalMl)} ml',
                color: AppColors.water,
                icon: Icons.water_drop_outlined,
              ),
              _SummaryMetric(
                label: '体重',
                value: summary.latestWeightKg == null
                    ? '--'
                    : '${summary.latestWeightKg!.toStringAsFixed(1)} kg',
                color: AppColors.info,
                icon: Icons.monitor_weight_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryFilterBar extends StatelessWidget {
  final HistoryFilterType selectedFilter;
  final ValueChanged<HistoryFilterType> onSelected;

  const _HistoryFilterBar({
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.xxxl + AppSpacing.base,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: HistoryFilterType.values.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.base),
        itemBuilder: (context, index) {
          final filter = HistoryFilterType.values[index];
          final isSelected = selectedFilter == filter;
          return ChoiceChip(
            label: Text(_filterLabel(filter)),
            selected: isSelected,
            onSelected: (_) => onSelected(filter),
            selectedColor: AppColors.primary.withValues(alpha: 0.16),
            backgroundColor: AppColors.cardBg,
            side: BorderSide.none,
            labelStyle: AppTextStyles.subheadline.copyWith(
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.sizeOf(context).width -
              AppSpacing.pageHorizontal * 2 -
              AppSpacing.xl * 2 -
              AppSpacing.base) /
          2,
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.xxxl,
            height: AppSpacing.xxxl,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              icon,
              size: AppSpacing.xl,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.stackXs),
                Text(
                  value,
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDayEmptyView extends StatelessWidget {
  final String title;
  final String description;

  const _SelectedDayEmptyView({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.textSecondary,
            size: AppSpacing.huge,
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            title,
            style: AppTextStyles.headline.copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            description,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String _filterLabel(HistoryFilterType filter) {
  switch (filter) {
    case HistoryFilterType.all:
      return '全部';
    case HistoryFilterType.food:
      return '饮食';
    case HistoryFilterType.water:
      return '饮水';
    case HistoryFilterType.weight:
      return '体重';
    case HistoryFilterType.exercise:
      return '运动';
  }
}

IconData _iconForType(HistoryFilterType type) {
  switch (type) {
    case HistoryFilterType.food:
      return Icons.restaurant;
    case HistoryFilterType.water:
      return Icons.water_drop_outlined;
    case HistoryFilterType.weight:
      return Icons.monitor_weight_outlined;
    case HistoryFilterType.exercise:
      return Icons.directions_run;
    case HistoryFilterType.all:
      return Icons.history_outlined;
  }
}

Color _colorForType(HistoryFilterType type) {
  switch (type) {
    case HistoryFilterType.food:
      return AppColors.primary;
    case HistoryFilterType.water:
      return AppColors.water;
    case HistoryFilterType.weight:
      return AppColors.info;
    case HistoryFilterType.exercise:
      return AppColors.success;
    case HistoryFilterType.all:
      return AppColors.textSecondary;
  }
}
