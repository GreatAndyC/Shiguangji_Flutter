import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/design_system.dart';
import '../models/core/exercise_record.dart';
import '../models/core/water_log.dart';

final NumberFormat _numberFormat = NumberFormat('#,##0');

String _formatNumber(int value) => _numberFormat.format(value);

class ActivityCarousel extends StatefulWidget {
  final DateTime date;
  final List<WaterLog> waterLogs;
  final int currentWaterMl;
  final int waterTargetMl;
  final List<ExerciseRecord> exerciseRecords;
  final double exerciseCalories;
  final int exerciseMinutes;
  final ValueChanged<int>? onQuickAddWater;
  final VoidCallback? onAddExercise;
  final VoidCallback? onOpenExerciseDetail;

  const ActivityCarousel({
    super.key,
    required this.date,
    this.waterLogs = const [],
    this.currentWaterMl = 0,
    this.waterTargetMl = 2000,
    this.exerciseRecords = const [],
    this.exerciseCalories = 0,
    this.exerciseMinutes = 0,
    this.onQuickAddWater,
    this.onAddExercise,
    this.onOpenExerciseDetail,
  });

  @override
  State<ActivityCarousel> createState() => _ActivityCarouselState();
}

class _ActivityCarouselState extends State<ActivityCarousel> {
  static const double _carouselHeight = 220;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: _carouselHeight,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              _WaterCard(
                date: widget.date,
                waterLogs: widget.waterLogs,
                currentWaterMl: widget.currentWaterMl,
                waterTargetMl: widget.waterTargetMl,
                onQuickAddWater: widget.onQuickAddWater,
              ),
              _ExerciseCard(
                date: widget.date,
                exerciseRecords: widget.exerciseRecords,
                exerciseCalories: widget.exerciseCalories,
                exerciseMinutes: widget.exerciseMinutes,
                onAddExercise: widget.onAddExercise,
                onOpenDetail: widget.onOpenExerciseDetail,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (index) {
            final isActive = _currentPage == index;
            return AnimatedScale(
              duration: const Duration(milliseconds: 220),
              scale: isActive ? 1.2 : 1,
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.stackSm),
                width: AppSpacing.md,
                height: AppSpacing.md,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.textPrimary
                      : AppColors.textSecondary.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _WaterCard extends StatelessWidget {
  static const double _titleIconGap = AppSpacing.sm;
  static const double _bottleWidth =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm;

  final DateTime date;
  final List<WaterLog> waterLogs;
  final int currentWaterMl;
  final int waterTargetMl;
  final ValueChanged<int>? onQuickAddWater;

  const _WaterCard({
    required this.date,
    required this.waterLogs,
    required this.currentWaterMl,
    required this.waterTargetMl,
    this.onQuickAddWater,
  });

  @override
  Widget build(BuildContext context) {
    final progress = waterTargetMl <= 0
        ? 0.0
        : (currentWaterMl / waterTargetMl).clamp(0.0, 1.0);
    final recentLogs = [...waterLogs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.water_drop,
                      color: AppColors.info,
                      size: AppSpacing.lg,
                    ),
                    const SizedBox(width: _titleIconGap),
                    Text(
                      _title(date),
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  '${_formatNumber(currentWaterMl)} / ${_formatNumber(waterTargetMl)} ml',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.info,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(
              color: AppColors.separator.withValues(alpha: 0.3),
              height: 1,
            ),
            const SizedBox(height: AppSpacing.base),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: _bottleWidth,
                    child: _WaterBottle(progress: progress),
                  ),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(
                    child: recentLogs.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                size: AppSpacing.xxl,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                _emptyLabel(date),
                                style: AppTextStyles.caption1.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          )
                        : ScrollConfiguration(
                            behavior: const ScrollBehavior()
                                .copyWith(scrollbars: false),
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: recentLogs.length,
                              itemBuilder: (context, index) {
                                final log = recentLogs[index];
                                return Row(
                                  children: [
                                    Icon(
                                      Icons.water_drop,
                                      size: AppSpacing.md,
                                      color:
                                          AppColors.info.withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(
                                      _formatTime(log.recordedAt),
                                      style: AppTextStyles.caption1.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(
                                      '${_formatNumber(log.amountMl)}ml',
                                      style: AppTextStyles.caption1.copyWith(
                                        color: AppColors.info,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                );
                              },
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppSpacing.stackSm),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [250, 350, 500].map((amount) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.base),
                  child: _QuickAddButton(
                    amount: amount,
                    onTap: onQuickAddWater == null
                        ? null
                        : () => onQuickAddWater!(amount),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _title(DateTime date) {
    final today = DateTime.now();
    if (today.year == date.year &&
        today.month == date.month &&
        today.day == date.day) {
      return '今日饮水';
    }
    return '${date.month}月${date.day}日饮水';
  }

  String _emptyLabel(DateTime date) {
    final today = DateTime.now();
    if (today.year == date.year &&
        today.month == date.month &&
        today.day == date.day) {
      return '今天还没有饮水记录';
    }
    return '这一天还没有饮水记录';
  }

  String _formatTime(DateTime recordedAt) {
    final hour = recordedAt.hour.toString().padLeft(2, '0');
    final minute = recordedAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _QuickAddButton extends StatelessWidget {
  final int amount;
  final VoidCallback? onTap;

  const _QuickAddButton({
    required this.amount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.info.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_circle,
              size: AppSpacing.base,
              color: AppColors.info,
            ),
            const SizedBox(width: AppSpacing.stackXs),
            Text(
              '${_formatNumber(amount)}ml',
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterBottle extends StatelessWidget {
  final double progress;

  const _WaterBottle({
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fillHeight = constraints.maxHeight * progress;
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.3),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              height: fillHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.info.withValues(alpha: 0.35),
                    AppColors.info,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 2),
              ),
            ),
            Center(
              child: Text(
                '${(progress * 100).round()}%',
                style: AppTextStyles.footnote.copyWith(
                  color: progress > 0.5 ? AppColors.cardBg : AppColors.info,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final DateTime date;
  final List<ExerciseRecord> exerciseRecords;
  final double exerciseCalories;
  final int exerciseMinutes;
  final VoidCallback? onAddExercise;
  final VoidCallback? onOpenDetail;

  const _ExerciseCard({
    required this.date,
    required this.exerciseRecords,
    required this.exerciseCalories,
    required this.exerciseMinutes,
    this.onAddExercise,
    this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final previewRecords = exerciseRecords.take(3).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _exerciseTitle(date),
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${exerciseCalories.toStringAsFixed(0)} kcal',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.success,
                  ),
                ),
                if (exerciseRecords.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  GestureDetector(
                    onTap: onOpenDetail,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right,
                        size: AppSpacing.lg,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(
              color: AppColors.separator.withValues(alpha: 0.3),
              height: 1,
            ),
            const SizedBox(height: AppSpacing.base),
            Expanded(
              child: GestureDetector(
                onTap: onAddExercise,
                child: exerciseRecords.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_run,
                              size: 34,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _emptyExerciseLabel(date),
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ...previewRecords.map((record) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.base,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      record.name,
                                      style: AppTextStyles.subheadline.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${record.durationMinutes} 分钟',
                                    style: AppTextStyles.caption1.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.base),
                                  Text(
                                    '${record.caloriesBurned.toStringAsFixed(0)} kcal',
                                    style: AppTextStyles.caption1.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (exerciseRecords.length > 3)
                            Text(
                              '还有 ${exerciseRecords.length - 3} 条运动记录',
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            const Spacer(),
            Text(
              '累计 $exerciseMinutes 分钟运动',
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _exerciseTitle(DateTime date) {
    final today = DateTime.now();
    if (today.year == date.year &&
        today.month == date.month &&
        today.day == date.day) {
      return '今日运动';
    }
    return '${date.month}月${date.day}日运动';
  }

  String _emptyExerciseLabel(DateTime date) {
    final today = DateTime.now();
    if (today.year == date.year &&
        today.month == date.month &&
        today.day == date.day) {
      return '今天还没有运动记录';
    }
    return '这一天还没有运动记录';
  }
}
