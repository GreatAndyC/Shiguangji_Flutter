import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 4: 身高体重选择（滚轮）
class Step04HeightWeight extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step04HeightWeight({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step04HeightWeight> createState() => _Step04HeightWeightState();
}

class _Step04HeightWeightState extends State<Step04HeightWeight> {
  bool _useMetric = true;
  late int _selectedHeight;
  late double _selectedWeight;

  @override
  void initState() {
    super.initState();
    _selectedHeight =
        widget.profile.heightCm > 0 ? widget.profile.heightCm.toInt() : 175;
    _selectedWeight =
        widget.profile.weightKg > 0 ? widget.profile.weightKg : 70.0;
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      title: '身高与体重',
      description: '我们会根据这些数据计算您的 BMI 和基础代谢率。',
      progress: 4 / 12,
      showBack: true,
      onBack: widget.onBack,
      onNext: () {
        widget.profile.heightCm =
            _useMetric ? _selectedHeight.toDouble() : _selectedHeight * 2.54;
        widget.profile.weightKg =
            _useMetric ? _selectedWeight : _selectedWeight * 0.4536;
        widget.onNext();
      },
      content: Column(
        children: [
          // 单位切换
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('英制',
                  style: TextStyle(
                    color: _useMetric
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  )),
              const SizedBox(width: 10),
              Switch(
                value: _useMetric,
                onChanged: (v) => setState(() => _useMetric = v),
                activeThumbColor: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Text('公制',
                  style: TextStyle(
                    color: _useMetric
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  )),
            ],
          ),
          const SizedBox(height: 30),

          // 滚轮选择器
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 身高
                Column(
                  children: [
                    const Text('身高', style: AppTextStyles.headline),
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 40,
                        onSelectedItemChanged: (i) {
                          setState(() {
                            _selectedHeight = _useMetric ? (100 + i) : (48 + i);
                          });
                        },
                        controller: FixedScrollController(
                          initialItem: _useMetric
                              ? (_selectedHeight - 100)
                              : (_selectedHeight ~/ 2.54 - 48),
                        ),
                        childDelegate: ListWheelChildBuilderDelegate(
                          builder: (context, index) {
                            if (_useMetric) {
                              final cm = 100 + index;
                              if (cm < 100 || cm > 220) return null;
                              return Center(child: Text('$cm cm'));
                            } else {
                              final inches = 48 + index;
                              if (inches < 48 || inches > 84) return null;
                              final ft = inches ~/ 12;
                              final inch = inches % 12;
                              return Center(child: Text("$ft′$inch″"));
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 40),
                // 体重
                Column(
                  children: [
                    const Text('体重', style: AppTextStyles.headline),
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 40,
                        onSelectedItemChanged: (i) {
                          setState(() {
                            _selectedWeight = _useMetric
                                ? (30.0 + i * 0.1)
                                : (66.0 + i * 0.2);
                            _selectedWeight = double.parse(
                                _selectedWeight.toStringAsFixed(1));
                          });
                        },
                        childDelegate: ListWheelChildBuilderDelegate(
                          builder: (context, index) {
                            if (index < 0 || index > 1200) return null;
                            final w = _useMetric
                                ? (30.0 + index * 0.1)
                                : (66.0 + index * 0.2);
                            final unit = _useMetric ? 'kg' : 'lbs';
                            return Center(
                                child: Text('${w.toStringAsFixed(1)} $unit'));
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FixedScrollController extends FixedExtentScrollController {
  FixedScrollController({super.initialItem});
}
