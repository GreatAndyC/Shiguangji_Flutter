import 'package:flutter/material.dart';

import '../config/design_system.dart';
import '../models/core/food_record.dart';
import '../models/home/home_meal_section.dart';

/// 首页饮食时间线 — 首页可见餐次中心
class DietTimeline extends StatelessWidget {
  final DateTime date;
  final List<HomeMealSection> mealSections;
  final int totalCalories;
  final int totalCarbs;
  final int totalProtein;
  final int totalFat;

  const DietTimeline({
    super.key,
    required this.date,
    required this.mealSections,
    required this.totalCalories,
    required this.totalCarbs,
    required this.totalProtein,
    required this.totalFat,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = _isToday(date);
    final totalCount = mealSections.fold<int>(
      0,
      (sum, section) => sum + section.records.length,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TimelineHeader(
            date: date,
            isToday: isToday,
            totalCount: totalCount,
            totalCalories: totalCalories,
            totalCarbs: totalCarbs,
            totalProtein: totalProtein,
            totalFat: totalFat,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (totalCount == 0)
            const _DietEmptyState()
          else
            ...mealSections.map((section) {
              return Padding(
                padding:
                    const EdgeInsets.only(bottom: AppSpacing.sectionSpacing),
                child: _MealSectionCard(
                  section: section,
                  isToday: isToday,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DietEmptyState extends StatelessWidget {
  static const double _heroSize =
      AppSpacing.huge * 2 + AppSpacing.xxl + AppSpacing.base;

  const _DietEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: _heroSize,
            height: _heroSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Icon(
              Icons.restaurant_menu_rounded,
              size: 36,
              color: AppColors.primary.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '今天还没有饮食记录',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            '点击右下角的 + 按钮开始记录',
            textAlign: TextAlign.center,
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineHeader extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final int totalCount;
  final int totalCalories;
  final int totalCarbs;
  final int totalProtein;
  final int totalFat;

  const _TimelineHeader({
    required this.date,
    required this.isToday,
    required this.totalCount,
    required this.totalCalories,
    required this.totalCarbs,
    required this.totalProtein,
    required this.totalFat,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isToday ? '今日饮食' : '${date.month}月${date.day}日饮食',
                style: AppTextStyles.title3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.stackXs),
              Text(
                totalCount == 0 ? '按餐次查看今天还缺哪些记录' : '共 $totalCount 条记录',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (totalCount > 0) ...[
          Row(
            children: [
              _NutrientBadge(
                label: '碳水',
                value: '${totalCarbs}g',
                color: AppColors.info,
              ),
              const SizedBox(width: AppSpacing.md),
              _NutrientBadge(
                label: '蛋白',
                value: '${totalProtein}g',
                color: AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.md),
              _NutrientBadge(
                label: '脂肪',
                value: '${totalFat}g',
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.base),
          Row(
            children: [
              _NutrientRatioRing(
                carbs: totalCarbs,
                protein: totalProtein,
                fat: totalFat,
              ),
              const SizedBox(width: AppSpacing.base),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$totalCalories',
                    style: AppTextStyles.title3.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: AppTextStyles.caption2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MealSectionCard extends StatelessWidget {
  static const double _headerIconSize = AppSpacing.huge + AppSpacing.stackXs;

  final HomeMealSection section;
  final bool isToday;

  const _MealSectionCard({
    required this.section,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final style = _mealStyleFor(section.mealType);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: _headerIconSize,
              height: _headerIconSize,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(
                style.icon,
                color: style.color,
                size: AppSpacing.xl,
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                style.label,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (section.records.isNotEmpty)
              Text(
                '${section.records.length} 条 · ${section.totalCalories} kcal',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              Text(
                '暂无记录',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        if (section.records.isEmpty)
          _MealEmptyState(
            style: style,
            isToday: isToday,
          )
        else
          Column(
            children: List.generate(
              section.records.length,
              (index) => _TimelineItemCard(
                record: section.records[index],
                isFirst: index == 0,
                isLast: index == section.records.length - 1,
                forceMealStyle: style,
              ),
            ),
          ),
      ],
    );
  }
}

class _MealEmptyState extends StatelessWidget {
  static const double _heroSize = AppSpacing.huge + AppSpacing.xxl;

  final _MealTimelineStyle style;
  final bool isToday;

  const _MealEmptyState({
    required this.style,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: style.color.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: _heroSize,
            height: _heroSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: style.color.withValues(alpha: 0.12),
            ),
            child: Icon(
              style.icon,
              color: style.color,
              size: AppSpacing.xxl,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? '这一餐还没记录' : '这一天的这餐暂无记录',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.stackSm),
                Text(
                  '可以从右下角 + 快速补上 ${style.label}。',
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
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

class _TimelineItemCard extends StatelessWidget {
  final FoodRecord record;
  final bool isFirst;
  final bool isLast;
  final _MealTimelineStyle forceMealStyle;

  const _TimelineItemCard({
    required this.record,
    required this.isFirst,
    required this.isLast,
    required this.forceMealStyle,
  });

  @override
  Widget build(BuildContext context) {
    final style = forceMealStyle;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.base),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TimelineRail(
            color: style.color,
            isFirst: isFirst,
            isLast: isLast,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.cardBg.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(AppSpacing.lg),
                boxShadow: AppShadows.card,
                border: Border.all(
                  color: AppColors.cardBg.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FoodPlaceholder(
                    color: style.color,
                    icon: style.icon,
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              style.icon,
                              size: 11,
                              color: style.color,
                            ),
                            const SizedBox(width: AppSpacing.stackXs),
                            Text(
                              style.label,
                              style: AppTextStyles.caption2.copyWith(
                                color: style.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          record.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.stackXs),
                            Text(
                              '${record.calories.toStringAsFixed(0)} kcal',
                              style: AppTextStyles.caption1.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatTime(record.recordedAt),
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '碳 ${record.carbs.toStringAsFixed(0)}g',
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.info,
                        ),
                      ),
                      Text(
                        '蛋 ${record.protein.toStringAsFixed(0)}g',
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                      Text(
                        '脂 ${record.fat.toStringAsFixed(0)}g',
                        style: AppTextStyles.caption2.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.stackSm),
                    child: Icon(
                      Icons.chevron_right,
                      size: AppSpacing.base,
                      color: AppColors.textSecondary.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRail extends StatelessWidget {
  final Color color;
  final bool isFirst;
  final bool isLast;

  const _TimelineRail({
    required this.color,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.huge,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: 2,
              color:
                  isFirst ? Colors.transparent : color.withValues(alpha: 0.28),
            ),
          ),
          Container(
            width: AppSpacing.xl,
            height: AppSpacing.xl,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
            ),
            child: Center(
              child: Container(
                width: AppSpacing.base - 2,
                height: AppSpacing.base - 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: 2,
              color:
                  isLast ? Colors.transparent : color.withValues(alpha: 0.28),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodPlaceholder extends StatelessWidget {
  static const double _placeholderSize = AppSpacing.huge * 2 + AppSpacing.sm;

  final Color color;
  final IconData icon;

  const _FoodPlaceholder({
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _placeholderSize,
      height: _placeholderSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.stackMd + 2),
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.12),
            color.withValues(alpha: 0.22),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        icon,
        size: AppSpacing.xxl,
        color: color.withValues(alpha: 0.8),
      ),
    );
  }
}

class _NutrientBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NutrientBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          value,
          style: AppTextStyles.caption1.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption2.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _NutrientRatioRing extends StatelessWidget {
  final int carbs;
  final int protein;
  final int fat;

  const _NutrientRatioRing({
    required this.carbs,
    required this.protein,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.huge,
      height: AppSpacing.huge,
      child: CustomPaint(
        painter: _NutrientRatioRingPainter(
          carbs: carbs,
          protein: protein,
          fat: fat,
        ),
      ),
    );
  }
}

class _NutrientRatioRingPainter extends CustomPainter {
  final int carbs;
  final int protein;
  final int fat;

  const _NutrientRatioRingPainter({
    required this.carbs,
    required this.protein,
    required this.fat,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 2;
    const strokeWidth = 4.0;
    final total = carbs + protein + fat;
    final carbsRatio = total > 0 ? carbs / total : 0.33;
    final proteinRatio = total > 0 ? protein / total : 0.33;
    final fatRatio = total > 0 ? fat / total : 0.34;

    final backgroundPaint = Paint()
      ..color = AppColors.separator.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, backgroundPaint);

    final fatPaint = Paint()
      ..color = AppColors.warning
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final proteinPaint = Paint()
      ..color = AppColors.danger
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final carbsPaint = Paint()
      ..color = AppColors.info
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      arcRect,
      -1.5708,
      6.2832 * fatRatio,
      false,
      fatPaint,
    );
    canvas.drawArc(
      arcRect,
      -1.5708,
      6.2832 * (carbsRatio + proteinRatio),
      false,
      proteinPaint,
    );
    canvas.drawArc(
      arcRect,
      -1.5708,
      6.2832 * carbsRatio,
      false,
      carbsPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _NutrientRatioRingPainter oldDelegate) {
    return oldDelegate.carbs != carbs ||
        oldDelegate.protein != protein ||
        oldDelegate.fat != fat;
  }
}

class _MealTimelineStyle {
  final String label;
  final Color color;
  final IconData icon;

  const _MealTimelineStyle({
    required this.label,
    required this.color,
    required this.icon,
  });
}

_MealTimelineStyle _mealStyleFor(MealType mealType) {
  switch (mealType) {
    case MealType.breakfast:
      return const _MealTimelineStyle(
        label: '早餐',
        color: AppColors.primary,
        icon: Icons.sunny_snowing,
      );
    case MealType.lunch:
      return const _MealTimelineStyle(
        label: '午餐',
        color: AppColors.warning,
        icon: Icons.wb_sunny_outlined,
      );
    case MealType.dinner:
      return const _MealTimelineStyle(
        label: '晚餐',
        color: AppColors.primaryDark,
        icon: Icons.nights_stay_outlined,
      );
    case MealType.snack:
      return const _MealTimelineStyle(
        label: '加餐',
        color: AppColors.info,
        icon: Icons.local_cafe_outlined,
      );
  }
}

String _formatTime(DateTime dateTime) {
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

bool _isToday(DateTime date) {
  final now = DateTime.now();
  return now.year == date.year &&
      now.month == date.month &&
      now.day == date.day;
}
