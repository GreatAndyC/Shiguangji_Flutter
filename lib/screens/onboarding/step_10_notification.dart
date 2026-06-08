import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import 'onboarding_layout.dart';

/// Step 10: 通知权限
class Step10Notification extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step10Notification({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '通过通知更好地达成目标',
      description: '开启通知提醒，帮助您坚持每日计划与目标达成。',
      progress: 10 / 12,
      showBack: true,
      onBack: onBack,
      onNext: onNext,
      content: Column(
        children: [
          // 系统通知弹窗模拟
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  '食光机想向您发送通知',
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 12),
                Text(
                  '通知提醒可能包括锁屏通知、声音、振动和桌面角标等形式。\n您可在"设置"中随时修改。',
                  style: AppTextStyles.subheadline
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onNext,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('不允许'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('通知权限接入会在后续版本开放，当前先完成计划设置。'),
                            ),
                          );
                          onNext();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          shadowColor: AppColors.primary.withValues(alpha: 0.4),
                          elevation: 4,
                        ),
                        child: const Text('允许'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
