import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/stats_viewmodel.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsViewModelProvider);
    final viewModel = ref.read(statsViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('统计'),
      ),
      body: switch (state.status) {
        StatsPageStatus.loading
            when state.dailyPoints.isEmpty && state.weightRecords.isEmpty =>
          const _StatsLoadingView(),
        StatsPageStatus.error
            when state.dailyPoints.isEmpty && state.weightRecords.isEmpty =>
          _StatsErrorView(
            message: state.errorMessage ?? '统计数据加载失败',
            onRetry: viewModel.load,
          ),
        StatsPageStatus.empty => _StatsEmptyView(onRefresh: viewModel.load),
        _ => RefreshIndicator(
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
                _OverviewRow(
                  averageCalories: state.averageCalories,
                  averageWaterMl: state.averageWaterMl,
                  totalExerciseCalories: state.totalExerciseCalories,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _StatsSection(
                  title: '近 7 天热量趋势',
                  child: _DailyBarChart(
                    points: state.dailyPoints,
                    targetCalories: state.profile?.dailyCalorieTarget ?? 2000,
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _StatsSection(
                  title: '饮食与运动摘要',
                  child: _SummaryGrid(
                    averageProtein: state.averageProtein,
                    waterTargetMl: state.profile?.dailyWaterTarget ?? 2000,
                    averageWaterMl: state.averageWaterMl,
                    activeDays: state.dailyPoints
                        .where((point) => point.exerciseCalories > 0)
                        .length,
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _StatsSection(
                  title: '最近体重记录',
                  child: _WeightTrendList(records: state.weightRecords),
                ),
                if (state.status == StatsPageStatus.error &&
                    state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  _InlineErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
      },
    );
  }
}

class _OverviewRow extends StatelessWidget {
  final double averageCalories;
  final int averageWaterMl;
  final double totalExerciseCalories;

  const _OverviewRow({
    required this.averageCalories,
    required this.averageWaterMl,
    required this.totalExerciseCalories,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            title: '日均热量',
            value: averageCalories.toStringAsFixed(0),
            unit: 'kcal',
            icon: Icons.local_fire_department_outlined,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        Expanded(
          child: _MetricCard(
            title: '日均饮水',
            value: averageWaterMl.toString(),
            unit: 'ml',
            icon: Icons.water_drop_outlined,
            color: AppColors.water,
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        Expanded(
          child: _MetricCard(
            title: '运动消耗',
            value: totalExerciseCalories.toStringAsFixed(0),
            unit: 'kcal',
            icon: Icons.directions_run,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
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
          Icon(icon, size: AppSpacing.xl, color: color),
          const SizedBox(height: AppSpacing.base),
          Text(
            title,
            style: AppTextStyles.caption1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            value,
            style: AppTextStyles.headline.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            unit,
            style: AppTextStyles.caption1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _StatsSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.base),
          child: Text(
            title,
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            boxShadow: AppShadows.card,
          ),
          child: child,
        ),
      ],
    );
  }
}

class _DailyBarChart extends StatelessWidget {
  final List<DailyStatPoint> points;
  final int targetCalories;

  const _DailyBarChart({
    required this.points,
    required this.targetCalories,
  });

  @override
  Widget build(BuildContext context) {
    final maxCalories = points
        .map((point) => point.calories)
        .fold<double>(targetCalories.toDouble(), (max, value) {
      return value > max ? value : max;
    });

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: points.map((point) {
              final ratio =
                  maxCalories == 0 ? 0.0 : point.calories / maxCalories;
              final barHeight = 32 + (112 * ratio);

              return Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        point.calories.toStringAsFixed(0),
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        height: barHeight,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primaryLight,
                              AppColors.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _weekdayLabel(point.date.weekday),
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        Row(
          children: [
            const Icon(
              Icons.flag_outlined,
              size: AppSpacing.xl,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '当前热量目标 ${targetCalories.toString()} kcal / 天',
                style: AppTextStyles.footnote.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final double averageProtein;
  final int waterTargetMl;
  final int averageWaterMl;
  final int activeDays;

  const _SummaryGrid({
    required this.averageProtein,
    required this.waterTargetMl,
    required this.averageWaterMl,
    required this.activeDays,
  });

  @override
  Widget build(BuildContext context) {
    final hydrationRate = waterTargetMl == 0
        ? 0
        : ((averageWaterMl / waterTargetMl) * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MiniInfoCard(
                label: '日均蛋白质',
                value: '${averageProtein.toStringAsFixed(0)} g',
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: _MiniInfoCard(
                label: '饮水达成率',
                value: '$hydrationRate%',
                color: AppColors.water,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        _MiniInfoCard(
          label: '有运动记录的天数',
          value: '$activeDays / 7 天',
          color: AppColors.success,
        ),
      ],
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniInfoCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            value,
            style:
                AppTextStyles.headline.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _WeightTrendList extends StatelessWidget {
  final List records;

  const _WeightTrendList({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Text(
        '还没有体重记录，记录后这里会展示最近变化。',
        style: AppTextStyles.subheadline.copyWith(
          color: AppColors.textSecondary,
        ),
      );
    }

    return Column(
      children: records.take(5).map<Widget>((record) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: AppSpacing.xxl,
                height: AppSpacing.xxl,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  size: AppSpacing.xl,
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Text(
                  _formatDate(record.recordedAt),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${record.weight.toStringAsFixed(1)} kg',
                style: AppTextStyles.subheadline.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _StatsLoadingView extends StatelessWidget {
  const _StatsLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class _StatsErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _StatsErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('重新加载'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsEmptyView extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _StatsEmptyView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.bar_chart_outlined,
            size: AppSpacing.huge * 2,
            color: AppColors.textSecondary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '还没有可统计的数据',
            textAlign: TextAlign.center,
            style: AppTextStyles.headline.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            '记录饮食、饮水、运动或体重后，这里会自动生成近 7 天概览。',
            textAlign: TextAlign.center,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  final String message;

  const _InlineErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _weekdayLabel(int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return '一';
    case DateTime.tuesday:
      return '二';
    case DateTime.wednesday:
      return '三';
    case DateTime.thursday:
      return '四';
    case DateTime.friday:
      return '五';
    case DateTime.saturday:
      return '六';
    case DateTime.sunday:
      return '日';
    default:
      return '';
  }
}

String _formatDate(DateTime date) {
  return '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
