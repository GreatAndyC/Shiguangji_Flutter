import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 8: 目标结果展示
class Step08Result extends StatelessWidget {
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
    String prefix, highlight, suffix;

    if (diff > 0.1) {
      prefix = '增加 ';
      highlight = '${diff.abs().toStringAsFixed(1)} kg';
      suffix = ' 是完全可以实现的！';
    } else if (diff < -0.1) {
      prefix = '减掉 ';
      highlight = '${diff.abs().toStringAsFixed(1)} kg';
      suffix = ' 是一个非常现实的目标！';
    } else {
      prefix = '保持当前体重';
      highlight = '';
      suffix = ' 是很健康的选择！';
    }

    return OnboardingLayout(
      title: '',
      progress: 8 / 12,
      showBack: true,
      onBack: onBack,
      onNext: onNext,
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star, size: 80, color: AppColors.primary),
          const SizedBox(height: 20),

          // 高亮文字
          if (highlight.isNotEmpty)
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                children: [
                  TextSpan(text: prefix),
                  TextSpan(
                    text: highlight,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  TextSpan(text: suffix),
                ],
              ),
            )
          else
            Text(
              prefix + suffix,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),

          const SizedBox(height: 20),
          Text(
            '有 90% 的用户表示，在使用食光机后体型变化明显，而且不容易反弹。',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
