import 'package:flutter/material.dart';

import '../config/design_system.dart';

enum AddRecordTab { food, exercise, weight, water }

class AddRecordHeader extends StatelessWidget {
  final AddRecordTab currentTab;
  final VoidCallback onBack;

  const AddRecordHeader({
    super.key,
    required this.currentTab,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.xl,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                ),
              ),
              Text(
                '添加记录',
                style: AppTextStyles.title2.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final tab in AddRecordTab.values)
              Expanded(
                child: _HeaderTab(
                  title: _tabLabel(tab),
                  selected: currentTab == tab,
                ),
              ),
          ],
        ),
        Container(
          height: 0.5,
          color: AppColors.separator.withValues(alpha: 0.75),
        ),
      ],
    );
  }

  String _tabLabel(AddRecordTab tab) {
    switch (tab) {
      case AddRecordTab.food:
        return '饮食';
      case AddRecordTab.exercise:
        return '运动';
      case AddRecordTab.weight:
        return '体重';
      case AddRecordTab.water:
        return '饮水';
    }
  }
}

class AddRecordDateTimeCapsule extends StatelessWidget {
  final String dateLabel;
  final String timeLabel;
  final VoidCallback onTap;

  const AddRecordDateTimeCapsule({
    super.key,
    required this.dateLabel,
    required this.timeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(30),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.info,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: _CapsulePill(label: dateLabel),
              ),
              const SizedBox(width: AppSpacing.base),
              _CapsulePill(
                label: timeLabel,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddRecordSectionTitle extends StatelessWidget {
  final String title;

  const AddRecordSectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.headline.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _HeaderTab extends StatelessWidget {
  final String title;
  final bool selected;

  const _HeaderTab({
    required this.title,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AppTextStyles.title3.copyWith(
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 4,
            width: 84,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
        ],
      ),
    );
  }
}

class _CapsulePill extends StatelessWidget {
  final String label;
  final bool compact;

  const _CapsulePill({
    required this.label,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.xxl : AppSpacing.xxxl,
        vertical: compact ? AppSpacing.lg : AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.fill.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTextStyles.title2.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
