import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/settings_viewmodel.dart';
import 'settings_page_scaffold.dart';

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
    final currentState = ref.watch(settingsViewModelProvider);
    final currentViewModel = ref.read(settingsViewModelProvider.notifier);
    final settings = currentState.settings;

    return SettingsPageScaffold(
      title: '通用设置',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.base,
          AppSpacing.pageHorizontal,
          AppSpacing.huge * 2,
        ),
        children: [
          _GeneralSection(
            title: '时间与通知',
            child: _GeneralCard(
              children: [
                _NavigationRow(
                  icon: Icons.access_time_filled,
                  color: AppColors.primary,
                  title: '餐食时间段',
                  onTap: () => _showMealTimeSheet(
                    context,
                    breakfastHour: settings.breakfastStartHour,
                    lunchHour: settings.lunchStartHour,
                    dinnerHour: settings.dinnerStartHour,
                    onBreakfastChanged: (value) =>
                        currentViewModel.updateMealHours(breakfastHour: value),
                    onLunchChanged: (value) =>
                        currentViewModel.updateMealHours(lunchHour: value),
                    onDinnerChanged: (value) =>
                        currentViewModel.updateMealHours(dinnerHour: value),
                  ),
                ),
                _NavigationRow(
                  icon: Icons.notifications,
                  color: AppColors.premium,
                  title: '通知设置',
                  onTap: () => _showNotificationSheet(
                    context,
                    enabled: settings.notificationsEnabled,
                    onChanged: currentViewModel.updateNotificationsEnabled,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _GeneralSection(
            title: '语言',
            footer: '界面语言会立即切换。导出文案、服务层文案和 AI 提示词会在后续重构中继续接入。',
            child: _GeneralCard(
              children: [
                _PickerRow(
                  title: '应用语言',
                  value: _languageLabel(settings.language),
                  onTap: () => _showLanguagePicker(
                    context,
                    currentLanguage: settings.language,
                    onSelected: (value) =>
                        currentViewModel.updateAppearance(language: value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _GeneralSection(
            title: '自动化',
            footer: '开启后，当您添加识别出的新食物时，系统会自动将其保存到「我的食物」库中，方便下次直接搜索使用。',
            child: _GeneralCard(
              children: [
                _ToggleRow(
                  title: '自动保存新食物到库',
                  value: settings.autoSaveToFoodLibrary,
                  onChanged: (value) => currentViewModel.updateAutomation(
                    autoSaveToFoodLibrary: value,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _GeneralSection(
            title: '数据管理',
            child: _GeneralCard(
              children: [
                _NavigationRow(
                  icon: Icons.ios_share,
                  color: AppColors.info,
                  title: '导出数据',
                  onTap: () => _showInfoSheet(
                    context,
                    title: '导出数据即将开放',
                    description:
                        'Flutter 版会在后续批次补齐导出数据能力，这一轮先把通用设置页结构与 iOS 对齐。',
                  ),
                ),
                _DangerRow(
                  icon: Icons.warning_amber_rounded,
                  title: '高级选项',
                  badge: '危险',
                  onTap: () => _showInfoSheet(
                    context,
                    title: '高级选项即将开放',
                    description:
                        '涉及清空数据、风险操作和账号解绑的能力会单独做一轮，避免本次 UI 对齐时把功能范围扩散太大。',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneralSection extends StatelessWidget {
  static const double _sectionTitleFontSize = 20;

  final String title;
  final Widget child;
  final String? footer;

  const _GeneralSection({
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
              style: AppTextStyles.title3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _GeneralCard extends StatelessWidget {
  final List<Widget> children;

  const _GeneralCard({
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
                  if (child != children.last) const _CardDivider(),
                ])
            .toList(),
      ),
    );
  }
}

class _NavigationRow extends StatelessWidget {
  static const double _rowTitleFontSize = 20;

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _NavigationRow({
    required this.icon,
    required this.color,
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
            Icon(icon, color: color, size: 30),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _rowTitleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.separator,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  static const double _rowTitleFontSize = 20;
  static const double _rowValueFontSize = 19;

  final String title;
  final String value;
  final VoidCallback onTap;

  const _PickerRow({
    required this.title,
    required this.value,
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
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _rowTitleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              value,
              style: AppTextStyles.title2.copyWith(
                fontSize: _rowValueFontSize,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  static const double _rowTitleFontSize = 20;

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title2.copyWith(
                fontSize: _rowTitleFontSize,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.cardBg,
            activeTrackColor: AppColors.success,
            inactiveThumbColor: AppColors.cardBg,
            inactiveTrackColor: AppColors.fill,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _DangerRow extends StatelessWidget {
  static const double _rowTitleFontSize = 20;
  static const double _badgeFontSize = 18;

  final IconData icon;
  final String title;
  final String badge;
  final VoidCallback onTap;

  const _DangerRow({
    required this.icon,
    required this.title,
    required this.badge,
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
            Icon(icon, color: AppColors.warning, size: 30),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _rowTitleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              badge,
              style: AppTextStyles.title3.copyWith(
                fontSize: _badgeFontSize,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.separator,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 64,
      endIndent: AppSpacing.xl,
      color: AppColors.separator.withValues(alpha: 0.55),
    );
  }
}

Future<void> _showMealTimeSheet(
  BuildContext context, {
  required int breakfastHour,
  required int lunchHour,
  required int dinnerHour,
  required Future<void> Function(int value) onBreakfastChanged,
  required Future<void> Function(int value) onLunchChanged,
  required Future<void> Function(int value) onDinnerChanged,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.huge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetHourRow(
                title: '早餐开始时间',
                value: _formatHour(breakfastHour),
                onTap: () async {
                  final picked =
                      await _pickHour(context, initialHour: breakfastHour);
                  if (picked != null) {
                    await onBreakfastChanged(picked);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
              _SheetHourRow(
                title: '午餐开始时间',
                value: _formatHour(lunchHour),
                onTap: () async {
                  final picked =
                      await _pickHour(context, initialHour: lunchHour);
                  if (picked != null) {
                    await onLunchChanged(picked);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
              _SheetHourRow(
                title: '晚餐开始时间',
                value: _formatHour(dinnerHour),
                onTap: () async {
                  final picked =
                      await _pickHour(context, initialHour: dinnerHour);
                  if (picked != null) {
                    await onDinnerChanged(picked);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _showNotificationSheet(
  BuildContext context, {
  required bool enabled,
  required Future<void> Function(bool value) onChanged,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.huge,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '记录提醒',
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.stackXs),
                    Text(
                      enabled ? '已开启每日记录提醒' : '已关闭每日记录提醒',
                      style: AppTextStyles.subheadline.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: AppColors.cardBg,
                activeTrackColor: AppColors.success,
                inactiveThumbColor: AppColors.cardBg,
                inactiveTrackColor: AppColors.fill,
                onChanged: (value) async {
                  await onChanged(value);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetHourRow extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SheetHourRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.body.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Text(
        value,
        style: AppTextStyles.body.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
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
              title: const Text('跟随系统'),
              trailing: currentLanguage == 'system'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('system'),
            ),
            ListTile(
              title: const Text('简体中文'),
              trailing: currentLanguage == 'zh'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('zh'),
            ),
            ListTile(
              title: const Text('English'),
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

Future<int?> _pickHour(
  BuildContext context, {
  required int initialHour,
}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initialHour, minute: 0),
  );
  return picked?.hour;
}

void _showInfoSheet(
  BuildContext context, {
  required String title,
  required String description,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.huge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                description,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _formatHour(int hour) {
  final normalizedHour = hour.clamp(0, 23);
  return '${normalizedHour.toString().padLeft(2, '0')}:00';
}

String _languageLabel(String languageCode) {
  switch (languageCode) {
    case 'system':
      return '跟随系统';
    case 'en':
      return 'English';
    case 'zh':
    default:
      return '简体中文';
  }
}
