import 'package:flutter/material.dart';
import '../config/design_system.dart';

/// 饮食时间线 — 按餐次显示当天饮食记录
class DietTimeline extends StatelessWidget {
  const DietTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock: 暂无记录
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
          // 餐次占位
          ..._mealSlots.map((slot) => _MealSlotRow(slot: slot)),
        ],
      ),
    );
  }
}

class _MealSlot {
  final IconData icon;
  final String name;
  final Color color;
  final int calories;

  const _MealSlot({
    required this.icon,
    required this.name,
    required this.color,
    this.calories = 0,
  });
}

const _mealSlots = [
  _MealSlot(
      icon: Icons.wb_sunny_outlined, name: '早餐', color: Color(0xFFFF9500)),
  _MealSlot(
      icon: Icons.wb_cloudy_outlined, name: '午餐', color: Color(0xFFFF9500)),
  _MealSlot(icon: Icons.nights_stay_outlined, name: '晚餐', color: Color(0xFFFF9500)),
  _MealSlot(
      icon: Icons.cookie_outlined, name: '加餐', color: Color(0xFFFF9500)),
];

class _MealSlotRow extends StatelessWidget {
  final _MealSlot slot;

  const _MealSlotRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.base),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            // 图标
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: slot.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(slot.icon, size: 20, color: slot.color),
            ),
            const SizedBox(width: AppSpacing.base),
            // 名称
            Text(
              slot.name,
              style: AppTextStyles.subheadline.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            // 热量或添加按钮
            if (slot.calories > 0)
              Text(
                '${slot.calories} kcal',
                style: AppTextStyles.subheadline.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              Icon(Icons.add_circle_outline,
                  size: 22, color: AppColors.textSecondary.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}
