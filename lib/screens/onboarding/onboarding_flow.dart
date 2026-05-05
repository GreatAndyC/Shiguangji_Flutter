import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import '../../services/local_db.dart';
import 'step_01_welcome.dart';
import 'step_02_gender.dart';
import 'step_03_activity.dart';
import 'step_04_height_weight.dart';
import 'step_05_birthday.dart';
import 'step_06_goal.dart';
import 'step_07_target_weight.dart';
import 'step_08_result.dart';
import 'step_09_speed.dart';
import 'step_10_notification.dart';
import 'step_11_complete.dart';
import 'step_12_generating.dart';
import 'step_13_plan_summary.dart';

/// Onboarding 流程控制器（13 步）
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _currentStep = 1;
  late UserProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = LocalDbService.getUserProfile() ?? UserProfile();
  }

  void _nextStep() {
    setState(() => _currentStep++);
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    }
  }

  void _completeOnboarding() {
    _profile.hasCompletedOnboarding = true;
    LocalDbService.saveUserProfile(_profile);
    // 返回主页面
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SizedBox()), // 占位，实际由 app.dart 处理
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
          child: child,
        );
      },
      child: _buildStep(),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 1:
        return Step01Welcome(
          key: const ValueKey(1),
          onNext: _nextStep,
          onSkip: _completeOnboarding,
        );
      case 2:
        return Step02Gender(
          key: const ValueKey(2),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 3:
        return Step03Activity(
          key: const ValueKey(3),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 4:
        return Step04HeightWeight(
          key: const ValueKey(4),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 5:
        return Step05Birthday(
          key: const ValueKey(5),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 6:
        return Step06Goal(
          key: const ValueKey(6),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 7:
        return Step07TargetWeight(
          key: const ValueKey(7),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 8:
        return Step08Result(
          key: const ValueKey(8),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 9:
        return Step09Speed(
          key: const ValueKey(9),
          profile: _profile,
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 10:
        return Step10Notification(
          key: const ValueKey(10),
          onNext: _nextStep,
          onBack: _prevStep,
        );
      case 11:
        return Step11Complete(
          key: const ValueKey(11),
          onNext: _nextStep,
        );
      case 12:
        return Step12Generating(
          key: const ValueKey(12),
          profile: _profile,
          onNext: _nextStep,
        );
      case 13:
        return Step13PlanSummary(
          key: const ValueKey(13),
          profile: _profile,
          onFinish: _completeOnboarding,
          onBack: _prevStep,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
