import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/core/food_record.dart';
import '../../providers/providers.dart';
import '../../viewmodels/food_entry_viewmodel.dart';
import '../../widgets/add_record_layout.dart';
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
  _FoodLibraryTab _libraryTab = _FoodLibraryTab.all;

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
      body: SafeArea(
        child: Column(
          children: [
            _FoodTopBar(
              title: '记录饮食',
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpacing.base),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxxl,
              ),
              child: _FoodSearchField(
                hintText: '搜索食物',
                onTap: () {},
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxxl,
              ),
              child: _FoodLibraryTabBar(
                selectedTab: _libraryTab,
                onChanged: (tab) => setState(() => _libraryTab = tab),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxxl,
                  0,
                  AppSpacing.xxxl,
                  AppSpacing.huge,
                ),
                children: [
                  _FoodLibraryPanel(
                    selectedTab: _libraryTab,
                    onCreateFood: () {},
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  const AddRecordSectionTitle(title: '基础信息'),
                  const SizedBox(height: AppSpacing.base),
                  _ManualFoodFieldCard(
                    controller: _nameController,
                    label: '食物名称',
                    hintText: '输入食物名称',
                    onChanged: viewModel.updateName,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    children: [
                      Expanded(
                        child: _ManualFoodFieldCard(
                          controller: _caloriesController,
                          label: '热量',
                          hintText: 'kcal',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: viewModel.updateCalories,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Expanded(
                        child: _ManualFoodFieldCard(
                          controller: _quantityController,
                          label: '重量',
                          hintText: 'g',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: viewModel.updateQuantity,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  const AddRecordSectionTitle(title: '营养素'),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    children: [
                      Expanded(
                        child: _ManualFoodFieldCard(
                          controller: _proteinController,
                          label: '蛋白质',
                          hintText: 'g',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: viewModel.updateProtein,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Expanded(
                        child: _ManualFoodFieldCard(
                          controller: _fatController,
                          label: '脂肪',
                          hintText: 'g',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: viewModel.updateFat,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Expanded(
                        child: _ManualFoodFieldCard(
                          controller: _carbsController,
                          label: '碳水',
                          hintText: 'g',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: viewModel.updateCarbs,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  const AddRecordSectionTitle(title: '餐次与时间'),
                  const SizedBox(height: AppSpacing.base),
                  _MealTypeSegmentedControl(
                    selectedMealType: state.mealType,
                    onChanged: viewModel.updateMealType,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  RecordDateTimeTile(
                    title: '记录时间',
                    value: formatRecordDateTime(state.recordedAt),
                    onTap: () => pickRecordDateTime(
                      context,
                      initialValue: state.recordedAt,
                      onSelected: viewModel.updateRecordedAt,
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    AppInlineErrorBanner(message: state.errorMessage!),
                  ],
                  const SizedBox(height: AppSpacing.huge),
                  _SaveFoodButton(
                    isLoading: state.status == FoodEntryPageStatus.loading,
                    onTap: state.status == FoodEntryPageStatus.loading
                        ? null
                        : viewModel.save,
                  ),
                ],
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

enum _FoodLibraryTab { all, mine, meals }

class _FoodTopBar extends StatelessWidget {
  static const double _backButtonSize =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final String title;
  final VoidCallback onBack;

  const _FoodTopBar({
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.sm,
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
                size: 22,
                color: AppColors.textPrimary,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(
                width: _backButtonSize,
                height: _backButtonSize,
              ),
            ),
          ),
          Text(
            title,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.textPrimary,
              height: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodSearchField extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;

  const _FoodSearchField({
    required this.hintText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: AppColors.fill.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.base),
              Text(
                hintText,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodLibraryTabBar extends StatelessWidget {
  final _FoodLibraryTab selectedTab;
  final ValueChanged<_FoodLibraryTab> onChanged;

  const _FoodLibraryTabBar({
    required this.selectedTab,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _TabItem(
              label: '全部',
              selected: selectedTab == _FoodLibraryTab.all,
              onTap: () => onChanged(_FoodLibraryTab.all),
            ),
            _TabItem(
              label: '我的食物',
              selected: selectedTab == _FoodLibraryTab.mine,
              onTap: () => onChanged(_FoodLibraryTab.mine),
            ),
            _TabItem(
              label: '餐品',
              selected: selectedTab == _FoodLibraryTab.meals,
              onTap: () => onChanged(_FoodLibraryTab.meals),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        Container(
          height: 0.5,
          color: AppColors.separator.withValues(alpha: 0.6),
        ),
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  static const double _indicatorWidth =
      AppSpacing.huge + AppSpacing.stackXs + AppSpacing.stackSm;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.title3.copyWith(
                color:
                    selected ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: AppSpacing.xs,
              width: _indicatorWidth,
              decoration: BoxDecoration(
                color: selected ? AppColors.water : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodLibraryPanel extends StatelessWidget {
  final _FoodLibraryTab selectedTab;
  final VoidCallback onCreateFood;

  const _FoodLibraryPanel({
    required this.selectedTab,
    required this.onCreateFood,
  });

  @override
  Widget build(BuildContext context) {
    switch (selectedTab) {
      case _FoodLibraryTab.all:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '食物库 (365)',
                  style: AppTextStyles.title1.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.base,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.water.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: Text(
                    '默认',
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.water,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const _FoodLibraryItemRow(
              title: '拉美餐馆豆泥馅普普沙',
              subtitle: 'Restaurant, Latino, pupusas con frijoles (p...)',
              amountText: '100 克 · 229 kcal',
            ),
            const Divider(height: 1),
            const _FoodLibraryItemRow(
              title: '干褐豆（0% 水分）',
              subtitle: 'Beans, Dry, Brown (0% moisture)',
              amountText: '100 克 · 112 kcal',
            ),
            const Divider(height: 1),
            const _FoodLibraryItemRow(
              title: '苋米 / 野米（干，生）',
              subtitle: 'Wild rice, dry, raw',
              amountText: '100 克 · 369 kcal',
            ),
            const Divider(height: 1),
          ],
        );
      case _FoodLibraryTab.mine:
        return _FoodEmptyState(
          title: '我的餐品 (0)',
          subtitle: '还没有餐品',
          body: '创建并保存餐品组合，让记录更快捷',
          actionLabel: '创建餐品',
          onAction: onCreateFood,
        );
      case _FoodLibraryTab.meals:
        return _FoodSelectedState(
          selectedCount: 0,
          totalCalories: 0,
        );
    }
  }
}

class _FoodLibraryItemRow extends StatelessWidget {
  static const double _leadingIconShellSize = AppSpacing.huge * 2;
  static const double _actionButtonSize =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final String title;
  final String subtitle;
  final String amountText;

  const _FoodLibraryItemRow({
    required this.title,
    required this.subtitle,
    required this.amountText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Row(
        children: [
          Container(
            width: _leadingIconShellSize,
            height: _leadingIconShellSize,
            decoration: BoxDecoration(
              color: AppColors.fill.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: AppColors.textSecondary,
              size: 30,
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  amountText,
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Container(
            width: _actionButtonSize,
            height: _actionButtonSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.add,
              color: AppColors.primary,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodEmptyState extends StatelessWidget {
  static const double _emptyArtworkSize =
      AppSpacing.huge * 3 + AppSpacing.xxl + AppSpacing.base;
  static const double _emptyArtworkRadius =
      AppSpacing.radiusXxl + AppSpacing.stackSm;

  final String title;
  final String subtitle;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  const _FoodEmptyState({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.huge,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(_emptyArtworkRadius),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyles.largeTitle.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.huge),
          Container(
            width: _emptyArtworkSize,
            height: _emptyArtworkSize,
            decoration: BoxDecoration(
              color: AppColors.fill.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(_emptyArtworkRadius),
            ),
            child: const Icon(
              Icons.lunch_dining_rounded,
              size: 64,
              color: AppColors.separator,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            subtitle,
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.base,
              ),
            ),
            child: Text(
              actionLabel,
              style: AppTextStyles.headline.copyWith(
                color: AppColors.cardBg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodSelectedState extends StatelessWidget {
  final int selectedCount;
  final int totalCalories;

  const _FoodSelectedState({
    required this.selectedCount,
    required this.totalCalories,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Text(
            '已选 ${selectedCount.toString()} 项',
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '${totalCalories.toString()} kcal',
            style: AppTextStyles.title1.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '这里会展示已选择的食物清单',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualFoodFieldCard extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  const _ManualFoodFieldCard({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.onChanged,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyles.body.copyWith(
                color: AppColors.separator,
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _MealTypeSegmentedControl extends StatelessWidget {
  final MealType selectedMealType;
  final ValueChanged<MealType> onChanged;

  const _MealTypeSegmentedControl({
    required this.selectedMealType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.fill.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Row(
        children: MealType.values.map((mealType) {
          final selected = mealType == selectedMealType;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(mealType),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.base,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Text(
                  _mealTypeLabel(mealType),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.callout.copyWith(
                    color:
                        selected ? AppColors.cardBg : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SaveFoodButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onTap;

  const _SaveFoodButton({
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.cardBg,
          minimumSize: const Size.fromHeight(60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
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
            : Text(
                '保存饮食记录',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.cardBg,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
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
