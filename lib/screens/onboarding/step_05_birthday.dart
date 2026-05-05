import 'package:flutter/material.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 5: 出生日期
class Step05Birthday extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step05Birthday({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step05Birthday> createState() => _Step05BirthdayState();
}

class _Step05BirthdayState extends State<Step05Birthday> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.profile.birthday ?? DateTime(2000, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '您的出生日期',
      description: '用于计算您的实际年龄，从而精准匹配代谢公式。',
      progress: 5 / 12,
      showBack: true,
      onBack: widget.onBack,
      onNext: () {
        widget.profile.birthday = _selectedDate;
        widget.onNext();
      },
      content: SizedBox(
        height: 200,
        child: DatePickerDialog(
          initialDate: _selectedDate,
          firstDate: DateTime(1930),
          lastDate: DateTime.now(),
          currentDate: _selectedDate,
        ),
      ),
    );
  }
}
