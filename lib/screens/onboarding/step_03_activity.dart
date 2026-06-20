import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 3: 活动强度选择
class Step03Activity extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step03Activity({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step03Activity> createState() => _Step03ActivityState();
}

class _Step03ActivityState extends State<Step03Activity> {
  int? _selected;

  static const _levels = [
    {'level': 1, 'title': '久坐', 'desc': '几乎不运动，日常以静坐为主。'},
    {'level': 2, 'title': '轻度活动', 'desc': '每周轻度运动 1-3 次。'},
    {'level': 3, 'title': '中等活动', 'desc': '每周中等强度运动 3-5 次。'},
    {'level': 4, 'title': '高度活动', 'desc': '每周高强度运动 6-7 次。'},
    {'level': 5, 'title': '极高活动', 'desc': '几乎每天都进行高强度训练。'},
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.activityLevel;
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '请选择您的日常运动强度',
      description: '我们将根据活动水平为您推荐更精准的热量与营养摄入。',
      progress: 3 / 12,
      showBack: true,
      isNextDisabled: _selected == null,
      onBack: widget.onBack,
      onNext: () {
        if (_selected != null) {
          widget.profile.activityLevel = _selected!;
          widget.onNext();
        }
      },
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: _levels.map((level) {
            final isSelected = _selected == level['level'];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: _ActivityLevelCard(
                title: level['title'] as String,
                description: level['desc'] as String,
                isSelected: isSelected,
                onTap: () => setState(() => _selected = level['level'] as int),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ActivityLevelCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _ActivityLevelCard({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.goldLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: (isSelected ? AppColors.primary : AppColors.textPrimary)
                  .withValues(alpha: isSelected ? 0.22 : 0.06),
              blurRadius: isSelected ? AppSpacing.lg : AppSpacing.base,
              offset:
                  Offset(0, isSelected ? AppSpacing.sm : AppSpacing.stackSm),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.headline.copyWith(
                      color:
                          isSelected ? AppColors.cardBg : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    description,
                    style: AppTextStyles.body.copyWith(
                      color: isSelected
                          ? AppColors.cardBg.withValues(alpha: 0.9)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: AppSpacing.base),
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.cardBg,
                size: AppSpacing.xl + AppSpacing.sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
