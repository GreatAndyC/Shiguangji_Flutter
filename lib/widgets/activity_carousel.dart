import 'package:flutter/material.dart';
import '../config/design_system.dart';

/// 每日活动轮播 — 饮水 + 运动卡片
class ActivityCarousel extends StatefulWidget {
  const ActivityCarousel({super.key});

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
            children: const [
              _WaterCard(),
              _ExerciseCard(),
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
                    : AppColors.textSecondary.withOpacity(0.3),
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
  const _WaterCard();

  @override
  Widget build(BuildContext context) {
    // Mock data
    const currentGlasses = 3;
    const goalGlasses = 8;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill.withOpacity(0.4),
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
                  '$currentGlasses / $goalGlasses 杯',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.water,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(color: AppColors.separator.withOpacity(0.3), height: 1),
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
                      filled
                          ? Icons.water_drop
                          : Icons.water_drop_outlined,
                      size: 32,
                      color: filled
                          ? AppColors.water
                          : AppColors.textSecondary.withOpacity(0.3),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Text(
                '点击添加一杯水',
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
  const _ExerciseCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.fill.withOpacity(0.4),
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
                  '0 kcal',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Divider(color: AppColors.separator.withOpacity(0.3), height: 1),
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.directions_run,
                        size: 48, color: AppColors.textSecondary),
                    SizedBox(height: AppSpacing.md),
                    Text(
                      '还没有运动记录',
                      style: TextStyle(
                        fontSize: 13,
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
