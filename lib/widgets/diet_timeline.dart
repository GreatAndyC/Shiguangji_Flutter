import 'package:flutter/material.dart';
import '../config/design_system.dart';
import '../models/core/food_record.dart';

/// 饮食时间线 — 按餐次显示当天饮食记录
class DietTimeline extends StatelessWidget {
  final Map<MealType, List<FoodRecord>> groupedRecords;
  final ValueChanged<MealType>? onAddMeal;

  const DietTimeline({
    super.key,
    required this.groupedRecords,
    this.onAddMeal,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '饮食记录',
            style: AppTextStyles.title3.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ..._mealSlots.map(
            (slot) => _MealSlotRow(
              slot: slot,
              records: groupedRecords[slot.mealType] ?? const [],
              onAdd: onAddMeal == null ? null : () => onAddMeal!(slot.mealType),
            ),
          ),
        ],
      ),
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
