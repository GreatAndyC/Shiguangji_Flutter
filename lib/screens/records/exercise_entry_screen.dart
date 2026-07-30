import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/exercise_entry_viewmodel.dart';
import '../../widgets/add_record_layout.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class ExerciseEntryScreen extends ConsumerStatefulWidget {
  const ExerciseEntryScreen({super.key});

  @override
  ConsumerState<ExerciseEntryScreen> createState() =>
      _ExerciseEntryScreenState();
}

class _ExerciseEntryScreenState extends ConsumerState<ExerciseEntryScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _durationController;
  late final TextEditingController _caloriesController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _durationController = TextEditingController();
    _caloriesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exerciseEntryViewModelProvider);
    final viewModel = ref.read(exerciseEntryViewModelProvider.notifier);

    ref.listen<ExerciseEntryViewState>(
      exerciseEntryViewModelProvider,
      (_, next) {
        if (next.status == ExerciseEntryPageStatus.success && mounted) {
          Navigator.of(context).pop(true);
        }
      },
    );

    _syncController(_nameController, state.name);
    _syncController(_durationController, state.durationMinutesText);
    _syncController(_caloriesController, state.caloriesText);

    final dateLabel =
        '${state.recordedAt.year}年 ${state.recordedAt.month}月 ${state.recordedAt.day}日';
    final timeLabel = TimeOfDay.fromDateTime(state.recordedAt).format(context);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Column(
          children: [
            AddRecordHeader(
              currentTab: AddRecordTab.exercise,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxxl,
                  AppSpacing.xl,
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
                  const AddRecordSectionTitle(title: '运动内容'),
                  const SizedBox(height: AppSpacing.base),
                  _PrimaryInputCard(
                    controller: _nameController,
                    onChanged: viewModel.updateName,
                    hintText: '输入运动名称',
                    leadingIcon: Icons.directions_run_rounded,
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricInputCard(
                          title: '时长',
                          suffix: '分钟',
                          controller: _durationController,
                          onChanged: viewModel.updateDuration,
                          icon: Icons.timer_outlined,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Expanded(
                        child: _MetricInputCard(
                          title: '消耗',
                          suffix: 'kcal',
                          controller: _caloriesController,
                          onChanged: viewModel.updateCalories,
                          icon: Icons.local_fire_department_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  const AddRecordSectionTitle(title: '快捷建议'),
                  const SizedBox(height: AppSpacing.base),
                  Wrap(
                    spacing: AppSpacing.base,
                    runSpacing: AppSpacing.base,
                    children: const [
                      _SuggestionChip(label: '慢跑 30 分钟'),
                      _SuggestionChip(label: '快走 45 分钟'),
                      _SuggestionChip(label: '骑行 40 分钟'),
                      _SuggestionChip(label: '力量训练 60 分钟'),
                    ],
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    AppInlineErrorBanner(message: state.errorMessage!),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxxl,
                AppSpacing.base,
                AppSpacing.xxxl,
                AppSpacing.xxl,
              ),
              child: _SaveExerciseButton(
                isLoading: state.status == ExerciseEntryPageStatus.loading,
                onTap: state.status == ExerciseEntryPageStatus.loading
                    ? null
                    : viewModel.save,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.text = value;
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );
    }
  }
}

class _PrimaryInputCard extends StatelessWidget {
  static const double _iconShellSize =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.stackXs;
  static const double _iconSize =
      AppSpacing.xxl + AppSpacing.base - AppSpacing.stackXs;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final IconData leadingIcon;

  const _PrimaryInputCard({
    required this.controller,
    required this.onChanged,
    required this.hintText,
    required this.leadingIcon,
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
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: _iconShellSize,
            height: _iconShellSize,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              leadingIcon,
              color: AppColors.success,
              size: _iconSize,
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTextStyles.title3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.title3.copyWith(
                  color: AppColors.separator,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricInputCard extends StatelessWidget {
  static const double _iconShellSize =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final String title;
  final String suffix;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final IconData icon;

  const _MetricInputCard({
    required this.title,
    required this.suffix,
    required this.controller,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: _iconShellSize,
                height: _iconShellSize,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.success,
                  size: 22,
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            title,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: AppTextStyles.title1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.0,
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: AppTextStyles.title1.copyWith(
                      color: AppColors.separator,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -1.0,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.stackXs),
                child: Text(
                  suffix,
                  style: AppTextStyles.title2.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;

  const _SuggestionChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.subheadline.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SaveExerciseButton extends StatelessWidget {
  static const double _buttonHeight =
      AppSpacing.huge * 2 + AppSpacing.sm + AppSpacing.stackXs;

  final bool isLoading;
  final VoidCallback? onTap;

  const _SaveExerciseButton({
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.success, AppColors.primaryDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: AppColors.cardBg,
          minimumSize: const Size.fromHeight(_buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: AppSpacing.xxl,
                height: AppSpacing.xxl,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.cardBg,
                ),
              )
            : Text(
                '保存记录',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.cardBg,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
