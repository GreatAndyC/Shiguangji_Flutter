import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../viewmodels/settings_viewmodel.dart';

class SettingsAiServiceScreen extends ConsumerWidget {
  final SettingsViewState state;
  final SettingsViewModel viewModel;

  const SettingsAiServiceScreen({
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
        title: const Text('AI 服务'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.huge,
        ),
        children: [
          Container(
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
                const Icon(
                  Icons.auto_awesome,
                  color: AppColors.primaryLight,
                  size: AppSpacing.huge,
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  state.settings.isPro ? 'AI 顾问增强版' : '本地 AI 顾问',
                  style: AppTextStyles.title3.copyWith(
                    color: AppColors.cardBg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  state.settings.isPro
                      ? '已开启增强会员模式，可继续保留更完整的顾问体验入口。'
                      : '当前顾问页使用本地记录生成建议，不依赖远端账户也能正常使用。',
                  style: AppTextStyles.subheadline.copyWith(
                    color: AppColors.cardBg.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _AiInfoCard(
            title: '当前模式',
            rows: [
              _AiInfoRow(
                label: '建议来源',
                value: state.settings.isPro ? '增强会员模式' : '本地规则引擎',
              ),
              _AiInfoRow(
                label: '会话记录',
                value: '保存在本机 Hive',
              ),
              _AiInfoRow(
                label: '隐私说明',
                value: '当前版本不依赖远端 AI 服务',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _AiInfoCard(
            title: '会员体验',
            rows: [
              _AiInfoRow(
                label: '当前状态',
                value: state.settings.isPro ? '已开通 Pro' : '免费版本',
              ),
            ],
            footer: FilledButton(
              onPressed: () => _toggleMembership(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(state.settings.isPro ? '切回免费版本' : '模拟开通 Pro'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleMembership(BuildContext context) async {
    if (state.settings.isPro) {
      await viewModel.updateMembership(
        isPro: false,
        expiryDate: null,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已切回免费版本')),
        );
      }
      return;
    }

    await viewModel.updateMembership(
      isPro: true,
      expiryDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已模拟开通 Pro 会员')),
      );
    }
  }
}

class _AiInfoCard extends StatelessWidget {
  final String title;
  final List<_AiInfoRow> rows;
  final Widget? footer;

  const _AiInfoCard({
    required this.title,
    required this.rows,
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
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              ...rows.map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.base),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.label,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.base),
                      Text(
                        row.value,
                        style: AppTextStyles.subheadline.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (footer != null) ...[
                const SizedBox(height: AppSpacing.base),
                Align(
                  alignment: Alignment.centerLeft,
                  child: footer!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AiInfoRow {
  final String label;
  final String value;

  const _AiInfoRow({
    required this.label,
    required this.value,
  });
}
