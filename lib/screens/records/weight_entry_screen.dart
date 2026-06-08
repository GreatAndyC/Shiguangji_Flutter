import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/weight_entry_viewmodel.dart';
import '../../widgets/app_section_card.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class WeightEntryScreen extends ConsumerStatefulWidget {
  const WeightEntryScreen({super.key});

  @override
  ConsumerState<WeightEntryScreen> createState() => _WeightEntryScreenState();
}

class _WeightEntryScreenState extends ConsumerState<WeightEntryScreen> {
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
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

    if (_weightController.text != state.weightText) {
      _weightController.text = state.weightText;
      _weightController.selection = TextSelection.fromPosition(
        TextPosition(offset: _weightController.text.length),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('记录体重'),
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
            title: '体重数据',
            child: TextField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: viewModel.updateWeight,
              decoration: const InputDecoration(
                labelText: '体重',
                suffixText: 'kg',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          AppSectionCard(
            title: '记录时间',
            child: RecordDateTimeTile(
              title: '测量时间',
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
            onPressed: state.status == WeightEntryPageStatus.loading
                ? null
                : viewModel.save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            child: Text(
              state.status == WeightEntryPageStatus.loading
                  ? '保存中...'
                  : '保存体重记录',
            ),
          ),
        ],
      ),
    );
  }
}
