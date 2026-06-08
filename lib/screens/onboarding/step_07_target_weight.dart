import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 7: 目标体重
class Step07TargetWeight extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step07TargetWeight({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step07TargetWeight> createState() => _Step07TargetWeightState();
}

class _Step07TargetWeightState extends State<Step07TargetWeight> {
  late double _targetWeight;

  @override
  void initState() {
    super.initState();
    _targetWeight = widget.profile.targetWeightKg > 0
        ? widget.profile.targetWeightKg
        : widget.profile.weightKg;
  }

  @override
  Widget build(BuildContext context) {
    final diff = _targetWeight - widget.profile.weightKg;
    String diffText;
    Color diffColor;
    if (diff > 0.1) {
      diffText = '计划增重 ${diff.toStringAsFixed(1)} kg';
      diffColor = AppColors.info;
    } else if (diff < -0.1) {
      diffText = '计划减重 ${diff.abs().toStringAsFixed(1)} kg';
      diffColor = AppColors.success;
    } else {
      diffText = '维持当前体重';
      diffColor = AppColors.textSecondary;
    }

    return OnboardingLayout(
      title: '目标体重',
      description: '设定一个合理的目标，我们将据此为您推荐每日热量。',
      progress: 7 / 12,
      showBack: true,
      onBack: widget.onBack,
      onNext: () {
        widget.profile.targetWeightKg = _targetWeight;
        widget.onNext();
      },
      content: Column(
        children: [
          // 大数字显示
          Text(
            _targetWeight.toStringAsFixed(1),
            style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w700),
          ),
          Text('kg', style: AppTextStyles.title2.copyWith(color: AppColors.textSecondary)),

          const SizedBox(height: 20),

          // 差异提示
          Text(diffText, style: TextStyle(fontSize: 17, color: diffColor)),

          const SizedBox(height: 20),

          // 滑块
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _targetWeight,
              min: 30,
              max: 150,
              divisions: 1200,
              onChanged: (v) => setState(() => _targetWeight = double.parse(v.toStringAsFixed(1))),
            ),
          ),

          const SizedBox(height: 10),
          const Text('这将帮助你确定合适的增/减重计划', style: AppTextStyles.caption1),
        ],
      ),
    );
  }
}
