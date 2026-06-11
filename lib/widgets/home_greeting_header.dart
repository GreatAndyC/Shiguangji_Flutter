import 'package:flutter/material.dart';
import '../config/design_system.dart';

/// 首页问候头部 — 根据时间段显示不同问候语
class HomeGreetingHeader extends StatelessWidget {
  final String userName;

  const HomeGreetingHeader({super.key, this.userName = '朋友'});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return '早上好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        top: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$userName，$_greeting',
            style: AppTextStyles.title1.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '要开始记录今天的“食光之旅”了吗？',
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
