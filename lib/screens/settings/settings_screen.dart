import 'package:flutter/foundation.dart';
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
      backgroundColor: AppColors.cardBg,
      body: switch (state.status) {
        SettingsPageStatus.loading
            when state.profile.nickname.isEmpty &&
                state.profile.hasCompletedOnboarding == false =>
          const SafeArea(child: AppLoadingView()),
        SettingsPageStatus.error
            when state.profile.nickname.isEmpty &&
                state.profile.hasCompletedOnboarding == false =>
          SafeArea(
            child: AppErrorView(
              message: state.errorMessage ?? '设置加载失败',
              onRetry: viewModel.load,
            ),
          ),
        _ => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                0,
                AppSpacing.pageHorizontal,
                120,
              ),
              children: [
                const SizedBox(height: AppSpacing.xl),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _LanguageMenuChip(
                      languageCode: state.settings.language,
                      onSelected: (value) =>
                          viewModel.updateAppearance(language: value),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.huge),
                _ProfileHeader(
                  profile: state.profile,
                  daysWithApp: state.daysWithApp,
                  onTap: () => _showTextEditDialog(
                    context,
                    title: '昵称',
                    initialValue: state.profile.nickname,
                    onConfirm: (value) => viewModel.updateProfile(
                      nickname: value,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _MembershipBanner(
                  isPro: state.settings.isPro,
                  expiryDate: state.settings.proExpiryDate,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsAiServiceScreen(
                        state: state,
                        viewModel: viewModel,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                    height: AppSpacing.sectionSpacing + AppSpacing.sm),
                const _SectionHeader(title: '账号与同步'),
                const SizedBox(height: AppSpacing.base),
                _AccountCard(
                  isSynced: state.profile.supabaseUserId?.isNotEmpty == true,
                  onAppleSignInTap: () => _showInfoSheet(
                    context,
                    title: '登录功能即将开放',
                    description: 'Flutter 版先把主界面和设置结构收齐，账号绑定入口会在后续批次接入。',
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _HealthInfoSection(
                  profile: state.profile,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsHealthScreen(
                        state: state,
                        viewModel: viewModel,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                const _SectionHeader(title: '应用设置'),
                const SizedBox(height: AppSpacing.base),
                _GroupCard(
                  children: [
                    _SettingsNavRow(
                      icon: Icons.auto_awesome,
                      iconColor: AppColors.premium,
                      title: 'AI 服务设置',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsAiServiceScreen(
                            state: state,
                            viewModel: viewModel,
                          ),
                        ),
                      ),
                    ),
                    _SettingsNavRow(
                      icon: Icons.settings,
                      iconColor: AppColors.textSecondary,
                      title: '通用设置',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsGeneralScreen(
                            state: state,
                            viewModel: viewModel,
                          ),
                        ),
                      ),
                    ),
                    _SettingsNavRow(
                      icon: Icons.info,
                      iconColor: AppColors.success,
                      title: '关于 & 帮助',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsAboutScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                const _SectionHeader(title: '联系我们'),
                const SizedBox(height: AppSpacing.base),
                _GroupCard(
                  children: [
                    _SettingsNavRow(
                      icon: Icons.bookmark,
                      iconColor: AppColors.xiaohongshu,
                      title: '关注小红书',
                      onTap: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: '5kkn1c1xoRs'),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('已复制小红书账号 5kkn1c1xoRs')),
                          );
                        }
                      },
                    ),
                  ],
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  const _SectionHeader(title: '开发者工具（仅调试包）'),
                  const SizedBox(height: AppSpacing.base),
                  _GroupCard(
                    children: [
                      _SettingsNavRow(
                        icon: Icons.auto_awesome,
                        iconColor: AppColors.primary,
                        title: '预览空白数据',
                        onTap: () => _showInfoSheet(
                          context,
                          title: '空白数据预览',
                          description: '这个入口会作为后续调试用的空数据预览位，当前先保留交互壳子。',
                        ),
                      ),
                    ],
                  ),
                ],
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

class _LanguageMenuChip extends StatelessWidget {
  static const double _horizontalPadding = AppSpacing.md + AppSpacing.stackXs;
  static const double _verticalPadding = AppSpacing.sm + AppSpacing.stackXs;
  static const double _labelGap = AppSpacing.sm;

  final String languageCode;
  final ValueChanged<String> onSelected;

  const _LanguageMenuChip({
    required this.languageCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '切换语言',
      offset: const Offset(0, AppSpacing.base),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => const [
        PopupMenuItem<String>(
          value: 'zh',
          child: Text('简体中文'),
        ),
        PopupMenuItem<String>(
          value: 'en',
          child: Text('English'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language,
              color: AppColors.textPrimary,
              size: 12,
            ),
            const SizedBox(width: _labelGap),
            Text(
              _languageChipLabel(languageCode),
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  static const double _avatarSize = AppSpacing.huge * 2 + AppSpacing.xl;

  final UserProfile profile;
  final int daysWithApp;
  final VoidCallback onTap;

  const _ProfileHeader({
    required this.profile,
    required this.daysWithApp,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayName =
        profile.nickname.trim().isNotEmpty ? profile.nickname : '用户';

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          children: [
            Container(
              width: _avatarSize,
              height: _avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.goldLight, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.cardBg,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              displayName,
              style: AppTextStyles.headline.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.stackSm),
            Text(
              '已陪伴食光机 $daysWithApp 天',
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MembershipBanner extends StatelessWidget {
  final bool isPro;
  final DateTime? expiryDate;
  final VoidCallback onTap;

  const _MembershipBanner({
    required this.isPro,
    required this.expiryDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.05),
              AppColors.fill,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isPro
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.separator.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPro ? '你已开启食光机 Pro' : '加入会员，获得完整体验',
                    style: AppTextStyles.subheadline.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.stackSm),
                  if (isPro)
                    Text(
                      '当前会员有效期至 ${_formatDate(expiryDate)}',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    RichText(
                      text: TextSpan(
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          const TextSpan(text: '月卡 ¥12'),
                          const TextSpan(text: '  ·  '),
                          TextSpan(
                            text: '年卡 ¥98',
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' 首发特惠，省一半'),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.base),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      isPro ? '管理会员' : '立即升级',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textPrimary.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const _MembershipIconCluster(),
          ],
        ),
      ),
    );
  }
}

class _MembershipIconCluster extends StatelessWidget {
  const _MembershipIconCluster();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        _MiniFeatureIcon(
          icon: Icons.eco,
          color: AppColors.success,
        ),
        SizedBox(width: AppSpacing.stackXs),
        _MiniFeatureIcon(
          icon: Icons.local_fire_department,
          color: AppColors.primary,
        ),
        SizedBox(width: AppSpacing.stackXs),
        _MiniFeatureIcon(
          icon: Icons.directions_run,
          color: AppColors.premium,
        ),
      ],
    );
  }
}

class _MiniFeatureIcon extends StatelessWidget {
  static const double _iconShellSize =
      AppSpacing.xl + AppSpacing.base - AppSpacing.stackXs;

  final IconData icon;
  final Color color;

  const _MiniFeatureIcon({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _iconShellSize,
      height: _iconShellSize,
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.75),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: 11,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.headline.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final bool isSynced;
  final VoidCallback onAppleSignInTap;

  const _AccountCard({
    required this.isSynced,
    required this.onAppleSignInTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isSynced ? Icons.verified_user_outlined : Icons.person_search,
                color: isSynced ? AppColors.success : AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSynced ? '已连接同步账户' : '当前为游客模式',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.stackSm),
                    Text(
                      isSynced
                          ? '基础记录与设置已可关联到账户，同步能力会在后续批次继续补齐。'
                          : '数据仅保存在本机，建议绑定账号以同步数据。',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isSynced) ...[
            const SizedBox(height: AppSpacing.xl),
            Divider(
              color: AppColors.separator.withValues(alpha: 0.5),
              height: 1,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAppleSignInTap,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                ),
                icon: const Icon(
                  Icons.apple,
                  color: AppColors.cardBg,
                ),
                label: Text(
                  '通过 Apple 登录',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.cardBg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HealthInfoSection extends StatelessWidget {
  static const double _sectionTitleFontSize = 23;

  final UserProfile profile;
  final VoidCallback onTap;

  const _HealthInfoSection({
    required this.profile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bmi = _bmi(profile);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Row(
            children: [
              Text(
                '健康信息',
                style: AppTextStyles.title2.copyWith(
                  fontSize: _sectionTitleFontSize,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 26,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        _SectionCard(
          child: Column(
            children: [
              _HealthInfoRow(
                icon: Icons.straighten,
                title: '身高',
                value: '${profile.heightCm.toStringAsFixed(0)} cm',
              ),
              _CardDivider(),
              _HealthInfoRow(
                icon: Icons.monitor_weight_outlined,
                title: '当前体重',
                value: '${profile.weightKg.toStringAsFixed(1)} kg',
              ),
              _CardDivider(),
              _HealthInfoRow(
                icon: Icons.flag,
                title: '目标体重',
                value: '${profile.targetWeightKg.toStringAsFixed(1)} kg',
              ),
              _CardDivider(),
              _HealthInfoRow(
                icon: Icons.bar_chart,
                title: 'BMI',
                value: '${bmi.toStringAsFixed(1)}（${_bmiLabel(bmi)}）',
              ),
              _CardDivider(),
              _HealthInfoRow(
                icon: Icons.local_fire_department_outlined,
                title: '每日目标',
                value: '${profile.dailyCalorieTarget} kcal',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HealthInfoRow extends StatelessWidget {
  static const double _valueFontSize = 18;
  static const double _iconSize = AppSpacing.huge - AppSpacing.xs;

  final IconData icon;
  final String title;
  final String value;

  const _HealthInfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: AppSpacing.xl + AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: _iconSize,
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title2.copyWith(
                fontSize: _valueFontSize,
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
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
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

class _SettingsNavRow extends StatelessWidget {
  static const double _iconSlotWidth = AppSpacing.xxl + AppSpacing.stackXs;

  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _SettingsNavRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
        child: Row(
          children: [
            SizedBox(
              width: _iconSlotWidth,
              child: Icon(
                icon,
                color: iconColor,
                size: 20,
              ),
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
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.separator.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: AppColors.separator.withValues(alpha: 0.55),
      height: 1,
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

void _showInfoSheet(
  BuildContext context, {
  required String title,
  required String description,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xxl,
          AppSpacing.xxl,
          AppSpacing.huge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.title2.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              description,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('知道了'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

String _languageChipLabel(String languageCode) {
  switch (languageCode) {
    case 'system':
      return '系统';
    case 'en':
      return 'English';
    case 'zh':
      return '简中';
    default:
      return '系统';
  }
}

double _bmi(UserProfile profile) {
  final heightInMeters = profile.heightCm / 100;
  if (heightInMeters <= 0) {
    return 0;
  }
  return profile.weightKg / (heightInMeters * heightInMeters);
}

String _bmiLabel(double bmi) {
  if (bmi <= 0) {
    return '未知';
  }
  if (bmi < 18.5) {
    return '偏瘦';
  }
  if (bmi < 24) {
    return '正常';
  }
  if (bmi < 28) {
    return '偏高';
  }
  return '超标';
}

String _formatDate(DateTime? date) {
  if (date == null) {
    return '未设置';
  }
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
