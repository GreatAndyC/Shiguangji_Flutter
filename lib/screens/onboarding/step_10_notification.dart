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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: 28,
            ),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '食光机想向您发送通知',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  '通知提醒可能包括锁屏通知、声音、振动和桌面角标等形式。\n您可在“设置”中随时修改。',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  children: [
                    Expanded(
                      child: _PermissionButton(
                        label: '不允许',
                        primary: false,
                        onTap: onNext,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: _PermissionButton(
                        label: '允许',
                        primary: true,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('通知权限接入会在后续版本开放，当前先完成计划设置。'),
                            ),
                          );
                          onNext();
                        },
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

class _PermissionButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _PermissionButton({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
          decoration: BoxDecoration(
            color: primary ? AppColors.primary : AppColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primary
                  ? Colors.transparent
                  : AppColors.fill.withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: primary
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.headline.copyWith(
              color: primary ? AppColors.cardBg : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
