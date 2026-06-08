import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import '../../viewmodels/settings_viewmodel.dart';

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
    final profile = state.profile;
    final bmi = _bmi(profile);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('健康信息'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.huge,
        ),
        children: [
          _HealthSectionCard(
            title: '身体资料',
            children: [
              _EditableHealthRow(
                icon: Icons.height,
                color: AppColors.warning,
                title: '身高',
                value: '${profile.heightCm.toStringAsFixed(0)} cm',
                onTap: () => _showDoubleEditDialog(
                  context,
                  title: '身高',
                  initialValue: profile.heightCm,
                  suffix: 'cm',
                  onConfirm: (value) =>
                      viewModel.updateProfile(heightCm: value),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.monitor_weight_outlined,
                color: AppColors.info,
                title: '当前体重',
                value: '${profile.weightKg.toStringAsFixed(1)} kg',
                onTap: () => _showDoubleEditDialog(
                  context,
                  title: '当前体重',
                  initialValue: profile.weightKg,
                  suffix: 'kg',
                  onConfirm: (value) =>
                      viewModel.updateProfile(weightKg: value),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.flag_outlined,
                color: AppColors.success,
                title: '目标体重',
                value: '${profile.targetWeightKg.toStringAsFixed(1)} kg',
                onTap: () => _showDoubleEditDialog(
                  context,
                  title: '目标体重',
                  initialValue: profile.targetWeightKg,
                  suffix: 'kg',
                  onConfirm: (value) =>
                      viewModel.updateProfile(targetWeightKg: value),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.bar_chart_outlined,
                color: AppColors.primary,
                title: 'BMI',
                value: bmi,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _HealthSectionCard(
            title: '计划目标',
            children: [
              _EditableHealthRow(
                icon: Icons.track_changes_outlined,
                color: AppColors.danger,
                title: '目标类型',
                value: _goalLabel(profile.goal),
                onTap: () => _showGoalPicker(
                  context,
                  initialGoal: profile.goal,
                  onSelected: (goal) => viewModel.updateProfile(goal: goal),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.local_fire_department_outlined,
                color: AppColors.warning,
                title: '每日热量目标',
                value: '${profile.dailyCalorieTarget} kcal',
                onTap: () => _showIntEditDialog(
                  context,
                  title: '每日热量目标',
                  initialValue: profile.dailyCalorieTarget,
                  suffix: 'kcal',
                  onConfirm: (value) =>
                      viewModel.updateProfile(dailyCalorieTarget: value),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.water_drop_outlined,
                color: AppColors.water,
                title: '每日饮水目标',
                value: '${profile.dailyWaterTarget} ml',
                onTap: () => _showIntEditDialog(
                  context,
                  title: '每日饮水目标',
                  initialValue: profile.dailyWaterTarget,
                  suffix: 'ml',
                  onConfirm: (value) =>
                      viewModel.updateProfile(dailyWaterTarget: value),
                ),
              ),
              _EditableHealthRow(
                icon: Icons.directions_walk_outlined,
                color: AppColors.primaryDark,
                title: '活动等级',
                value: 'Lv.${profile.activityLevel}',
                onTap: () => _showActivityLevelPicker(
                  context,
                  initialLevel: profile.activityLevel,
                  onSelected: (value) =>
                      viewModel.updateProfile(activityLevel: value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _bmi(UserProfile profile) {
    final heightInMeters = profile.heightCm / 100;
    if (heightInMeters <= 0) {
      return '--';
    }
    final bmi = profile.weightKg / (heightInMeters * heightInMeters);
    return '${bmi.toStringAsFixed(1)} (${_bmiCategory(bmi)})';
  }

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) {
      return '偏瘦';
    }
    if (bmi < 24) {
      return '正常';
    }
    if (bmi < 28) {
      return '偏高';
    }
    return '较高';
  }
}

class _HealthSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _HealthSectionCard({
    required this.title,
    required this.children,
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
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _EditableHealthRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _EditableHealthRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          children: [
            Container(
              width: AppSpacing.xxxl,
              height: AppSpacing.xxxl,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, size: AppSpacing.xl, color: color),
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              value,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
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
  final controller = TextEditingController(text: initialValue.toString());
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
            onPressed: () => Navigator.of(
              context,
            ).pop(double.tryParse(controller.text.trim())),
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
            onPressed: () => Navigator.of(
              context,
            ).pop(int.tryParse(controller.text.trim())),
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

Future<void> _showGoalPicker(
  BuildContext context, {
  required UserGoal initialGoal,
  required Future<void> Function(UserGoal goal) onSelected,
}) async {
  final selected = await showModalBottomSheet<UserGoal>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: UserGoal.values.map((goal) {
            return ListTile(
              title: Text(_goalLabel(goal)),
              trailing: goal == initialGoal
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(goal),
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

Future<void> _showActivityLevelPicker(
  BuildContext context, {
  required int initialLevel,
  required Future<void> Function(int value) onSelected,
}) async {
  final selected = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) => index + 1).map((level) {
            return ListTile(
              title: Text('活动等级 Lv.$level'),
              subtitle: Text(_activityLabel(level)),
              trailing: level == initialLevel
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(level),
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

String _goalLabel(UserGoal goal) {
  switch (goal) {
    case UserGoal.loseWeight:
      return '减脂';
    case UserGoal.maintain:
      return '维持';
    case UserGoal.gainWeight:
      return '增重';
  }
}

String _activityLabel(int level) {
  switch (level) {
    case 1:
      return '久坐少动';
    case 2:
      return '轻度活动';
    case 3:
      return '中等活动';
    case 4:
      return '高频训练';
    case 5:
      return '高强度训练';
    default:
      return '未设置';
  }
}
