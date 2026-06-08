import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/water_entry_viewmodel.dart';
import '../../widgets/app_section_card.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class WaterEntryScreen extends ConsumerStatefulWidget {
  const WaterEntryScreen({super.key});

  @override
  ConsumerState<WaterEntryScreen> createState() => _WaterEntryScreenState();
}

class _WaterEntryScreenState extends ConsumerState<WaterEntryScreen> {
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('记录饮水'),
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
            title: '快捷选择',
            child: Wrap(
              spacing: AppSpacing.base,
              runSpacing: AppSpacing.base,
              children: [200, 300, 500, 750].map((amount) {
                final selected = state.selectedQuickAmount == amount;
                return ChoiceChip(
                  label: Text('$amount ml'),
                  selected: selected,
                  onSelected: (_) => viewModel.selectQuickAmount(amount),
                  selectedColor: AppColors.water.withValues(alpha: 0.16),
                  labelStyle: AppTextStyles.subheadline.copyWith(
                    color: selected ? AppColors.water : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          AppSectionCard(
            title: '详细信息',
            child: Column(
              children: [
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  onChanged: viewModel.updateCustomAmount,
                  decoration: const InputDecoration(
                    labelText: '饮水毫升数',
                    suffixText: 'ml',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                RecordDateTimeTile(
                  title: '记录时间',
                  value: formatRecordDateTime(state.recordedAt),
                  onTap: () => pickRecordDateTime(
                    context,
                    initialValue: state.recordedAt,
                    onSelected: viewModel.updateRecordedAt,
                  ),
                ),
              ],
            ),
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            AppInlineErrorBanner(message: state.errorMessage!),
          ],
          const SizedBox(height: AppSpacing.sectionSpacing),
          FilledButton(
            onPressed: state.status == WaterEntryPageStatus.loading
                ? null
                : viewModel.save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            child: Text(
              state.status == WaterEntryPageStatus.loading
                  ? '保存中...'
                  : '保存饮水记录',
            ),
          ),
        ],
      ),
    );
  }
}
