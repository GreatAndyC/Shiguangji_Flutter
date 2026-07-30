import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../config/design_system.dart';
import '../../models/user/app_settings.dart';
import '../../models/user/user_profile.dart';
import '../../providers/providers.dart';
import '../../viewmodels/settings_viewmodel.dart';
import 'settings_page_scaffold.dart';

final NumberFormat _numberFormat = NumberFormat('#,##0');

class SettingsHealthScreen extends ConsumerWidget {
  final SettingsViewState state;
  final SettingsViewModel viewModel;

  const SettingsHealthScreen({
    super.key,
    required this.state,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentState = ref.watch(settingsViewModelProvider);
    final currentViewModel = ref.read(settingsViewModelProvider.notifier);
    final profile = currentState.profile;
    final settings = currentState.settings;
    final age = _resolveAge(profile.birthday);
    final bmr = _estimateBmr(profile, age);
    final tdee = _estimateTdee(profile, age);
    final dailyAdjustment = _dailyCalorieAdjustment(profile.weightChangeSpeed);
    final recommendedTarget = _recommendedDailyCalorie(profile, tdee);

    return SettingsPageScaffold(
      title: '健康数据',
      trailing: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          '完成',
          style: AppTextStyles.headline.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.base,
          AppSpacing.pageHorizontal,
          AppSpacing.huge * 2,
        ),
        children: [
          _HealthGroupSection(
            title: '身体数据',
            child: _HealthCard(
              children: [
                _ValueRow(
                  title: '身高',
                  value: '${profile.heightCm.toStringAsFixed(0)} cm',
                  onTap: () => _showDoubleEditDialog(
                    context,
                    title: '身高',
                    initialValue: profile.heightCm,
                    suffix: 'cm',
                    onConfirm: (value) =>
                        currentViewModel.updateProfile(heightCm: value),
                  ),
                ),
                _ValueRow(
                  title: '当前体重',
                  value: '${profile.weightKg.toStringAsFixed(1)} kg',
                  onTap: () => _showDoubleEditDialog(
                    context,
                    title: '当前体重',
                    initialValue: profile.weightKg,
                    suffix: 'kg',
                    onConfirm: (value) =>
                        currentViewModel.updateProfile(weightKg: value),
                  ),
                ),
                _ValueRow(
                  title: '目标体重',
                  value: '${profile.targetWeightKg.toStringAsFixed(1)} kg',
                  onTap: () => _showDoubleEditDialog(
                    context,
                    title: '目标体重',
                    initialValue: profile.targetWeightKg,
                    suffix: 'kg',
                    onConfirm: (value) =>
                        currentViewModel.updateProfile(targetWeightKg: value),
                  ),
                ),
                _ValueRow(
                  title: '年龄',
                  value: age == null ? '-- 岁' : '$age 岁',
                  onTap: () => _pickBirthday(
                    context,
                    initialDate: profile.birthday ??
                        DateTime.now().subtract(const Duration(days: 365 * 25)),
                    onSelected: (value) =>
                        currentViewModel.updateProfile(birthday: value),
                  ),
                ),
              ],
            ),
          ),
          if (profile.goal != UserGoal.maintain) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            _HealthGroupSection(
              title: profile.goal == UserGoal.loseWeight ? '每周减重目标' : '每周增重目标',
              footer: _speedDescription(profile.weightChangeSpeed),
              child: _WeeklyGoalCard(
                goal: profile.goal,
                speed: profile.weightChangeSpeed,
                dailyAdjustment: dailyAdjustment,
                onChanged: (value) => currentViewModel.updateProfile(
                  weightChangeSpeed: value,
                  dailyCalorieTarget: _recommendedDailyCalorie(
                    profile.copyWith(weightChangeSpeed: value),
                    tdee,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sectionSpacing),
          _HealthGroupSection(
            title: '每日卡路里目标',
            child: _HealthCard(
              children: [
                _ValueRow(
                  title: '目标摄入',
                  value: '${profile.dailyCalorieTarget} kcal',
                  onTap: () => _showIntEditDialog(
                    context,
                    title: '目标摄入',
                    initialValue: profile.dailyCalorieTarget,
                    suffix: 'kcal',
                    onConfirm: (value) => currentViewModel.updateProfile(
                        dailyCalorieTarget: value),
                  ),
                ),
                _ActionRow(
                  icon: Icons.refresh,
                  title: '根据 TDEE 自动计算',
                  onTap: () => currentViewModel.updateProfile(
                    dailyCalorieTarget: recommendedTarget,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _HealthGroupSection(
            title: '营养素分配方案',
            footer: settings.macroStrategy == MacroStrategy.custom
                ? (_isMacroRatioValid(settings)
                    ? '当前自定义比例总和为 100%'
                    : '自定义比例总和需为 100%')
                : '根据您的目标选择合适的营养素分配方案。',
            child: _MacroStrategyCard(
              settings: settings,
              onStrategyTap: () => _showMacroStrategyPicker(
                context,
                initialStrategy: settings.macroStrategy,
                onSelected: (strategy) => currentViewModel.updateNutritionPlan(
                    macroStrategy: strategy),
              ),
              onCustomChanged: (carbs, protein, fat) =>
                  currentViewModel.updateNutritionPlan(
                customCarbRatio: carbs,
                customProteinRatio: protein,
                customFatRatio: fat,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _HealthGroupSection(
            title: '健康参考',
            child: _HealthReferenceCard(
              bmr: bmr,
              tdee: tdee,
              goal: profile.goal,
              recommendedTarget: recommendedTarget,
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthGroupSection extends StatelessWidget {
  static const double _sectionTitleFontSize = 20;

  final String title;
  final Widget child;
  final String? footer;

  const _HealthGroupSection({
    required this.title,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.base),
          child: Text(
            title,
            style: AppTextStyles.title3.copyWith(
              fontSize: _sectionTitleFontSize,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        child,
        if (footer != null) ...[
          const SizedBox(height: AppSpacing.base),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.base),
            child: Text(
              footer!,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HealthCard extends StatelessWidget {
  final List<Widget> children;

  const _HealthCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: children
            .expand((child) => [
                  child,
                  if (child != children.last) const _RowDivider(),
                ])
            .toList(),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  static const double _titleFontSize = 20;
  static const double _valueFontSize = 19;

  final String title;
  final String value;
  final VoidCallback? onTap;
  final bool showChevron;

  const _ValueRow({
    required this.title,
    required this.value,
    this.onTap,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _titleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Text(
              value,
              style: AppTextStyles.title2.copyWith(
                fontSize: _valueFontSize,
                color: AppColors.textSecondary,
              ),
            ),
            if (showChevron) ...[
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 24,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  static const double _titleFontSize = 20;

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.primary,
              size: 30,
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _titleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyGoalCard extends StatelessWidget {
  static const double _headlineFontSize = 21;
  static const double _detailFontSize = 18;

  final UserGoal goal;
  final double speed;
  final int dailyAdjustment;
  final ValueChanged<double> onChanged;

  const _WeeklyGoalCard({
    required this.goal,
    required this.speed,
    required this.dailyAdjustment,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  goal == UserGoal.loseWeight ? '每周减重' : '每周增重',
                  style: AppTextStyles.title2.copyWith(
                    fontSize: _headlineFontSize,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${speed.toStringAsFixed(1)} kg',
                style: AppTextStyles.title2.copyWith(
                  fontSize: _headlineFontSize,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.fill,
              thumbColor: AppColors.cardBg,
              overlayColor: AppColors.primary.withValues(alpha: 0.12),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 17),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
            ),
            child: Slider(
              value: speed.clamp(0.1, 1.5),
              min: 0.1,
              max: 1.5,
              divisions: 14,
              onChanged: onChanged,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  goal == UserGoal.loseWeight ? '每日热量缺口：' : '每日热量盈余：',
                  style: AppTextStyles.title3.copyWith(
                    fontSize: _detailFontSize,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '${_numberFormat.format(dailyAdjustment)} kcal',
                style: AppTextStyles.title3.copyWith(
                  fontSize: _detailFontSize,
                  color: goal == UserGoal.loseWeight
                      ? AppColors.success
                      : AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroStrategyCard extends StatelessWidget {
  final AppSettings settings;
  final VoidCallback onStrategyTap;
  final void Function(double carbs, double protein, double fat) onCustomChanged;

  const _MacroStrategyCard({
    required this.settings,
    required this.onStrategyTap,
    required this.onCustomChanged,
  });

  @override
  Widget build(BuildContext context) {
    final preview = settings.macroStrategy == MacroStrategy.custom
        ? (
            carbs: settings.customCarbRatio,
            protein: settings.customProteinRatio,
            fat: settings.customFatRatio,
          )
        : settings.macroStrategy.ratios;

    return _HealthCard(
      children: [
        _ValueRow(
          title: '分配策略',
          value: settings.macroStrategy == MacroStrategy.balanced
              ? '${settings.macroStrategy.label}（默认）'
              : settings.macroStrategy.label,
          onTap: onStrategyTap,
          showChevron: true,
        ),
        if (settings.macroStrategy == MacroStrategy.custom)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.base,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              children: [
                _MacroSliderRow(
                  label: '碳水',
                  color: AppColors.info,
                  value: settings.customCarbRatio,
                  onChanged: (value) => _rebalanceCustomRatios(
                    source: _MacroField.carbs,
                    settings: settings,
                    newValue: value,
                    onChanged: onCustomChanged,
                  ),
                ),
                _MacroSliderRow(
                  label: '蛋白',
                  color: AppColors.danger,
                  value: settings.customProteinRatio,
                  onChanged: (value) => _rebalanceCustomRatios(
                    source: _MacroField.protein,
                    settings: settings,
                    newValue: value,
                    onChanged: onCustomChanged,
                  ),
                ),
                _MacroSliderRow(
                  label: '脂肪',
                  color: AppColors.warning,
                  value: settings.customFatRatio,
                  onChanged: (value) => _rebalanceCustomRatios(
                    source: _MacroField.fat,
                    settings: settings,
                    newValue: value,
                    onChanged: onCustomChanged,
                  ),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.base,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MacroPreviewItem(
                    label: '碳水',
                    color: AppColors.info,
                    ratio: preview.carbs,
                  ),
                ),
                Expanded(
                  child: _MacroPreviewItem(
                    label: '蛋白',
                    color: AppColors.danger,
                    ratio: preview.protein,
                  ),
                ),
                Expanded(
                  child: _MacroPreviewItem(
                    label: '脂肪',
                    color: AppColors.warning,
                    ratio: preview.fat,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

enum _MacroField { carbs, protein, fat }

class _MacroSliderRow extends StatelessWidget {
  final String label;
  final Color color;
  final double value;
  final ValueChanged<double> onChanged;

  const _MacroSliderRow({
    required this.label,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              '${(value * 100).round()}%',
              style: AppTextStyles.headline.copyWith(
                color: color,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: AppColors.fill,
            thumbColor: color,
          ),
          child: Slider(
            value: value.clamp(0.1, 0.8),
            min: 0.1,
            max: 0.8,
            divisions: 14,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _MacroPreviewItem extends StatelessWidget {
  final String label;
  final Color color;
  final double ratio;

  const _MacroPreviewItem({
    required this.label,
    required this.color,
    required this.ratio,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: AppSpacing.lg,
          height: AppSpacing.lg,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            '$label ${(ratio * 100).round()}%',
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _HealthReferenceCard extends StatelessWidget {
  static const double _detailFontSize = 18;

  final double? bmr;
  final double? tdee;
  final UserGoal goal;
  final int recommendedTarget;

  const _HealthReferenceCard({
    required this.bmr,
    required this.tdee,
    required this.goal,
    required this.recommendedTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BMR（基础代谢）${bmr == null ? '--' : _numberFormat.format(bmr!.round())} kcal',
            style: AppTextStyles.title3.copyWith(
              fontSize: _detailFontSize,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            'TDEE（每日消耗）${tdee == null ? '--' : _numberFormat.format(tdee!.round())} kcal',
            style: AppTextStyles.title3.copyWith(
              fontSize: _detailFontSize,
              color: AppColors.textSecondary,
            ),
          ),
          if (goal != UserGoal.maintain) ...[
            const SizedBox(height: AppSpacing.base),
            Text(
              '${goal == UserGoal.loseWeight ? '减重' : '增重'}建议摄入 ${_numberFormat.format(recommendedTarget)} kcal',
              style: AppTextStyles.title3.copyWith(
                fontSize: _detailFontSize,
                color: goal == UserGoal.loseWeight
                    ? AppColors.success
                    : AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: AppSpacing.xl,
      endIndent: AppSpacing.xl,
      color: AppColors.separator.withValues(alpha: 0.6),
    );
  }
}

Future<void> _showDoubleEditDialog(
  BuildContext context, {
  required String title,
  required double initialValue,
  required String suffix,
  required Future<void> Function(double value) onConfirm,
}) async {
  final controller =
      TextEditingController(text: initialValue.toStringAsFixed(1));
  final value = await showDialog<double>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            suffixText: suffix,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context)
                .pop(double.tryParse(controller.text.trim())),
            child: const Text('保存'),
          ),
        ],
      );
    },
  );

  if (value != null && value > 0) {
    await onConfirm(value);
  }
}

Future<void> _showIntEditDialog(
  BuildContext context, {
  required String title,
  required int initialValue,
  required String suffix,
  required Future<void> Function(int value) onConfirm,
}) async {
  final controller = TextEditingController(text: initialValue.toString());
  final value = await showDialog<int>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            suffixText: suffix,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(int.tryParse(controller.text.trim())),
            child: const Text('保存'),
          ),
        ],
      );
    },
  );

  if (value != null && value > 0) {
    await onConfirm(value);
  }
}

Future<void> _pickBirthday(
  BuildContext context, {
  required DateTime initialDate,
  required Future<void> Function(DateTime value) onSelected,
}) async {
  final now = DateTime.now();
  final selected = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(1950),
    lastDate: now,
    locale: const Locale('zh'),
  );

  if (selected != null) {
    await onSelected(selected);
  }
}

Future<void> _showMacroStrategyPicker(
  BuildContext context, {
  required MacroStrategy initialStrategy,
  required Future<void> Function(MacroStrategy strategy) onSelected,
}) async {
  final selected = await showModalBottomSheet<MacroStrategy>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: MacroStrategy.values.map((strategy) {
            final ratios = strategy.ratios;
            return ListTile(
              title: Text(strategy.label),
              subtitle: strategy == MacroStrategy.custom
                  ? const Text('手动调整碳水 / 蛋白 / 脂肪比例')
                  : Text(
                      '碳水 ${(ratios.carbs * 100).round()}% · 蛋白 ${(ratios.protein * 100).round()}% · 脂肪 ${(ratios.fat * 100).round()}%',
                    ),
              trailing: strategy == initialStrategy
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(strategy),
            );
          }).toList(),
        ),
      );
    },
  );

  if (selected != null) {
    await onSelected(selected);
  }
}

int? _resolveAge(DateTime? birthday) {
  if (birthday == null) {
    return null;
  }

  final now = DateTime.now();
  var age = now.year - birthday.year;
  final hasHadBirthday = now.month > birthday.month ||
      (now.month == birthday.month && now.day >= birthday.day);
  if (!hasHadBirthday) {
    age -= 1;
  }
  return age.clamp(0, 150);
}

double? _estimateBmr(UserProfile profile, int? age) {
  if (age == null) {
    return null;
  }

  final genderAdjustment = profile.gender == UserGender.male ? 5 : -161;
  return 10 * profile.weightKg +
      6.25 * profile.heightCm -
      5 * age +
      genderAdjustment;
}

double? _estimateTdee(UserProfile profile, int? age) {
  final bmr = _estimateBmr(profile, age);
  if (bmr == null) {
    return null;
  }

  const multipliers = {
    1: 1.2,
    2: 1.375,
    3: 1.55,
    4: 1.725,
    5: 1.9,
  };
  return bmr * (multipliers[profile.activityLevel] ?? 1.55);
}

int _dailyCalorieAdjustment(double speed) {
  return ((speed * 7700) / 7).round();
}

int _recommendedDailyCalorie(UserProfile profile, double? tdee) {
  final base = (tdee ?? profile.dailyCalorieTarget.toDouble()).round();
  final adjustment = _dailyCalorieAdjustment(profile.weightChangeSpeed);
  switch (profile.goal) {
    case UserGoal.loseWeight:
      return base - adjustment;
    case UserGoal.gainWeight:
      return base + adjustment;
    case UserGoal.maintain:
      return base;
  }
}

String _speedDescription(double speed) {
  if (speed <= 0.3) {
    return '推荐：更平缓的调整速度，更容易长期坚持。';
  }
  if (speed <= 0.7) {
    return '推荐：健康且有效的调整速度。';
  }
  if (speed <= 1.0) {
    return '当前速度偏快，请留意恢复和饱腹感。';
  }
  return '当前速度较激进，建议结合实际身体反馈谨慎调整。';
}

bool _isMacroRatioValid(AppSettings settings) {
  final total = settings.customCarbRatio +
      settings.customProteinRatio +
      settings.customFatRatio;
  return (total - 1).abs() < 0.01;
}

void _rebalanceCustomRatios({
  required _MacroField source,
  required AppSettings settings,
  required double newValue,
  required void Function(double carbs, double protein, double fat) onChanged,
}) {
  final clampedValue = newValue.clamp(0.1, 0.8);
  double carbs = settings.customCarbRatio;
  double protein = settings.customProteinRatio;
  double fat = settings.customFatRatio;

  switch (source) {
    case _MacroField.carbs:
      carbs = clampedValue;
      final remaining = 1 - carbs;
      final totalOther = protein + fat;
      protein = remaining * (protein / totalOther);
      fat = remaining * (fat / totalOther);
      break;
    case _MacroField.protein:
      protein = clampedValue;
      final remaining = 1 - protein;
      final totalOther = carbs + fat;
      carbs = remaining * (carbs / totalOther);
      fat = remaining * (fat / totalOther);
      break;
    case _MacroField.fat:
      fat = clampedValue;
      final remaining = 1 - fat;
      final totalOther = carbs + protein;
      carbs = remaining * (carbs / totalOther);
      protein = remaining * (protein / totalOther);
      break;
  }

  onChanged(
    double.parse(carbs.toStringAsFixed(4)),
    double.parse(protein.toStringAsFixed(4)),
    double.parse(fat.toStringAsFixed(4)),
  );
}
