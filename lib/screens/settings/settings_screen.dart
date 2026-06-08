import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import '../../providers/providers.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../widgets/page_state_views.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('设置'),
      ),
      body: switch (state.status) {
        SettingsPageStatus.loading when state.settings == null =>
          const AppLoadingView(),
        SettingsPageStatus.error when state.settings == null => AppErrorView(
            message: state.errorMessage ?? '设置加载失败',
            onRetry: viewModel.load,
          ),
        _ => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.pageTop,
                AppSpacing.pageHorizontal,
                AppSpacing.huge,
              ),
              children: [
                _ProfileCard(
                  profile: state.profile,
                  onEditNickname: () => _showTextEditDialog(
                    context,
                    title: '昵称',
                    initialValue: state.profile?.nickname ?? '',
                    onConfirm: (value) => viewModel.updateProfile(
                      nickname: value,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SettingsSection(
                  title: '偏好设置',
                  children: [
                    _SettingsSwitchTile(
                      icon: Icons.notifications_outlined,
                      iconColor: AppColors.info,
                      title: '提醒通知',
                      subtitle: state.settings?.notificationsEnabled == true
                          ? '已开启每日记录提醒'
                          : '已关闭提醒通知',
                      value: state.settings?.notificationsEnabled ?? false,
                      onChanged: viewModel.updateNotificationsEnabled,
                    ),
                    _SettingsInfoTile(
                      icon: Icons.language_outlined,
                      iconColor: AppColors.success,
                      title: '语言',
                      value: _languageLabel(state.settings?.language),
                    ),
                    _SettingsInfoTile(
                      icon: Icons.palette_outlined,
                      iconColor: AppColors.primary,
                      title: '主题',
                      value:
                          state.settings?.isDarkMode == true ? '深色模式' : '浅色模式',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SettingsSection(
                  title: '饮食计划',
                  children: [
                    _SettingsInfoTile(
                      icon: Icons.wb_sunny_outlined,
                      iconColor: AppColors.warning,
                      title: '早餐时间',
                      value:
                          _formatHour(state.settings?.breakfastStartHour ?? 7),
                      onTap: () => _pickHour(
                        context,
                        initialHour: state.settings?.breakfastStartHour ?? 7,
                        onSelected: (value) =>
                            viewModel.updateMealHours(breakfastHour: value),
                      ),
                    ),
                    _SettingsInfoTile(
                      icon: Icons.lunch_dining_outlined,
                      iconColor: AppColors.primaryDark,
                      title: '午餐时间',
                      value: _formatHour(state.settings?.lunchStartHour ?? 12),
                      onTap: () => _pickHour(
                        context,
                        initialHour: state.settings?.lunchStartHour ?? 12,
                        onSelected: (value) =>
                            viewModel.updateMealHours(lunchHour: value),
                      ),
                    ),
                    _SettingsInfoTile(
                      icon: Icons.nightlight_round,
                      iconColor: AppColors.darkBrown3,
                      title: '晚餐时间',
                      value: _formatHour(state.settings?.dinnerStartHour ?? 18),
                      onTap: () => _pickHour(
                        context,
                        initialHour: state.settings?.dinnerStartHour ?? 18,
                        onSelected: (value) =>
                            viewModel.updateMealHours(dinnerHour: value),
                      ),
                    ),
                    _SettingsInfoTile(
                      icon: Icons.local_fire_department_outlined,
                      iconColor: AppColors.danger,
                      title: '每日热量目标',
                      value:
                          '${state.profile?.dailyCalorieTarget ?? 2000} kcal',
                      onTap: () => _showIntEditDialog(
                        context,
                        title: '每日热量目标',
                        initialValue: state.profile?.dailyCalorieTarget ?? 2000,
                        suffix: 'kcal',
                        onConfirm: (value) =>
                            viewModel.updateProfile(dailyCalorieTarget: value),
                      ),
                    ),
                    _SettingsInfoTile(
                      icon: Icons.water_drop_outlined,
                      iconColor: AppColors.water,
                      title: '每日饮水目标',
                      value: '${state.profile?.dailyWaterTarget ?? 2000} ml',
                      onTap: () => _showIntEditDialog(
                        context,
                        title: '每日饮水目标',
                        initialValue: state.profile?.dailyWaterTarget ?? 2000,
                        suffix: 'ml',
                        onConfirm: (value) =>
                            viewModel.updateProfile(dailyWaterTarget: value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _MembershipCard(
                  isPro: state.settings?.isPro ?? false,
                  expiryDate: state.settings?.proExpiryDate,
                ),
                if (state.errorMessage != null &&
                    state.status == SettingsPageStatus.error) ...[
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  AppInlineErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final UserProfile? profile;
  final VoidCallback onEditNickname;

  const _ProfileCard({
    required this.profile,
    required this.onEditNickname,
  });

  @override
  Widget build(BuildContext context) {
    final currentProfile = profile;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  currentProfile?.nickname.isNotEmpty == true
                      ? currentProfile!.nickname
                      : '还没有昵称',
                  style: AppTextStyles.title3.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEditNickname,
                child: const Text('编辑'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            currentProfile == null
                ? '完成引导后，这里会展示你的身体数据与目标'
                : '${_goalLabel(currentProfile.goal)} · ${currentProfile.heightCm.toStringAsFixed(0)} cm · ${currentProfile.weightKg.toStringAsFixed(1)} kg',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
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
              fontWeight: FontWeight.w600,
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

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.iconColor,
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
          _TileIcon(icon: icon, color: iconColor),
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

class _SettingsInfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _SettingsInfoTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.fill),
          ),
        ),
        child: Row(
          children: [
            _TileIcon(icon: icon, color: iconColor),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Text(
              value,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ],
        ),
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final bool isPro;
  final DateTime? expiryDate;

  const _MembershipCard({
    required this.isPro,
    required this.expiryDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.darkBrown2,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPro ? '食光机 Pro' : '免费版本',
            style: AppTextStyles.title3.copyWith(
              color: AppColors.cardBg,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            isPro
                ? '到期时间：${_formatDate(expiryDate)}'
                : '当前未开通高级会员，可先使用基础记录和计划能力',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.cardBg.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _TileIcon({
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

String _languageLabel(String? languageCode) {
  switch (languageCode) {
    case 'en':
      return 'English';
    case 'zh':
    default:
      return '简体中文';
  }
}

String _formatHour(int hour) {
  final normalizedHour = hour.clamp(0, 23);
  return '${normalizedHour.toString().padLeft(2, '0')}:00';
}

String _formatDate(DateTime? date) {
  if (date == null) return '未设置';
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _goalLabel(UserGoal goal) {
  switch (goal) {
    case UserGoal.loseWeight:
      return '减脂目标';
    case UserGoal.maintain:
      return '保持状态';
    case UserGoal.gainWeight:
      return '增肌增重';
  }
}

Future<void> _showTextEditDialog(
  BuildContext context, {
  required String title,
  required String initialValue,
  required Future<void> Function(String value) onConfirm,
}) async {
  final controller = TextEditingController(text: initialValue);
  final value = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: '请输入$title',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      );
    },
  );

  if (value != null) {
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
          autofocus: true,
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
