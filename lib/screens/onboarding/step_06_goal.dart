import 'package:flutter/material.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 6: 目标选择
class Step06Goal extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step06Goal({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step06Goal> createState() => _Step06GoalState();
}

class _Step06GoalState extends State<Step06Goal> {
  UserGoal? _selected;

  static const _goals = [
    {
      'goal': UserGoal.loseWeight,
      'title': '减重',
      'subtitle': '帮助您逐步降低体重',
      'icon': Icons.trending_down_rounded,
    },
    {
      'goal': UserGoal.maintain,
      'title': '维持',
      'subtitle': '保持当前体重与状态',
      'icon': Icons.trending_flat_rounded,
    },
    {
      'goal': UserGoal.gainWeight,
      'title': '增重',
      'subtitle': '逐步增加体重与力量',
      'icon': Icons.trending_up_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.goal;
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '您的目标是什么？',
      description: '这有助于我们为您量身定制每日热量摄入计划。',
      progress: 6 / 12,
      showBack: true,
      isNextDisabled: _selected == null,
      onBack: widget.onBack,
      onNext: () {
        if (_selected != null) {
          widget.profile.goal = _selected!;
          widget.onNext();
        }
      },
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: _goals.map((goalData) {
          final goal = goalData['goal'] as UserGoal;
          final isSelected = _selected == goal;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            child: _GoalCard(
              title: goalData['title'] as String,
              subtitle: goalData['subtitle'] as String,
              icon: goalData['icon'] as IconData,
              selected: isSelected,
              onTap: () => setState(() => _selected = goal),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.xl,
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.fill.withValues(alpha: 0.45),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: selected ? 0.14 : 0.08),
              blurRadius: selected ? 14 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.fill.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.textSecondary,
                size: 26,
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subtitle,
                    style: AppTextStyles.subheadline.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.cardBg,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
