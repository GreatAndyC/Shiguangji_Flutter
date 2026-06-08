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
    {'level': 1, 'title': '久坐不动', 'desc': '几乎不运动，长时间坐着工作'},
    {'level': 2, 'title': '轻度活动', 'desc': '每周运动 1-3 次，轻度活动'},
    {'level': 3, 'title': '中度活动', 'desc': '每周运动 3-5 次，中等强度'},
    {'level': 4, 'title': '高度活动', 'desc': '每周运动 6-7 次，高强度'},
    {'level': 5, 'title': '极高活动', 'desc': '每天高强度运动或体力劳动'},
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
      content: Column(
        children: _levels.map((level) {
          final isSelected = _selected == level['level'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () => setState(() => _selected = level['level'] as int),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.fill,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : Colors.black.withValues(alpha: 0.05),
                      blurRadius: isSelected ? 6 : 3,
                      offset: Offset(0, isSelected ? 4 : 2),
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
                            level['title'] as String,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            level['desc'] as String,
                            style: TextStyle(
                              fontSize: 15,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle, color: Colors.white, size: 22),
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
