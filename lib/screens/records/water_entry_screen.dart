import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/water_entry_viewmodel.dart';
import '../../widgets/add_record_layout.dart';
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
            AddRecordHeader(
              currentTab: AddRecordTab.water,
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
                  AddRecordDateTimeCapsule(
                    dateLabel: dateLabel,
                    timeLabel: timeLabel,
                    onTap: () => pickRecordDateTime(
                      context,
                      initialValue: state.recordedAt,
                      onSelected: viewModel.updateRecordedAt,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  const AddRecordSectionTitle(title: '快速添加'),
                  const SizedBox(height: AppSpacing.xxl),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.base,
                    crossAxisSpacing: AppSpacing.base,
                    childAspectRatio: 1.08,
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
                  const AddRecordSectionTitle(title: '自定义'),
                  const SizedBox(height: AppSpacing.base),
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

class _QuickAmountCard extends StatelessWidget {
  static const double _iconShellSize =
      AppSpacing.huge * 2 + AppSpacing.xl - AppSpacing.stackXs;
  static const double _iconSize = AppSpacing.huge + AppSpacing.stackXs;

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
            color: AppColors.background.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: AppShadows.card,
            border: selected
                ? Border.all(
                    color: AppColors.info.withValues(alpha: 0.3),
                    width: 1.2,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: _iconShellSize,
                height: _iconShellSize,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  option.icon,
                  color: AppColors.info,
                  size: _iconSize,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                option.label,
                style: AppTextStyles.title2.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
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
      style: AppTextStyles.title2.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: '输入数量...',
        hintStyle: AppTextStyles.title2.copyWith(
          color: AppColors.separator,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: AppColors.background.withValues(alpha: 0.8),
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
          horizontal: AppSpacing.xxxl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  static const double _buttonSize =
      AppSpacing.huge * 2 + AppSpacing.xl + AppSpacing.lg;
  static const double _iconSize = AppSpacing.huge + AppSpacing.stackXs;

  final bool isLoading;
  final VoidCallback? onTap;

  const _AddButton({
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _buttonSize,
      height: _buttonSize,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('water_add_button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: isLoading
                ? const Center(
                    child: SizedBox(
                      width: AppSpacing.xl,
                      height: AppSpacing.xl,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.cardBg,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.add_rounded,
                    color: AppColors.cardBg,
                    size: _iconSize,
                  ),
          ),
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
