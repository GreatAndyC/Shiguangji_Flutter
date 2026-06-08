import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/exercise_entry_viewmodel.dart';
import '../../widgets/app_section_card.dart';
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

    ref.listen<ExerciseEntryViewState>(exerciseEntryViewModelProvider,
        (_, next) {
      if (next.status == ExerciseEntryPageStatus.success && mounted) {
        Navigator.of(context).pop(true);
      }
    });

    _syncController(_nameController, state.name);
    _syncController(_durationController, state.durationMinutesText);
    _syncController(_caloriesController, state.caloriesText);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('记录运动'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.huge,
        ),
        children: [
          AppSectionCard(
            title: '运动内容',
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  onChanged: viewModel.updateName,
                  decoration: const InputDecoration(
                    labelText: '运动名称',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        onChanged: viewModel.updateDuration,
                        decoration: const InputDecoration(
                          labelText: '时长',
                          suffixText: '分钟',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: TextField(
                        controller: _caloriesController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateCalories,
                        decoration: const InputDecoration(
                          labelText: '消耗热量',
                          suffixText: 'kcal',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          AppSectionCard(
            title: '记录时间',
            child: RecordDateTimeTile(
              title: '运动时间',
              value: formatRecordDateTime(state.recordedAt),
              onTap: () => pickRecordDateTime(
                context,
                initialValue: state.recordedAt,
                onSelected: viewModel.updateRecordedAt,
              ),
            ),
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            AppInlineErrorBanner(message: state.errorMessage!),
          ],
          const SizedBox(height: AppSpacing.sectionSpacing),
          FilledButton(
            onPressed: state.status == ExerciseEntryPageStatus.loading
                ? null
                : viewModel.save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            child: Text(
              state.status == ExerciseEntryPageStatus.loading
                  ? '保存中...'
                  : '保存运动记录',
            ),
          ),
        ],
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
