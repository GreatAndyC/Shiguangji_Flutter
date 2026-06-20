import 'package:flutter/material.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 8: 目标结果展示
class Step08Result extends StatelessWidget {
  static const double _badgeSize = AppSpacing.huge * 3;

  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step08Result({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final diff = profile.targetWeightKg - profile.weightKg;
    final isMaintain = diff.abs() <= 0.1;
    final highlight = isMaintain ? '' : '${diff.abs().toStringAsFixed(1)} kg';
    final headline = isMaintain
        ? '保持当前体重 是很健康的选择！'
        : diff > 0
            ? '增加 $highlight 是完全可以实现的！'
            : '减掉 $highlight 是一个非常现实的目标！';

    return OnboardingLayout(
      title: '',
      progress: 8 / 12,
      showBack: true,
      onBack: onBack,
      onNext: onNext,
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.95),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.cardBg,
              size: AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm,
            ),
          ),
          const SizedBox(height: AppSpacing.huge + AppSpacing.xl),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: AppTextStyles.title1.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.huge),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
            child: Text(
              '有 90% 的用户表示，在使用食光机后体型变化明显，而且不容易反弹。',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
