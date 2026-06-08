import 'package:flutter/material.dart';
import '../config/design_system.dart';
import '../models/core/food_record.dart';

/// 饮食时间线 — 按餐次显示当天饮食记录
class DietTimeline extends StatelessWidget {
  final DateTime date;
  final Map<MealType, List<FoodRecord>> groupedRecords;
  final int totalCalories;
  final int totalCarbs;
  final int totalProtein;
  final int totalFat;
  final ValueChanged<MealType>? onAddMeal;

  const DietTimeline({
    super.key,
    required this.date,
    required this.groupedRecords,
    required this.totalCalories,
    required this.totalCarbs,
    required this.totalProtein,
    required this.totalFat,
    this.onAddMeal,
  });

  @override
  Widget build(BuildContext context) {
    final totalCount = groupedRecords.values.fold<int>(
      0,
      (sum, records) => sum + records.length,
    );
    final isToday = _isToday(date);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    if (totalCount > 0) ...[
                      const SizedBox(height: AppSpacing.stackXs),
                      Text(
                        '共 $totalCount 条记录',
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (totalCount > 0)
                Row(
                  children: [
                    _NutrientBadge(
                      label: '碳水',
                      value: '${totalCarbs}g',
                      color: AppColors.info,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _NutrientBadge(
                      label: '蛋白',
                      value: '${totalProtein}g',
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _NutrientBadge(
                      label: '脂肪',
                      value: '${totalFat}g',
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$totalCalories',
                          style: AppTextStyles.headline.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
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
          ),
          const SizedBox(height: AppSpacing.xl),
          if (totalCount == 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.huge,
              ),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: AppSpacing.huge + AppSpacing.base,
                    color: AppColors.primary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text(
                    isToday ? '今天还没有饮食记录' : '这一天还没有饮食记录',
                    style: AppTextStyles.subheadline.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '下面的餐次入口已经准备好了，点右上角或每个餐次右侧按钮都能快速补记录。',
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          if (totalCount > 0) ...[
            ..._mealSlots.map(
              (slot) => _MealSlotRow(
                slot: slot,
                records: groupedRecords[slot.mealType] ?? const [],
                onAdd:
                    onAddMeal == null ? null : () => onAddMeal!(slot.mealType),
              ),
            ),
          ],
        ],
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

class _MealSlot {
  final IconData icon;
  final String name;
  final Color color;
  final MealType mealType;

  const _MealSlot({
    required this.icon,
    required this.name,
    required this.color,
    required this.mealType,
  });
}

const _mealSlots = [
  _MealSlot(
    icon: Icons.wb_sunny_outlined,
    name: '早餐',
    color: AppColors.primary,
    mealType: MealType.breakfast,
  ),
  _MealSlot(
    icon: Icons.wb_cloudy_outlined,
    name: '午餐',
    color: AppColors.warning,
    mealType: MealType.lunch,
  ),
  _MealSlot(
    icon: Icons.nights_stay_outlined,
    name: '晚餐',
    color: AppColors.primaryDark,
    mealType: MealType.dinner,
  ),
  _MealSlot(
    icon: Icons.cookie_outlined,
    name: '加餐',
    color: AppColors.info,
    mealType: MealType.snack,
  ),
];

class _MealSlotRow extends StatelessWidget {
  final _MealSlot slot;
  final List<FoodRecord> records;
  final VoidCallback? onAdd;

  const _MealSlotRow({
    required this.slot,
    required this.records,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.base),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: slot.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(slot.icon, size: 20, color: slot.color),
                ),
                const SizedBox(width: AppSpacing.base),
                Text(
                  slot.name,
                  style: AppTextStyles.subheadline.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onAdd,
                  child: Icon(
                    Icons.add_circle_outline,
                    size: 22,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            if (records.isEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '还没有${slot.name}记录，点右侧按钮快速补充。',
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              Column(
                children: records.map((record) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.base),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.name,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.stackXs),
                              Text(
                                '${record.quantity.toStringAsFixed(0)} g · ${_formatTime(record.recordedAt)}',
                                style: AppTextStyles.caption1.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.base),
                        Text(
                          '${record.calories.toStringAsFixed(0)} kcal',
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

String _formatTime(DateTime dateTime) {
  return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}

bool _isToday(DateTime date) {
  final now = DateTime.now();
  return now.year == date.year &&
      now.month == date.month &&
      now.day == date.day;
}
