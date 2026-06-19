import 'package:flutter/material.dart';

import '../../config/design_system.dart';

class SettingsAboutScreen extends StatelessWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('关于 & 帮助'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.huge,
        ),
        children: [
          const _SectionHeader(title: '应用信息'),
          const SizedBox(height: AppSpacing.md),
          const _GroupedCard(
            children: [
              _InfoRow(
                title: '应用名称',
                value: '食光机',
              ),
              _InfoRow(
                title: '版本号',
                value: '1.0.0 (1)',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          const _SectionHeader(title: '法律信息'),
          const SizedBox(height: AppSpacing.md),
          _GroupedCard(
            children: [
              _LinkRow(
                title: '隐私政策',
                onTap: () => _showComingSoonSheet(
                  context,
                  title: '隐私政策即将补齐',
                  description: 'Flutter 版当前先对齐关于页结构，正式的隐私政策页面会在后续批次接入。',
                ),
              ),
              _LinkRow(
                title: '服务条款',
                onTap: () => _showComingSoonSheet(
                  context,
                  title: '服务条款即将补齐',
                  description: 'Flutter 版当前先对齐关于页结构，正式的服务条款页面会在后续批次接入。',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.huge * 2),
          Text(
            '© 2025 食光机。保留所有权利。',
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.base),
      child: Text(
        title,
        style: AppTextStyles.title3.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupedCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0) {
        items.add(
          const Divider(
            height: 0.5,
            thickness: 0.5,
            color: AppColors.separator,
            indent: AppSpacing.xxl,
            endIndent: AppSpacing.xxl,
          ),
        );
      }
      items.add(children[index]);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        children: items,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _InfoRow({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseRow(
      title: title,
      trailing: Text(
        value,
        style: AppTextStyles.title2.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _LinkRow({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseRow(
      title: title,
      onTap: onTap,
      trailing: const Icon(
        Icons.open_in_new_rounded,
        color: AppColors.textSecondary,
        size: AppSpacing.xxxl,
      ),
    );
  }
}

class _BaseRow extends StatelessWidget {
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  const _BaseRow({
    required this.title,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title2.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: content,
      ),
    );
  }
}

void _showComingSoonSheet(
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
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxxl,
        AppSpacing.xxxl,
        AppSpacing.xxxl,
        AppSpacing.huge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title3.copyWith(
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
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.cardBg,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
              ),
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('知道了'),
            ),
          ),
        ],
      ),
    ),
  );
}
