import 'package:flutter/material.dart';

import '../../config/design_system.dart';

class SettingsPageScaffold extends StatelessWidget {
  static const double _backLabelFontSize = 18;

  final String title;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onBack;

  const SettingsPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 120,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.base),
          child: TextButton.icon(
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.primary,
              size: 32,
            ),
            label: Text(
              '返回',
              style: AppTextStyles.headline.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w400,
                fontSize: _backLabelFontSize,
              ),
            ),
          ),
        ),
        title: Text(
          title,
          style: AppTextStyles.headline.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        actions: [
          if (trailing != null) trailing!,
          const SizedBox(width: AppSpacing.xl),
        ],
      ),
      body: child,
    );
  }
}
