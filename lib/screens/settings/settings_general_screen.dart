import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../viewmodels/settings_viewmodel.dart';

class SettingsGeneralScreen extends ConsumerWidget {
  final SettingsViewState state;
  final SettingsViewModel viewModel;

  const SettingsGeneralScreen({
    super.key,
    required this.state,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('通用设置'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.huge,
        ),
        children: [
          _GeneralSectionCard(
            title: '显示与语言',
            children: [
              _GeneralRow(
                icon: Icons.palette_outlined,
                color: AppColors.primary,
                title: '主题模式',
                value: state.settings.isDarkMode ? '深色模式' : '浅色模式',
                onTap: () => _showThemePicker(
                  context,
                  isDarkMode: state.settings.isDarkMode,
                  onSelected: (value) =>
                      viewModel.updateAppearance(isDarkMode: value),
                ),
              ),
              _GeneralRow(
                icon: Icons.language_outlined,
                color: AppColors.success,
                title: '语言偏好',
                value: _languageLabel(state.settings.language),
                onTap: () => _showLanguagePicker(
                  context,
                  currentLanguage: state.settings.language,
                  onSelected: (value) =>
                      viewModel.updateAppearance(language: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _GeneralSectionCard(
            title: '提醒与计划',
            children: [
              _GeneralSwitchRow(
                icon: Icons.notifications_outlined,
                color: AppColors.info,
                title: '提醒通知',
                subtitle: state.settings.notificationsEnabled
                    ? '已开启每日记录提醒'
                    : '已关闭提醒通知',
                value: state.settings.notificationsEnabled,
                onChanged: viewModel.updateNotificationsEnabled,
              ),
              _GeneralRow(
                icon: Icons.wb_sunny_outlined,
                color: AppColors.warning,
                title: '早餐时间',
                value: _formatHour(state.settings.breakfastStartHour),
                onTap: () => _pickHour(
                  context,
                  initialHour: state.settings.breakfastStartHour,
                  onSelected: (value) =>
                      viewModel.updateMealHours(breakfastHour: value),
                ),
              ),
              _GeneralRow(
                icon: Icons.lunch_dining_outlined,
                color: AppColors.primaryDark,
                title: '午餐时间',
                value: _formatHour(state.settings.lunchStartHour),
                onTap: () => _pickHour(
                  context,
                  initialHour: state.settings.lunchStartHour,
                  onSelected: (value) =>
                      viewModel.updateMealHours(lunchHour: value),
                ),
              ),
              _GeneralRow(
                icon: Icons.nightlight_round,
                color: AppColors.darkBrown3,
                title: '晚餐时间',
                value: _formatHour(state.settings.dinnerStartHour),
                onTap: () => _pickHour(
                  context,
                  initialHour: state.settings.dinnerStartHour,
                  onSelected: (value) =>
                      viewModel.updateMealHours(dinnerHour: value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GeneralSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _GeneralSectionCard({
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

class _GeneralRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _GeneralRow({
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
            _RowIcon(icon: icon, color: color),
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
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _GeneralSwitchRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GeneralSwitchRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.base,
      ),
      child: Row(
        children: [
          _RowIcon(icon: icon, color: color),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.stackXs),
                Text(
                  subtitle,
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _RowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _RowIcon({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.xxxl,
      height: AppSpacing.xxxl,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(icon, color: color, size: AppSpacing.xl),
    );
  }
}

Future<void> _showThemePicker(
  BuildContext context, {
  required bool isDarkMode,
  required Future<void> Function(bool value) onSelected,
}) async {
  final selected = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('浅色模式'),
              trailing: !isDarkMode
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(false),
            ),
            ListTile(
              title: const Text('深色模式'),
              trailing: isDarkMode
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
    },
  );

  if (selected != null) {
    await onSelected(selected);
  }
}

Future<void> _showLanguagePicker(
  BuildContext context, {
  required String currentLanguage,
  required Future<void> Function(String value) onSelected,
}) async {
  final selected = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('简体中文'),
              subtitle: const Text('当前文案覆盖最完整'),
              trailing: currentLanguage == 'zh'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('zh'),
            ),
            ListTile(
              title: const Text('English'),
              subtitle: const Text('系统组件会优先切换为英文'),
              trailing: currentLanguage == 'en'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('en'),
            ),
          ],
        ),
      );
    },
  );

  if (selected != null) {
    await onSelected(selected);
  }
}

Future<void> _pickHour(
  BuildContext context, {
  required int initialHour,
  required Future<void> Function(int value) onSelected,
}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initialHour, minute: 0),
  );
  if (picked != null) {
    await onSelected(picked.hour);
  }
}

String _formatHour(int hour) {
  final normalizedHour = hour.clamp(0, 23);
  return '${normalizedHour.toString().padLeft(2, '0')}:00';
}

String _languageLabel(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'English';
    case 'zh':
    default:
      return '简体中文';
  }
}
