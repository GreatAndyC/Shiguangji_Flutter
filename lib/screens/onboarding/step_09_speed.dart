import 'package:flutter/material.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 9: 减重/增重速度
class Step09Speed extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step09Speed({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step09Speed> createState() => _Step09SpeedState();
}

class _Step09SpeedState extends State<Step09Speed> {
  double _speed = 0.5; // kg/week

  String get _title {
    switch (widget.profile.goal) {
      case UserGoal.loseWeight:
        return '您希望多快减轻体重？';
      case UserGoal.gainWeight:
        return '您希望多快增加体重？';
      case UserGoal.maintain:
        return '保持体重的计划';
    }
  }

  String get _tip {
    if (_speed <= 0.2) return '轻松模式：容易坚持';
    if (_speed <= 0.7) return '推荐速度：科学健康';
    if (_speed <= 1.2) return '需要坚持：中等挑战';
    return '挑战模式：需要毅力';
  }

  Color get _tipColor {
    if (_speed <= 0.7) return AppColors.success;
    if (_speed <= 1.2) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: _title,
      description: widget.profile.goal == UserGoal.maintain
          ? '我们将根据您的 TDEE 为您推荐每日摄入量。'
          : '较快的速度意味着需要更严格地控制饮食。',
      progress: 9 / 12,
      showBack: true,
      onBack: widget.onBack,
      onNext: widget.onNext,
      content: widget.profile.goal == UserGoal.maintain
          ? _MaintainPlanPanel(
              speedText: _formatSpeedLabel(),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatSpeedLabel(),
                  style: AppTextStyles.largeTitle.copyWith(
                    color: _tipColor,
                    fontSize: 54,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  widget.profile.goal == UserGoal.gainWeight ? '每周增重' : '每周减重',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.huge),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: _tipColor,
                    inactiveTrackColor: AppColors.fill.withValues(alpha: 0.8),
                    thumbColor: _tipColor,
                    overlayColor: _tipColor.withValues(alpha: 0.18),
                    trackHeight: 8,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 16,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: _speed,
                    min: 0.1,
                    max: 1.5,
                    divisions: 14,
                    onChanged: (v) => setState(
                      () => _speed = double.parse(v.toStringAsFixed(1)),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  _tip,
                  style: AppTextStyles.headline.copyWith(
                    color: _tipColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }

  String _formatSpeedLabel() {
    if (widget.profile.goal == UserGoal.gainWeight) {
      return '${_speed.toStringAsFixed(1)} kg';
    }
    return '${_speed.toStringAsFixed(1)} kg';
  }
}

class _MaintainPlanPanel extends StatelessWidget {
  final String speedText;

  const _MaintainPlanPanel({
    required this.speedText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 84),
        Text(
          '目标',
          style: AppTextStyles.title3.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '保持现状',
          style: AppTextStyles.largeTitle.copyWith(
            color: AppColors.success,
            fontSize: 56,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.huge),
        Text(
          speedText,
          style: AppTextStyles.title2.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          '轻松保持当前状态',
          style: AppTextStyles.headline.copyWith(
            color: AppColors.info,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
