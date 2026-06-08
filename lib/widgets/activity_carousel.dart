import 'package:flutter/material.dart';
import '../config/design_system.dart';

/// 每日活动轮播 — 饮水 + 运动卡片
class ActivityCarousel extends StatefulWidget {
  final int currentWaterMl;
  final int waterTargetMl;
  final double exerciseCalories;
  final int exerciseMinutes;

  const ActivityCarousel({
    super.key,
    this.currentWaterMl = 0,
    this.waterTargetMl = 2000,
    this.exerciseCalories = 0,
    this.exerciseMinutes = 0,
  });

  @override
  State<ActivityCarousel> createState() => _ActivityCarouselState();
}

class _ActivityCarouselState extends State<ActivityCarousel> {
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
          height: 200,
          child: PageView(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [
              _WaterCard(
                currentWaterMl: widget.currentWaterMl,
                waterTargetMl: widget.waterTargetMl,
              ),
              _ExerciseCard(
                exerciseCalories: widget.exerciseCalories,
                exerciseMinutes: widget.exerciseMinutes,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // 页面指示器
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (i) {
            final active = _currentPage == i;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 10 : 8,
              height: active ? 10 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? AppColors.textPrimary
                    : AppColors.textSecondary.withValues(alpha: 0.3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// 饮水追踪卡片
class _WaterCard extends StatelessWidget {
  final int currentWaterMl;
  final int waterTargetMl;

  const _WaterCard({
    required this.currentWaterMl,
    required this.waterTargetMl,
  });

  @override
  Widget build(BuildContext context) {
    final currentGlasses = (currentWaterMl / 250).round();
    final goalGlasses = waterTargetMl <= 0 ? 8 : (waterTargetMl / 250).ceil();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '今日饮水',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '$currentWaterMl / $waterTargetMl ml',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.water,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(
                color: AppColors.separator.withValues(alpha: 0.3), height: 1),
            const SizedBox(height: AppSpacing.base),
            // 水杯图标行
            Expanded(
              child: Center(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List.generate(goalGlasses, (i) {
                    final filled = i < currentGlasses;
                    return Icon(
                      filled ? Icons.water_drop : Icons.water_drop_outlined,
                      size: 32,
                      color: filled
                          ? AppColors.water
                          : AppColors.textSecondary.withValues(alpha: 0.3),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Text(
                currentWaterMl == 0 ? '还没有饮水记录' : '继续保持补水节奏',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 运动卡片
class _ExerciseCard extends StatelessWidget {
  final double exerciseCalories;
  final int exerciseMinutes;

  const _ExerciseCard({
    required this.exerciseCalories,
    required this.exerciseMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '今日运动',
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
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(
                color: AppColors.separator.withValues(alpha: 0.3), height: 1),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_run,
                      size: 48,
                      color: exerciseMinutes > 0
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      exerciseMinutes > 0
                          ? '累计 $exerciseMinutes 分钟运动'
                          : '还没有运动记录',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
