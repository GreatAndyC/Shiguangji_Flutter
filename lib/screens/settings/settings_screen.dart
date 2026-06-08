import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
import '../../providers/providers.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../widgets/page_state_views.dart';
import 'settings_about_screen.dart';
import 'settings_ai_service_screen.dart';
import 'settings_general_screen.dart';
import 'settings_health_screen.dart';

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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.base),
            child: PopupMenuButton<String>(
              tooltip: '快捷语言切换',
              icon: const Icon(Icons.language_outlined),
              onSelected: (value) =>
                  viewModel.updateAppearance(language: value),
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'zh',
                  child: Text('简体中文'),
                ),
                const PopupMenuItem<String>(
                  value: 'en',
                  child: Text('English'),
                ),
              ],
            ),
          ),
        ],
      ),
      body: switch (state.status) {
        SettingsPageStatus.loading
            when state.profile.nickname.isEmpty &&
                state.profile.hasCompletedOnboarding == false =>
          const AppLoadingView(),
        SettingsPageStatus.error
            when state.profile.nickname.isEmpty &&
                state.profile.hasCompletedOnboarding == false =>
          AppErrorView(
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
                _UserProfileCard(
                  profile: state.profile,
                  onEditNickname: () => _showTextEditDialog(
                    context,
                    title: '昵称',
                    initialValue: state.profile.nickname,
                    onConfirm: (value) => viewModel.updateProfile(
                      nickname: value,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _MembershipCard(
                  isPro: state.settings.isPro,
                  expiryDate: state.settings.proExpiryDate,
                  onManageTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsAiServiceScreen(
                        state: state,
                        viewModel: viewModel,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SectionTitle(title: '账号管理'),
                _SettingsPanel(
                  children: [
                    _PanelRow(
                      icon: Icons.shield_outlined,
                      color: AppColors.info,
                      title: '账户状态',
                      subtitle: state.profile.supabaseUserId?.isNotEmpty == true
                          ? '已连接远端账户'
                          : '本地模式',
                      value: state.profile.supabaseUserId?.isNotEmpty == true
                          ? '已同步'
                          : '仅本机',
                    ),
                    _PanelRow(
                      icon: Icons.storage_outlined,
                      color: AppColors.primaryDark,
                      title: '数据存储',
                      subtitle: '当前聊天记录、首页记录和设置都会保存在本机',
                      value: 'Hive',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SectionTitle(title: '健康信息'),
                _SettingsPanel(
                  children: [
                    _PanelRow(
                      icon: Icons.favorite_outline,
                      color: AppColors.danger,
                      title: '身体资料与目标',
                      subtitle:
                          '${state.profile.heightCm.toStringAsFixed(0)} cm · ${state.profile.weightKg.toStringAsFixed(1)} kg · ${_goalLabel(state.profile.goal)}',
                      value: '查看',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsHealthScreen(
                            state: state,
                            viewModel: viewModel,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SectionTitle(title: '应用设置'),
                _SettingsPanel(
                  children: [
                    _PanelRow(
                      icon: Icons.auto_awesome,
                      color: AppColors.primary,
                      title: 'AI 服务',
                      subtitle: state.settings.isPro
                          ? '管理顾问能力和会员状态'
                          : '查看本地顾问模式与会员入口',
                      value: '进入',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsAiServiceScreen(
                            state: state,
                            viewModel: viewModel,
                          ),
                        ),
                      ),
                    ),
                    _PanelRow(
                      icon: Icons.settings_outlined,
                      color: AppColors.textSecondary,
                      title: '通用设置',
                      subtitle:
                          '${_languageLabel(state.settings.language)} · ${state.settings.isDarkMode ? '深色模式' : '浅色模式'}',
                      value: '进入',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsGeneralScreen(
                            state: state,
                            viewModel: viewModel,
                          ),
                        ),
                      ),
                    ),
                    _PanelRow(
                      icon: Icons.info_outline,
                      color: AppColors.success,
                      title: '关于食光机',
                      subtitle: '版本信息、当前能力和联系方式',
                      value: '查看',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsAboutScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _SectionTitle(title: '联系我们'),
                _SettingsPanel(
                  children: [
                    _PanelRow(
                      icon: Icons.forum_outlined,
                      color: AppColors.primary,
                      title: '小红书',
                      subtitle: '点击复制账号 5kkn1c1xoRs',
                      value: '复制',
                      onTap: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: '5kkn1c1xoRs'),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('已复制小红书账号')),
                          );
                        }
                      },
                    ),
                  ],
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

class _UserProfileCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onEditNickname;

  const _UserProfileCard({
    required this.profile,
    required this.onEditNickname,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: AppShadows.card,
            ),
            child: const Icon(
              Icons.person,
              color: AppColors.cardBg,
              size: 40,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            profile.nickname.trim().isNotEmpty ? profile.nickname : '还没有昵称',
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.stackXs),
          Text(
            profile.hasCompletedOnboarding
                ? '已完成引导 · ${_goalLabel(profile.goal)}'
                : '尚未完成完整引导',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          TextButton(
            onPressed: onEditNickname,
            child: const Text('编辑昵称'),
          ),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final bool isPro;
  final DateTime? expiryDate;
  final VoidCallback onManageTap;

  const _MembershipCard({
    required this.isPro,
    required this.expiryDate,
    required this.onManageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkBrown2, AppColors.darkBrown1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isPro ? '食光机 Pro' : '免费版本',
                  style: AppTextStyles.title3.copyWith(
                    color: AppColors.cardBg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: onManageTap,
                child: Text(
                  isPro ? '管理' : '开通',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isPro
                ? '到期时间：${_formatDate(expiryDate)}'
                : '当前可使用基础记录、历史浏览、本地顾问和个性化设置功能。',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.cardBg.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.base),
      child: Text(
        title,
        style: AppTextStyles.footnote.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  final List<Widget> children;

  const _SettingsPanel({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: AppShadows.card,
        ),
        child: Column(children: children),
      ),
    );
  }
}

class _PanelRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String value;
  final VoidCallback? onTap;

  const _PanelRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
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

  if (value != null && value.isNotEmpty) {
    await onConfirm(value);
  }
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

String _formatDate(DateTime? date) {
  if (date == null) {
    return '未设置';
  }
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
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
