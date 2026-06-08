import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/core/food_record.dart';
import '../../providers/providers.dart';
import '../../viewmodels/food_entry_viewmodel.dart';
import '../../widgets/app_section_card.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_datetime_tile.dart';

class FoodEntryScreen extends ConsumerStatefulWidget {
  final MealType initialMealType;

  const FoodEntryScreen({
    super.key,
    this.initialMealType = MealType.breakfast,
  });

  @override
  ConsumerState<FoodEntryScreen> createState() => _FoodEntryScreenState();
}

class _FoodEntryScreenState extends ConsumerState<FoodEntryScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _fatController;
  late final TextEditingController _carbsController;
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _caloriesController = TextEditingController();
    _proteinController = TextEditingController();
    _fatController = TextEditingController();
    _carbsController = TextEditingController();
    _quantityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _fatController.dispose();
    _carbsController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = foodEntryViewModelProvider(widget.initialMealType);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);

    ref.listen<FoodEntryViewState>(provider, (_, next) {
      if (next.status == FoodEntryPageStatus.success && mounted) {
        Navigator.of(context).pop(true);
      }
    });

    _syncController(_nameController, state.name);
    _syncController(_caloriesController, state.caloriesText);
    _syncController(_proteinController, state.proteinText);
    _syncController(_fatController, state.fatText);
    _syncController(_carbsController, state.carbsText);
    _syncController(_quantityController, state.quantityText);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('记录饮食'),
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
            title: '基础信息',
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  onChanged: viewModel.updateName,
                  decoration: const InputDecoration(
                    labelText: '食物名称',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _caloriesController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateCalories,
                        decoration: const InputDecoration(
                          labelText: '热量',
                          suffixText: 'kcal',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateQuantity,
                        decoration: const InputDecoration(
                          labelText: '重量',
                          suffixText: 'g',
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
            title: '营养素',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _proteinController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateProtein,
                        decoration: const InputDecoration(
                          labelText: '蛋白质',
                          suffixText: 'g',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: TextField(
                        controller: _fatController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateFat,
                        decoration: const InputDecoration(
                          labelText: '脂肪',
                          suffixText: 'g',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: TextField(
                        controller: _carbsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: viewModel.updateCarbs,
                        decoration: const InputDecoration(
                          labelText: '碳水',
                          suffixText: 'g',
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
            title: '餐次与时间',
            child: Column(
              children: [
                Wrap(
                  spacing: AppSpacing.base,
                  runSpacing: AppSpacing.base,
                  children: MealType.values.map((mealType) {
                    final selected = mealType == state.mealType;
                    return ChoiceChip(
                      label: Text(_mealTypeLabel(mealType)),
                      selected: selected,
                      onSelected: (_) => viewModel.updateMealType(mealType),
                      selectedColor: AppColors.primary.withValues(alpha: 0.16),
                      labelStyle: AppTextStyles.subheadline.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    );
                  }).toList(),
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
            onPressed: state.status == FoodEntryPageStatus.loading
                ? null
                : viewModel.save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            child: Text(
              state.status == FoodEntryPageStatus.loading ? '保存中...' : '保存饮食记录',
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

  String _mealTypeLabel(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast:
        return '早餐';
      case MealType.lunch:
        return '午餐';
      case MealType.dinner:
        return '晚餐';
      case MealType.snack:
        return '加餐';
    }
  }
}
