import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 13: 计划摘要
class Step13PlanSummary extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onFinish;
  final VoidCallback onBack;

  const Step13PlanSummary({
    super.key,
    required this.profile,
    required this.onFinish,
    required this.onBack,
  });

  // 简单 BMR 计算（Mifflin-St Jeor）
  double _calcBMR() {
    final weight = profile.weightKg;
    final height = profile.heightCm;
    final age = profile.birthday != null
        ? DateTime.now().difference(profile.birthday!).inDays ~/ 365
        : 25;
    if (profile.gender == UserGender.male) {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  // TDEE 计算
  double _calcTDEE() {
    final bmr = _calcBMR();
    const multipliers = [1.2, 1.375, 1.55, 1.725, 1.9];
    final idx = (profile.activityLevel - 1).clamp(0, 4);
    return bmr * multipliers[idx];
  }

  @override
  Widget build(BuildContext context) {
    final bmr = _calcBMR();
    final tdee = _calcTDEE();
    final targetCalories = profile.goal == UserGoal.maintain
        ? tdee
        : profile.goal == UserGoal.loseWeight
            ? tdee - 500
            : tdee + 500;

    return OnboardingLayout(
      title: '您的基础代谢率 (BMR) 为',
      progress: 13 / 12,
      showBack: true,
      onBack: onBack,
      onNext: onFinish,
      content: Column(
        children: [
          // BMR 大数字
          Text(
            '${bmr.toInt()}',
            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700),
          ),
          const Text('kcal/天', style: AppTextStyles.subheadline),
          Text(
            '根据 Mifflin-St Jeor 公式计算得出',
            style: AppTextStyles.caption1.copyWith(color: AppColors.textSecondary),
          ),

          const SizedBox(height: 30),

          // 每日推荐摄入
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('每日推荐摄入', style: AppTextStyles.headline),
                const SizedBox(height: 8),
                Text(
                  '${targetCalories.toInt()}',
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
                const Text('kcal/天', style: AppTextStyles.subheadline),
                const SizedBox(height: 16),
                const Text('为了达到目标，这是您每天的营养配额：', style: AppTextStyles.caption1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NutrientCircle(label: '蛋白质', value: '${(targetCalories * 0.3 / 4).toInt()}g', color: AppColors.info),
                    _NutrientCircle(label: '脂肪', value: '${(targetCalories * 0.3 / 9).toInt()}g', color: const Color(0xFFFFD60A)),
                    _NutrientCircle(label: '碳水', value: '${(targetCalories * 0.4 / 4).toInt()}g', color: AppColors.success),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 开始使用按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onFinish,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                shadowColor: AppColors.primary.withValues(alpha: 0.4),
                elevation: 8,
              ),
              child: const Text(
                '开始使用食光机',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NutrientCircle extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NutrientCircle({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Center(
            child: Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.caption2),
      ],
    );
  }
}
