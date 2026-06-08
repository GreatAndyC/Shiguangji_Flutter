import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/app_section_card.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_list_item.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static const List<String> _weekdayLabels = [
    '日',
    '一',
    '二',
    '三',
    '四',
    '五',
    '六'
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyViewModelProvider);
    final viewModel = ref.read(historyViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('历史'),
      ),
      body: switch (state.status) {
        HistoryPageStatus.loading when state.calendarDays.isEmpty =>
          const AppLoadingView(),
        HistoryPageStatus.error when state.calendarDays.isEmpty => AppErrorView(
            message: state.errorMessage ?? '历史记录加载失败',
            onRetry: viewModel.load,
          ),
        _ => RefreshIndicator(
            onRefresh: viewModel.load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.pageTop,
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
                    onToday: viewModel.jumpToToday,
                    onSelectMonth: () => _pickMonth(context, viewModel, state),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AppSectionCard(
                    title: '日历',
                    contentPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.base,
                      AppSpacing.base,
                      AppSpacing.base,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: _weekdayLabels
                              .map(
                                (label) => Expanded(
                                  child: Center(
                                    child: Text(
                                      label,
                                      style: AppTextStyles.footnote.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.calendarDays.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: AppSpacing.md,
                            crossAxisSpacing: AppSpacing.md,
                            childAspectRatio: 0.82,
                          ),
                          itemBuilder: (context, index) {
                            final day = state.calendarDays[index];
                            return _CalendarCell(
                              day: day,
                              onTap: day.isPlaceholder
                                  ? null
                                  : () => viewModel.selectDate(day.date!),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  AppSectionCard(
                    title: _selectedDateSectionTitle(state.selectedDate),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.hasAnyRecord
                              ? _summaryDescription(state)
                              : '还没有历史记录。先去首页添加饮食、饮水、体重或运动数据，这里会自动汇总。',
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
                              value:
                                  '${state.selectedDaySummary.caloriesIn.toStringAsFixed(0)} kcal',
                              color: AppColors.primary,
                              icon: Icons.restaurant_outlined,
                            ),
                            _SummaryMetric(
                              label: '消耗',
                              value:
                                  '${state.selectedDaySummary.caloriesOut.toStringAsFixed(0)} kcal',
                              color: AppColors.success,
                              icon: Icons.local_fire_department_outlined,
                            ),
                            _SummaryMetric(
                              label: '饮水',
                              value:
                                  '${state.selectedDaySummary.waterTotalMl} ml',
                              color: AppColors.water,
                              icon: Icons.water_drop_outlined,
                            ),
                            _SummaryMetric(
                              label: '体重',
                              value: state.selectedDaySummary.latestWeightKg ==
                                      null
                                  ? '--'
                                  : '${state.selectedDaySummary.latestWeightKg!.toStringAsFixed(1)} kg',
                              color: AppColors.info,
                              icon: Icons.monitor_weight_outlined,
                            ),
                          ],
                        ),
                      ],
                    ),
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
                  SizedBox(
                    height: AppSpacing.xxxl + AppSpacing.base,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: HistoryFilterType.values.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: AppSpacing.base),
                      itemBuilder: (context, index) {
                        final filter = HistoryFilterType.values[index];
                        final isSelected = state.selectedFilter == filter;
                        return ChoiceChip(
                          label: Text(_filterLabel(filter)),
                          selected: isSelected,
                          onSelected: (_) => viewModel.updateFilter(filter),
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.16),
                          backgroundColor: AppColors.cardBg,
                          side: BorderSide.none,
                          labelStyle: AppTextStyles.subheadline.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  if (!state.selectedDaySummary.hasData)
                    _SelectedDayEmptyView(
                      title: '这一天还没有记录',
                      description: '换一个日期看看，或者回到首页添加新的饮食、饮水、体重和运动记录。',
                    )
                  else if (state.visibleItems.isEmpty)
                    _SelectedDayEmptyView(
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
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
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

  bool _isCurrentMonth(DateTime month) {
    final today = DateTime.now();
    return today.year == month.year && today.month == month.month;
  }

  String _monthTitle(DateTime month) {
    return '${month.year}年${month.month}月';
  }

  String _selectedDateSectionTitle(DateTime date) {
    return '${date.month}月${date.day}日概览';
  }

  String _summaryDescription(HistoryViewState state) {
    final summary = state.selectedDaySummary;
    if (!summary.hasData) {
      return '这一天还没有记录。';
    }
    return '共 ${summary.totalCount} 条记录，已汇总当天的摄入、消耗、饮水和体重信息。';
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
}

class _MonthHeader extends StatelessWidget {
  final String title;
  final bool isCurrentMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onSelectMonth;

  const _MonthHeader({
    required this.title,
    required this.isCurrentMonth,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _HeaderCircleButton(
          icon: Icons.chevron_left,
          onTap: onPrevious,
        ),
        const SizedBox(width: AppSpacing.base),
        Expanded(
          child: Center(
            child: TextButton.icon(
              onPressed: onSelectMonth,
              iconAlignment: IconAlignment.end,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.md,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textSecondary,
              ),
              label: Text(
                title,
                style: AppTextStyles.title3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
        if (!isCurrentMonth) ...[
          const SizedBox(width: AppSpacing.base),
          TextButton(
            onPressed: onToday,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
            child: Text(
              '今日',
              style: AppTextStyles.caption1.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.base),
        ] else
          const SizedBox(width: AppSpacing.base),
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
      color: AppColors.cardBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: onTap,
        child: SizedBox(
          width: AppSpacing.huge + AppSpacing.base,
          height: AppSpacing.huge + AppSpacing.base,
          child: Icon(
            icon,
            color: AppColors.textPrimary,
            size: AppSpacing.xl,
          ),
        ),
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

    final dayNumber = day.date!.day.toString();
    final foregroundColor = day.isSelected
        ? AppColors.cardBg
        : day.isToday
            ? AppColors.primary
            : AppColors.textPrimary;
    final backgroundColor = day.isSelected
        ? AppColors.primary
        : day.isToday
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.fill.withValues(alpha: 0.35);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                dayNumber,
                style: AppTextStyles.body.copyWith(
                  color: foregroundColor,
                  fontWeight: day.isToday || day.isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.stackXs),
              Container(
                width: AppSpacing.sm,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: day.hasData
                      ? (day.isSelected ? AppColors.cardBg : AppColors.primary)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
              ),
            ],
          ),
        ),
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
