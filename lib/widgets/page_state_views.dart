import 'package:flutter/material.dart';

import '../config/design_system.dart';

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class AppErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function()? onRetry;

  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Text('重新加载'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppEmptyView extends StatelessWidget {
  static const double _topSpacerHeight =
      AppSpacing.huge * 3 + AppSpacing.xxl + AppSpacing.base;

  final IconData icon;
  final String title;
  final String description;
  final Future<void> Function()? onRefresh;

  const AppEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      children: [
        const SizedBox(height: _topSpacerHeight),
        Icon(
          icon,
          size: AppSpacing.huge * 2,
          color: AppColors.textSecondary.withValues(alpha: 0.6),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.headline.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          description,
          textAlign: TextAlign.center,
          style: AppTextStyles.subheadline.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );

    if (onRefresh == null) {
      return content;
    }

    return RefreshIndicator(
      onRefresh: onRefresh!,
      child: content,
    );
  }
}

class AppInlineErrorBanner extends StatelessWidget {
  final String message;

  const AppInlineErrorBanner({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
