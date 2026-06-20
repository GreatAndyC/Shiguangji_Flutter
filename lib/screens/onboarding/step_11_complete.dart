import 'package:flutter/material.dart';

import '../../config/design_system.dart';

/// Step 11: 全部完成
class Step11Complete extends StatelessWidget {
  static const double _heroSize = AppSpacing.huge * 5 + AppSpacing.xxl;

  final VoidCallback onNext;

  const Step11Complete({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.goldLight.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: _heroSize,
                height: _heroSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.goldLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.thumb_up_rounded,
                  color: AppColors.cardBg,
                  size: AppSpacing.huge * 2 + AppSpacing.xl + AppSpacing.base,
                ),
              ),
              const SizedBox(height: AppSpacing.huge + AppSpacing.base),
              Text(
                '全部完成！',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                '是时候生成您的个性化计划啦！',
                textAlign: TextAlign.center,
                style: AppTextStyles.title1.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: AppSpacing.huge),
              Text(
                '接下来我们会根据您的基础信息，生成更适合您的日常目标与摄入建议。',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.cardBg,
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                    ),
                    shadowColor: AppColors.primary.withValues(alpha: 0.35),
                    elevation: AppSpacing.md,
                  ),
                  child: Text(
                    '生成计划',
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.cardBg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
