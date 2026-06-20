import 'package:flutter/cupertino.dart';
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
  static const double _metricHeightMin = 100;
  static const double _metricHeightMax = 220;
  static const double _metricWeightMin = 30.0;
  static const double _metricWeightMax = 150.0;
  static const double _imperialHeightMin = 48;
  static const double _imperialHeightMax = 84;
  static const double _imperialWeightMin = 66.0;
  static const double _imperialWeightMax = 330.0;
  static const double _pickerItemExtent = AppSpacing.huge + AppSpacing.xl;
  static const int _pickerVisibleItemCount = 5;

  WeightUnitSystem _unitSystem = WeightUnitSystem.metric;
  late final FixedExtentScrollController _heightController;
  late final FixedExtentScrollController _weightController;
  late int _selectedHeightIndex;
  late int _selectedWeightIndex;
  late double _selectedHeightValue;
  late double _selectedWeightValue;

  @override
  void initState() {
    super.initState();
    final initialHeightCm =
        widget.profile.heightCm > 0 ? widget.profile.heightCm : 175.0;
    final initialWeightKg =
        widget.profile.weightKg > 0 ? widget.profile.weightKg : 70.0;
    _selectedHeightValue = initialHeightCm;
    _selectedWeightValue = initialWeightKg;
    _selectedHeightIndex = (initialHeightCm - _metricHeightMin)
        .round()
        .clamp(0, _metricHeightCount - 1);
    _selectedWeightIndex = ((initialWeightKg - _metricWeightMin) / 0.1)
        .round()
        .clamp(0, _metricWeightCount - 1);
    _heightController = FixedExtentScrollController(
      initialItem: _selectedHeightIndex,
    );
    _weightController = FixedExtentScrollController(
      initialItem: _selectedWeightIndex,
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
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
        widget.profile.heightCm = _unitSystem == WeightUnitSystem.metric
            ? _selectedHeightValue
            : _selectedHeightValue * 2.54;
        widget.profile.weightKg = _unitSystem == WeightUnitSystem.metric
            ? _selectedWeightValue
            : _selectedWeightValue * 0.45359237;
        widget.onNext();
      },
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                _UnitToggle(
                  unitSystem: _unitSystem,
                  onChanged: _handleUnitChanged,
                ),
                const SizedBox(
                  height: AppSpacing.huge + AppSpacing.stackSm,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PickerColumn(
                        title: '身高',
                        controller: _heightController,
                        itemExtent: _pickerItemExtent,
                        visibleItemCount: _pickerVisibleItemCount,
                        itemCount: _heightItemCount,
                        selectedIndex: _selectedHeightIndex,
                        onSelected: _handleHeightChanged,
                        itemBuilder: _buildHeightItem,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      child: _PickerColumn(
                        title: '体重',
                        controller: _weightController,
                        itemExtent: _pickerItemExtent,
                        visibleItemCount: _pickerVisibleItemCount,
                        itemCount: _weightItemCount,
                        selectedIndex: _selectedWeightIndex,
                        onSelected: _handleWeightChanged,
                        itemBuilder: _buildWeightItem,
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

  void _handleUnitChanged(WeightUnitSystem value) {
    if (_unitSystem == value) return;

    final nextHeight = value == WeightUnitSystem.metric
        ? _selectedHeightValue * 2.54
        : _selectedHeightValue / 2.54;
    final nextWeight = value == WeightUnitSystem.metric
        ? _selectedWeightValue * 0.45359237
        : _selectedWeightValue / 0.45359237;

    setState(() {
      _unitSystem = value;
      _selectedHeightValue = value == WeightUnitSystem.metric
          ? _clamp(nextHeight, _metricHeightMin, _metricHeightMax)
          : _clamp(nextHeight, _imperialHeightMin, _imperialHeightMax);
      _selectedWeightValue = value == WeightUnitSystem.metric
          ? _clamp(nextWeight, _metricWeightMin, _metricWeightMax)
          : _clamp(nextWeight, _imperialWeightMin, _imperialWeightMax);

      _selectedHeightIndex = _heightIndexFromValue(_selectedHeightValue);
      _selectedWeightIndex = _weightIndexFromValue(_selectedWeightValue);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _heightController.jumpToItem(_selectedHeightIndex);
      _weightController.jumpToItem(_selectedWeightIndex);
    });
  }

  void _handleHeightChanged(int index) {
    setState(() {
      _selectedHeightIndex = index;
      _selectedHeightValue = _heightValueFromIndex(index);
    });
  }

  void _handleWeightChanged(int index) {
    setState(() {
      _selectedWeightIndex = index;
      _selectedWeightValue = _weightValueFromIndex(index);
    });
  }

  Widget _buildHeightItem(BuildContext context, int index) {
    final value = _heightValueFromIndex(index);
    final label = _unitSystem == WeightUnitSystem.metric
        ? '${value.toInt()} cm'
        : _formatFeetInches(value);
    return _PickerItem(
      label: label,
      selected: index == _selectedHeightIndex,
    );
  }

  Widget _buildWeightItem(BuildContext context, int index) {
    final value = _weightValueFromIndex(index);
    final label = _unitSystem == WeightUnitSystem.metric
        ? '${value.toStringAsFixed(1)} kg'
        : '${value.toStringAsFixed(1)} lbs';
    return _PickerItem(
      label: label,
      selected: index == _selectedWeightIndex,
    );
  }

  int get _heightItemCount => _unitSystem == WeightUnitSystem.metric
      ? _metricHeightCount
      : _imperialHeightCount;

  int get _weightItemCount => _unitSystem == WeightUnitSystem.metric
      ? _metricWeightCount
      : _imperialWeightCount;

  static int get _metricHeightCount =>
      (_metricHeightMax - _metricHeightMin).round() + 1;
  static int get _imperialHeightCount =>
      (_imperialHeightMax - _imperialHeightMin).round() + 1;
  static int get _metricWeightCount =>
      ((_metricWeightMax - _metricWeightMin) / 0.1).round() + 1;
  static int get _imperialWeightCount =>
      ((_imperialWeightMax - _imperialWeightMin) / 0.1).round() + 1;

  double _heightValueFromIndex(int index) {
    if (_unitSystem == WeightUnitSystem.metric) {
      return _clamp(
        _metricHeightMin + index,
        _metricHeightMin,
        _metricHeightMax,
      );
    }
    return _clamp(
      _imperialHeightMin + index,
      _imperialHeightMin,
      _imperialHeightMax,
    );
  }

  double _weightValueFromIndex(int index) {
    if (_unitSystem == WeightUnitSystem.metric) {
      return _roundToOneDecimal(
        _clamp(
          _metricWeightMin + index * 0.1,
          _metricWeightMin,
          _metricWeightMax,
        ),
      );
    }
    return _roundToOneDecimal(
      _clamp(
        _imperialWeightMin + index * 0.1,
        _imperialWeightMin,
        _imperialWeightMax,
      ),
    );
  }

  int _heightIndexFromValue(double value) {
    if (_unitSystem == WeightUnitSystem.metric) {
      return (value - _metricHeightMin)
          .round()
          .clamp(0, _metricHeightCount - 1);
    }
    return (value - _imperialHeightMin)
        .round()
        .clamp(0, _imperialHeightCount - 1);
  }

  int _weightIndexFromValue(double value) {
    if (_unitSystem == WeightUnitSystem.metric) {
      return ((value - _metricWeightMin) / 0.1)
          .round()
          .clamp(0, _metricWeightCount - 1);
    }
    return ((value - _imperialWeightMin) / 0.1)
        .round()
        .clamp(0, _imperialWeightCount - 1);
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }

  double _roundToOneDecimal(double value) {
    return double.parse(value.toStringAsFixed(1));
  }

  String _formatFeetInches(double inches) {
    final rounded = inches.round();
    final feet = rounded ~/ 12;
    final remain = rounded % 12;
    return '$feet′$remain″';
  }
}

enum WeightUnitSystem { metric, imperial }

class _UnitToggle extends StatelessWidget {
  final WeightUnitSystem unitSystem;
  final ValueChanged<WeightUnitSystem> onChanged;

  const _UnitToggle({
    required this.unitSystem,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '英制',
          style: AppTextStyles.title3.copyWith(
            color: unitSystem == WeightUnitSystem.imperial
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        CupertinoSwitch(
          value: unitSystem == WeightUnitSystem.metric,
          onChanged: (value) {
            onChanged(
              value ? WeightUnitSystem.metric : WeightUnitSystem.imperial,
            );
          },
          activeTrackColor: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.base),
        Text(
          '公制',
          style: AppTextStyles.title3.copyWith(
            color: unitSystem == WeightUnitSystem.metric
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PickerColumn extends StatelessWidget {
  final String title;
  final FixedExtentScrollController controller;
  final double itemExtent;
  final int visibleItemCount;
  final int itemCount;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget Function(BuildContext context, int index) itemBuilder;

  const _PickerColumn({
    required this.title,
    required this.controller,
    required this.itemExtent,
    required this.visibleItemCount,
    required this.itemCount,
    required this.selectedIndex,
    required this.onSelected,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: AppTextStyles.title3.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.huge),
        SizedBox(
          height: itemExtent * visibleItemCount,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Container(
                  height: itemExtent,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl + AppSpacing.stackXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.fill.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                ),
              ),
              NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification ||
                      notification is UserScrollNotification) {
                    final index = (controller.selectedItem % itemCount).clamp(
                      0,
                      itemCount - 1,
                    );
                    if (index != selectedIndex) {
                      onSelected(index);
                    }
                  }
                  return false;
                },
                child: ListWheelScrollView.useDelegate(
                  controller: controller,
                  itemExtent: itemExtent,
                  physics: const FixedExtentScrollPhysics(),
                  useMagnifier: true,
                  magnification: 1.08,
                  squeeze: 1.02,
                  diameterRatio: 1.4,
                  overAndUnderCenterOpacity: 0.25,
                  onSelectedItemChanged: onSelected,
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: itemBuilder,
                    childCount: itemCount,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PickerItem extends StatelessWidget {
  final String label;
  final bool selected;

  const _PickerItem({
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = selected
        ? AppTextStyles.title1.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w400,
            height: 1,
          )
        : AppTextStyles.title2.copyWith(
            color: AppColors.textSecondary.withValues(alpha: 0.35),
            fontWeight: FontWeight.w400,
            height: 1,
          );

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.fill.withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Text(
          label,
          style: baseStyle,
        ),
      ),
    );
  }
}
