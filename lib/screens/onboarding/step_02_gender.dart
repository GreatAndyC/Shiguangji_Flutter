import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 2: 性别选择
class Step02Gender extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step02Gender({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step02Gender> createState() => _Step02GenderState();
}

class _Step02GenderState extends State<Step02Gender> {
  UserGender? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.gender;
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '请选择您的性别',
      description: '性别数据将帮助我们更准确地计算您的基础代谢率(BMR)。',
      progress: 2 / 12,
      showBack: true,
      isNextDisabled: _selected == null,
      onBack: widget.onBack,
      onNext: () {
        if (_selected != null) {
          widget.profile.gender = _selected!;
          widget.onNext();
        }
      },
      content: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _GenderCard(
            icon: Icons.male_rounded,
            title: '男性',
            isSelected: _selected == UserGender.male,
            onTap: () => setState(() => _selected = UserGender.male),
          ),
          const SizedBox(width: AppSpacing.xl),
          _GenderCard(
            icon: Icons.female_rounded,
            title: '女性',
            isSelected: _selected == UserGender.female,
            onTap: () => setState(() => _selected = UserGender.female),
          ),
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderCard({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 250),
        child: Container(
          width: 150,
          height: 170,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.14 : 0.08),
                blurRadius: isSelected ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.28)
                  : AppColors.fill.withValues(alpha: 0.5),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.fill.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                title,
                style: AppTextStyles.headline.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
