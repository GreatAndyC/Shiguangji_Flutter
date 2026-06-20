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
    },
    {
      'goal': UserGoal.maintain,
      'title': '维持',
    },
    {
      'goal': UserGoal.gainWeight,
      'title': '增重',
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
  static const double _cardHeight =
      AppSpacing.huge * 3 + AppSpacing.xl + AppSpacing.sm;

  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: _cardHeight,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.goldLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected ? null : AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: (selected ? AppColors.primary : AppColors.textPrimary)
                  .withValues(alpha: selected ? 0.2 : 0.08),
              blurRadius: selected ? AppSpacing.lg : AppSpacing.base,
              offset: Offset(0, selected ? AppSpacing.sm : AppSpacing.stackSm),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              style: AppTextStyles.title2.copyWith(
                color: selected ? AppColors.cardBg : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected)
              const Positioned(
                right: 0,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.cardBg,
                  size: AppSpacing.xl + AppSpacing.sm,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
