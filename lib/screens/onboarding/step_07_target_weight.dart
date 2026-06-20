import 'package:flutter/material.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import 'onboarding_layout.dart';

/// Step 7: 目标体重
class Step07TargetWeight extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step07TargetWeight({
    super.key,
    required this.profile,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step07TargetWeight> createState() => _Step07TargetWeightState();
}

class _Step07TargetWeightState extends State<Step07TargetWeight> {
  static const double _minWeight = 30.0;
  static const double _maxWeight = 150.0;
  static const double _pickerItemExtent = AppSpacing.huge + AppSpacing.stackMd;
  static const int _pickerVisibleItemCount = 5;

  late final FixedExtentScrollController _wholeController;
  late final FixedExtentScrollController _decimalController;
  late double _targetWeight;
  late int _wholeIndex;
  late int _decimalIndex;

  @override
  void initState() {
    super.initState();
    _targetWeight = widget.profile.targetWeightKg > 0
        ? widget.profile.targetWeightKg
        : (widget.profile.weightKg > 0 ? widget.profile.weightKg : 70.0);
    _syncIndexesFromWeight(_targetWeight);
    _wholeController = FixedExtentScrollController(initialItem: _wholeIndex);
    _decimalController =
        FixedExtentScrollController(initialItem: _decimalIndex);
  }

  @override
  void dispose() {
    _wholeController.dispose();
    _decimalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = _targetWeight - widget.profile.weightKg;
    String diffText;
    Color diffColor;
    if (diff > 0.1) {
      diffText = '计划增重 ${diff.toStringAsFixed(1)} kg';
      diffColor = AppColors.info;
    } else if (diff < -0.1) {
      diffText = '计划减重 ${diff.abs().toStringAsFixed(1)} kg';
      diffColor = AppColors.success;
    } else {
      diffText = '维持当前体重';
      diffColor = AppColors.primary;
    }

    return OnboardingLayout(
      title: '目标体重',
      description: '设定一个合理的目标，我们将据此为您推荐每日热量。',
      progress: 7 / 12,
      showBack: true,
      onBack: widget.onBack,
      onNext: () {
        widget.profile.targetWeightKg = _targetWeight;
        widget.onNext();
      },
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _formatWeight(_targetWeight),
            style: AppTextStyles.title1.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _WeightWheelShell(
            wholeController: _wholeController,
            decimalController: _decimalController,
            wholeIndex: _wholeIndex,
            decimalIndex: _decimalIndex,
            onWholeChanged: _handleWholeChanged,
            onDecimalChanged: _handleDecimalChanged,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            diffText,
            style: AppTextStyles.headline.copyWith(
              color: diffColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          GestureDetector(
            onTap: _resetToCurrentWeight,
            child: Text(
              '维持当前体重',
              style: AppTextStyles.headline.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleWholeChanged(int index) {
    setState(() {
      _wholeIndex = index;
      _targetWeight = _buildWeightFromIndexes();
    });
  }

  void _handleDecimalChanged(int index) {
    setState(() {
      _decimalIndex = index;
      _targetWeight = _buildWeightFromIndexes();
    });
  }

  void _resetToCurrentWeight() {
    setState(() {
      _targetWeight =
          widget.profile.weightKg > 0 ? widget.profile.weightKg : 70.0;
      _syncIndexesFromWeight(_targetWeight);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _wholeController.jumpToItem(_wholeIndex);
      _decimalController.jumpToItem(_decimalIndex);
    });
  }

  void _syncIndexesFromWeight(double weight) {
    final clamped = weight.clamp(_minWeight, _maxWeight);
    final whole = clamped.floor().clamp(_minWeight.toInt(), _maxWeight.toInt());
    final decimal = ((clamped - whole) * 10).round().clamp(0, 9);
    _wholeIndex = whole - _minWeight.toInt();
    _decimalIndex = decimal;
  }

  double _buildWeightFromIndexes() {
    final whole = _minWeight.toInt() + _wholeIndex;
    final weight = whole + (_decimalIndex / 10.0);
    return double.parse(
        weight.clamp(_minWeight, _maxWeight).toStringAsFixed(1));
  }

  String _formatWeight(double value) {
    return '${value.toStringAsFixed(1)} kg';
  }
}

class _WeightWheelShell extends StatelessWidget {
  final FixedExtentScrollController wholeController;
  final FixedExtentScrollController decimalController;
  final int wholeIndex;
  final int decimalIndex;
  final ValueChanged<int> onWholeChanged;
  final ValueChanged<int> onDecimalChanged;

  const _WeightWheelShell({
    required this.wholeController,
    required this.decimalController,
    required this.wholeIndex,
    required this.decimalIndex,
    required this.onWholeChanged,
    required this.onDecimalChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        boxShadow: AppShadows.card,
      ),
      child: SizedBox(
        height: _Step07TargetWeightState._pickerItemExtent *
            _Step07TargetWeightState._pickerVisibleItemCount,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: _WheelColumn(
                    controller: wholeController,
                    itemExtent: _Step07TargetWeightState._pickerItemExtent,
                    selectedIndex: wholeIndex,
                    onSelectedItemChanged: onWholeChanged,
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: (_Step07TargetWeightState._maxWeight -
                                  _Step07TargetWeightState._minWeight)
                              .toInt() +
                          1,
                      builder: (context, index) {
                        final whole =
                            _Step07TargetWeightState._minWeight.toInt() + index;
                        return Center(
                          child: Text(
                            '$whole',
                            style: AppTextStyles.title2.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.huge * 2 + 22),
                  child: Text(
                    '.',
                    style: AppTextStyles.largeTitle.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: _WheelColumn(
                    controller: decimalController,
                    itemExtent: _Step07TargetWeightState._pickerItemExtent,
                    selectedIndex: decimalIndex,
                    onSelectedItemChanged: onDecimalChanged,
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 10,
                      builder: (context, index) {
                        return Center(
                          child: Text(
                            '$index',
                            style: AppTextStyles.title2.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.huge * 2 + 22),
                  child: Text(
                    'kg',
                    style: AppTextStyles.title3.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            IgnorePointer(
              child: Container(
                height: _Step07TargetWeightState._pickerItemExtent,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl + AppSpacing.stackXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.fill.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WheelColumn extends StatelessWidget {
  final FixedExtentScrollController controller;
  final double itemExtent;
  final int selectedIndex;
  final ValueChanged<int> onSelectedItemChanged;
  final ListWheelChildDelegate childDelegate;

  const _WheelColumn({
    required this.controller,
    required this.itemExtent,
    required this.selectedIndex,
    required this.onSelectedItemChanged,
    required this.childDelegate,
  });

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: itemExtent,
      physics: const FixedExtentScrollPhysics(),
      useMagnifier: true,
      magnification: 1.08,
      diameterRatio: 1.5,
      squeeze: 1.02,
      overAndUnderCenterOpacity: 0.28,
      onSelectedItemChanged: onSelectedItemChanged,
      childDelegate: childDelegate,
    );
  }
}
