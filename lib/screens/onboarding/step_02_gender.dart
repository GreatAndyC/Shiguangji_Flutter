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
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GenderCard(
              symbol: '♂',
              title: '男性',
              isSelected: _selected == UserGender.male,
              onTap: () => setState(() => _selected = UserGender.male),
            ),
            const SizedBox(width: AppSpacing.xl),
            _GenderCard(
              symbol: '♀',
              title: '女性',
              isSelected: _selected == UserGender.female,
              onTap: () => setState(() => _selected = UserGender.female),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  static const double _cardWidth = AppSpacing.huge * 4 + AppSpacing.base;
  static const double _cardHeight = AppSpacing.huge * 5;
  static const double _symbolFontSize =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.base;

  final String symbol;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderCard({
    required this.symbol,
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
          width: _cardWidth,
          height: _cardHeight,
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
                    .withValues(alpha: isSelected ? 0.22 : 0.08),
                blurRadius: isSelected ? AppSpacing.lg : AppSpacing.base,
                offset:
                    Offset(0, isSelected ? AppSpacing.sm : AppSpacing.stackSm),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                symbol,
                style: AppTextStyles.largeTitle.copyWith(
                  fontSize: _symbolFontSize,
                  color:
                      isSelected ? AppColors.cardBg : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                title,
                style: AppTextStyles.headline.copyWith(
                  fontWeight: FontWeight.w600,
                  color:
                      isSelected ? AppColors.cardBg : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
