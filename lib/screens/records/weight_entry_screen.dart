import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/weight_entry_viewmodel.dart';
import '../../widgets/add_record_layout.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class WeightEntryScreen extends ConsumerStatefulWidget {
  const WeightEntryScreen({super.key});

  @override
  ConsumerState<WeightEntryScreen> createState() => _WeightEntryScreenState();
}

class _WeightEntryScreenState extends ConsumerState<WeightEntryScreen> {
  static const double _weightValueFontSize =
      AppSpacing.huge * 2 + AppSpacing.xl;
  static const double _weightUnitFontSize =
      AppSpacing.huge - AppSpacing.stackSm;
  static const double _weightUnitBottomPadding =
      AppSpacing.xxl + AppSpacing.stackXs;

  late final TextEditingController _weightController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(weightEntryViewModelProvider);
    final viewModel = ref.read(weightEntryViewModelProvider.notifier);

    ref.listen<WeightEntryViewState>(weightEntryViewModelProvider, (_, next) {
      if (next.status == WeightEntryPageStatus.success && mounted) {
        Navigator.of(context).pop(true);
      }
    });

    _syncController(_weightController, state.weightText);
    _syncController(_noteController, state.note);

    final weightValue = (double.tryParse(state.weightText.trim()) ?? 65.0)
        .clamp(_WeightScale.min, _WeightScale.max);
    final dateLabel =
        '${state.recordedAt.year}年 ${state.recordedAt.month}月 ${state.recordedAt.day}日';
    final timeLabel = TimeOfDay.fromDateTime(state.recordedAt).format(context);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Column(
          children: [
            AddRecordHeader(
              currentTab: AddRecordTab.weight,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxxl,
                  AppSpacing.xxxl,
                  AppSpacing.xxxl,
                  AppSpacing.xl,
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
                  Text(
                    '当前体重',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title3.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        weightValue.toStringAsFixed(1),
                        style: AppTextStyles.largeTitle.copyWith(
                          fontSize: _weightValueFontSize,
                          height: 0.92,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -2.1,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: _weightUnitBottomPadding,
                        ),
                        child: Text(
                          'kg',
                          style: AppTextStyles.largeTitle.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            fontSize: _weightUnitFontSize,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Row(
                    children: [
                      _RoundActionButton(
                        icon: Icons.remove_rounded,
                        onTap: viewModel.decreaseWeight,
                      ),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(
                        child: Column(
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: AppColors.primaryLight,
                                inactiveTrackColor: AppColors.warmTint,
                                trackHeight: 8,
                                thumbColor: AppColors.primary,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 22,
                                ),
                                overlayShape: SliderComponentShape.noOverlay,
                              ),
                              child: Slider(
                                value: weightValue,
                                min: _WeightScale.min,
                                max: _WeightScale.max,
                                onChanged: viewModel.updateWeightFromSlider,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.huge),
                            const _ScaleHint(),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxl),
                      _RoundActionButton(
                        icon: Icons.add_rounded,
                        onTap: viewModel.increaseWeight,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  const AddRecordSectionTitle(title: '备注'),
                  const SizedBox(height: AppSpacing.base),
                  TextField(
                    controller: _noteController,
                    onChanged: viewModel.updateNote,
                    maxLines: 2,
                    style: AppTextStyles.title3.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: '记录当下的状态...',
                      hintStyle: AppTextStyles.title3.copyWith(
                        color: AppColors.separator,
                        fontWeight: FontWeight.w400,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl,
                        vertical: AppSpacing.xxl,
                      ),
                    ),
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
              child: _SaveButton(
                isLoading: state.status == WeightEntryPageStatus.loading,
                onTap: state.status == WeightEntryPageStatus.loading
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

class _RoundActionButton extends StatelessWidget {
  static const double _buttonSize =
      AppSpacing.huge * 2 + AppSpacing.xl + AppSpacing.base;
  static const double _iconSize =
      AppSpacing.huge + AppSpacing.base - AppSpacing.stackXs;

  final IconData icon;
  final VoidCallback onTap;

  const _RoundActionButton({
    required this.icon,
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
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.85),
              shape: BoxShape.circle,
              boxShadow: AppShadows.card,
            ),
            child: Icon(
              icon,
              size: _iconSize,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScaleHint extends StatelessWidget {
  const _ScaleHint();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final height = index.isEven ? AppSpacing.xxxl : AppSpacing.base;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.stackXs),
          child: Container(
            width: AppSpacing.xs,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.separator.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
        );
      }),
    );
  }
}

class _SaveButton extends StatelessWidget {
  static const double _buttonHeight =
      AppSpacing.huge * 2 + AppSpacing.sm + AppSpacing.stackXs;

  final bool isLoading;
  final VoidCallback? onTap;

  const _SaveButton({
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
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

class _WeightScale {
  static const double min = 30;
  static const double max = 150;
}
