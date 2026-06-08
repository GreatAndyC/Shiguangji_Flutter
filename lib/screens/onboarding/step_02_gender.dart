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
            symbol: '♂️',
            title: '男',
            isSelected: _selected == UserGender.male,
            onTap: () => setState(() => _selected = UserGender.male),
          ),
          const SizedBox(width: 20),
          _GenderCard(
            symbol: '♀️',
            title: '女',
            isSelected: _selected == UserGender.female,
            onTap: () => setState(() => _selected = UserGender.female),
          ),
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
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
          width: 140,
          height: 160,
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [AppColors.primary, Color(0xFFFFD60A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : AppColors.fill,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.15 : 0.05),
                blurRadius: isSelected ? 8 : 3,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(symbol, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
