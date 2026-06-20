import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../config/design_system.dart';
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
  static const double _pickerItemExtent = AppSpacing.huge + AppSpacing.stackMd;
  static const int _pickerVisibleItemCount = 5;
  late DateTime _selectedDate;
  late final FixedExtentScrollController _yearController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _dayController;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.profile.birthday ?? DateTime(2000, 1, 1);
    _yearController = FixedExtentScrollController(
      initialItem: _selectedDate.year - _minYear,
    );
    _monthController = FixedExtentScrollController(
      initialItem: _selectedDate.month - 1,
    );
    _dayController = FixedExtentScrollController(
      initialItem: _selectedDate.day - 1,
    );
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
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
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BirthdayPickerShell(
            yearController: _yearController,
            monthController: _monthController,
            dayController: _dayController,
            selectedDate: _selectedDate,
            onYearChanged: _handleYearChanged,
            onMonthChanged: _handleMonthChanged,
            onDayChanged: _handleDayChanged,
          ),
        ],
      ),
    );
  }

  void _handleYearChanged(int index) {
    final year = _minYear + index;
    _updateSelectedDate(
      year: year,
      month: _selectedDate.month,
      day: _selectedDate.day,
      source: _DateChangeSource.year,
    );
  }

  void _handleMonthChanged(int index) {
    final month = index + 1;
    _updateSelectedDate(
      year: _selectedDate.year,
      month: month,
      day: _selectedDate.day,
      source: _DateChangeSource.month,
    );
  }

  void _handleDayChanged(int index) {
    _updateSelectedDate(
      year: _selectedDate.year,
      month: _selectedDate.month,
      day: index + 1,
      source: _DateChangeSource.day,
    );
  }

  void _updateSelectedDate({
    required int year,
    required int month,
    required int day,
    required _DateChangeSource source,
  }) {
    final maxDay = _daysInMonth(year, month);
    final nextDay = day.clamp(1, maxDay);
    final nextDate = DateTime(year, month, nextDay);

    setState(() {
      _selectedDate = nextDate;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (source != _DateChangeSource.year) {
        _yearController.jumpToItem(year - _minYear);
      }
      if (source != _DateChangeSource.month) {
        _monthController.jumpToItem(month - 1);
      }
      _dayController.jumpToItem(nextDay - 1);
    });
  }

  static const int _minYear = 1930;
  static const int _maxYear = 2026;

  int _daysInMonth(int year, int month) {
    if (month == 12) {
      return DateTime(year + 1, 1, 0).day;
    }
    return DateTime(year, month + 1, 0).day;
  }
}

class _BirthdayPickerShell extends StatelessWidget {
  final FixedExtentScrollController yearController;
  final FixedExtentScrollController monthController;
  final FixedExtentScrollController dayController;
  final DateTime selectedDate;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onDayChanged;

  const _BirthdayPickerShell({
    required this.yearController,
    required this.monthController,
    required this.dayController,
    required this.selectedDate,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onDayChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                '${selectedDate.year}年',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${selectedDate.month.toString().padLeft(2, '0')}月',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${selectedDate.day.toString().padLeft(2, '0')}日',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            height: _Step05BirthdayState._pickerItemExtent *
                _Step05BirthdayState._pickerVisibleItemCount,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: _WheelColumn(
                          controller: yearController,
                          itemExtent: _Step05BirthdayState._pickerItemExtent,
                          onSelectedItemChanged: onYearChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _Step05BirthdayState._maxYear -
                                _Step05BirthdayState._minYear +
                                1,
                            builder: (context, index) {
                              final year =
                                  _Step05BirthdayState._minYear + index;
                              return Center(
                                child: Text(
                                  '$year年',
                                  style: AppTextStyles.title3.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: _WheelColumn(
                          controller: monthController,
                          itemExtent: _Step05BirthdayState._pickerItemExtent,
                          onSelectedItemChanged: onMonthChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 12,
                            builder: (context, index) {
                              final month = index + 1;
                              return Center(
                                child: Text(
                                  '${month.toString().padLeft(2, '0')}月',
                                  style: AppTextStyles.title3.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: _WheelColumn(
                          controller: dayController,
                          itemExtent: _Step05BirthdayState._pickerItemExtent,
                          onSelectedItemChanged: onDayChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 31,
                            builder: (context, index) {
                              final day = index + 1;
                              return Center(
                                child: Text(
                                  '${day.toString().padLeft(2, '0')}日',
                                  style: AppTextStyles.title3.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IgnorePointer(
                  child: Container(
                    height: _Step05BirthdayState._pickerItemExtent,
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
        ],
      ),
    );
  }
}

class _WheelColumn extends StatelessWidget {
  final FixedExtentScrollController controller;
  final double itemExtent;
  final ValueChanged<int> onSelectedItemChanged;
  final ListWheelChildDelegate childDelegate;

  const _WheelColumn({
    required this.controller,
    required this.itemExtent,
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
      magnification: 1.06,
      diameterRatio: 1.55,
      squeeze: 1.02,
      overAndUnderCenterOpacity: 0.28,
      onSelectedItemChanged: onSelectedItemChanged,
      childDelegate: childDelegate,
    );
  }
}

enum _DateChangeSource { year, month, day }
