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
    {'goal': UserGoal.loseWeight, 'title': '减重', 'icon': Icons.trending_down},
    {'goal': UserGoal.maintain, 'title': '维持体重', 'icon': Icons.trending_flat},
    {'goal': UserGoal.gainWeight, 'title': '增重', 'icon': Icons.trending_up},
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
        children: _goals.map((g) {
          final goal = g['goal'] as UserGoal;
          final isSelected = _selected == goal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () => setState(() => _selected = goal),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.fill,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : Colors.black.withValues(alpha: 0.05),
                      blurRadius: isSelected ? 8 : 3,
                      offset: Offset(0, isSelected ? 4 : 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      g['icon'] as IconData,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      g['title'] as String,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
