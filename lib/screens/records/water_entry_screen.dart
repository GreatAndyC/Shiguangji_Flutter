import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/water_entry_viewmodel.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class WaterEntryScreen extends ConsumerStatefulWidget {
  const WaterEntryScreen({super.key});

  @override
  ConsumerState<WaterEntryScreen> createState() => _WaterEntryScreenState();
}

class _WaterEntryScreenState extends ConsumerState<WaterEntryScreen> {
  static const _quickOptions = <_WaterQuickOption>[
    _WaterQuickOption(
      amount: 200,
      label: '200 ml',
      icon: Icons.local_drink_rounded,
    ),
    _WaterQuickOption(
      amount: 250,
      label: '250 ml',
      icon: Icons.emoji_food_beverage_rounded,
    ),
    _WaterQuickOption(
      amount: 350,
      label: '350 ml',
      icon: Icons.sports_bar_rounded,
    ),
    _WaterQuickOption(
      amount: 500,
      label: '500 ml',
      icon: Icons.water_drop_rounded,
    ),
  ];

  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(waterEntryViewModelProvider);
    final viewModel = ref.read(waterEntryViewModelProvider.notifier);

    ref.listen<WaterEntryViewState>(waterEntryViewModelProvider, (_, next) {
      if (next.status == WaterEntryPageStatus.success && mounted) {
        Navigator.of(context).pop(true);
      }
    });

    if (_amountController.text != state.customAmountText) {
      _amountController.text = state.customAmountText;
      _amountController.selection = TextSelection.fromPosition(
        TextPosition(offset: _amountController.text.length),
      );
    }

    final dateLabel =
        '${state.recordedAt.year}年 ${state.recordedAt.month}月 ${state.recordedAt.day}日';
    final timeLabel = TimeOfDay.fromDateTime(state.recordedAt).format(context);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Column(
          children: [
            _AddRecordHeader(
              currentTab: _AddRecordTab.water,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxxl,
                  AppSpacing.xxxl,
                  AppSpacing.xxxl,
                  AppSpacing.huge,
                ),
                children: [
                  _DateTimeCapsule(
                    dateLabel: dateLabel,
                    timeLabel: timeLabel,
                    onTap: () => pickRecordDateTime(
                      context,
                      initialValue: state.recordedAt,
                      onSelected: viewModel.updateRecordedAt,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  const _SectionTitle(title: '快速添加'),
                  const SizedBox(height: AppSpacing.xxl),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.base,
                    crossAxisSpacing: AppSpacing.xl,
                    childAspectRatio: 1.22,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _quickOptions.map((option) {
                      final selected =
                          state.selectedQuickAmount == option.amount;
                      return _QuickAmountCard(
                        option: option,
                        selected: selected,
                        onTap: () => viewModel.selectQuickAmount(option.amount),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  const _SectionTitle(title: '自定义'),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CustomAmountField(
                          controller: _amountController,
                          onChanged: viewModel.updateCustomAmount,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      _AddButton(
                        isLoading: state.status == WaterEntryPageStatus.loading,
                        onTap: state.status == WaterEntryPageStatus.loading
                            ? null
                            : viewModel.save,
                      ),
                    ],
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    AppInlineErrorBanner(message: state.errorMessage!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AddRecordTab { food, exercise, weight, water }

class _AddRecordHeader extends StatelessWidget {
  final _AddRecordTab currentTab;
  final VoidCallback onBack;

  const _AddRecordHeader({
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
            AppSpacing.xxl,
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
                    size: AppSpacing.xxxl,
                  ),
                ),
              ),
              Text(
                '添加记录',
                style: AppTextStyles.title2.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final tab in _AddRecordTab.values)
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

  String _tabLabel(_AddRecordTab tab) {
    switch (tab) {
      case _AddRecordTab.food:
        return '饮食';
      case _AddRecordTab.exercise:
        return '运动';
      case _AddRecordTab.weight:
        return '体重';
      case _AddRecordTab.water:
        return '饮水';
    }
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
      padding: const EdgeInsets.only(
        top: AppSpacing.base,
        bottom: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AppTextStyles.title2.copyWith(
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: AppSpacing.sm,
            width: 96,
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

class _DateTimeCapsule extends StatelessWidget {
  final String dateLabel;
  final String timeLabel;
  final VoidCallback onTap;

  const _DateTimeCapsule({
    required this.dateLabel,
    required this.timeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.info,
                  size: AppSpacing.xxxl,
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
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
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

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.title3.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _QuickAmountCard extends StatelessWidget {
  final _WaterQuickOption option;
  final bool selected;
  final VoidCallback onTap;

  const _QuickAmountCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: selected
                ? Border.all(
                    color: AppColors.info.withValues(alpha: 0.3),
                    width: 1.5,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  option.icon,
                  color: AppColors.info,
                  size: 36,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                option.label,
                style: AppTextStyles.title1.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomAmountField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _CustomAmountField({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('water_custom_amount_field'),
      controller: controller,
      keyboardType: TextInputType.number,
      onChanged: onChanged,
      style: AppTextStyles.largeTitle.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: '输入数量...',
        hintStyle: AppTextStyles.largeTitle.copyWith(
          color: AppColors.separator,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          borderSide: const BorderSide(
            color: AppColors.info,
            width: 1.2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.xxl,
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onTap;

  const _AddButton({
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 110,
      child: FilledButton(
        key: const Key('water_add_button'),
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.fill,
          foregroundColor: AppColors.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          padding: EdgeInsets.zero,
        ),
        child: isLoading
            ? const SizedBox(
                width: AppSpacing.xl,
                height: AppSpacing.xl,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.cardBg,
                ),
              )
            : const Icon(
                Icons.add_rounded,
                color: AppColors.cardBg,
                size: 44,
              ),
      ),
    );
  }
}

class _WaterQuickOption {
  final int amount;
  final String label;
  final IconData icon;

  const _WaterQuickOption({
    required this.amount,
    required this.label,
    required this.icon,
  });
}
