import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Onboarding 通用布局（进度条 + 标题 + 内容 + 继续按钮）
/// 对应 iOS 版 OnboardingLayout.swift
class OnboardingLayout extends StatelessWidget {
  static const double _navButtonSize = AppSpacing.huge + AppSpacing.xl;

  final String title;
  final String? description;
  final double progress; // 0.0 ~ 1.0
  final bool showBack;
  final bool isNextDisabled;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final Widget content;

  const OnboardingLayout({
    super.key,
    required this.title,
    this.description,
    required this.progress,
    this.showBack = true,
    this.isNextDisabled = false,
    this.onBack,
    this.onNext,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final verticalPadding = screenHeight * 0.04;
    final maxContentHeight = screenHeight * 0.58;
    final progressWidth = (screenWidth * 0.6).clamp(200.0, 260.0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warmTint.withValues(alpha: 0.72),
            AppColors.goldLight.withValues(alpha: 0.16),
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
              SizedBox(height: verticalPadding),

              // ─── 顶部导航 + 进度条 ───
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showBack)
                    InkWell(
                      onTap: onBack,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                      child: Container(
                        width: _navButtonSize,
                        height: _navButtonSize,
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.card,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: AppSpacing.lg,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  if (showBack) const SizedBox(width: AppSpacing.base),

                  // 进度条
                  SizedBox(
                    width: progressWidth,
                    child: Container(
                      height: AppSpacing.sm,
                      decoration: BoxDecoration(
                        color: AppColors.separator.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progress.clamp(0.0, 1.0),
                          child: Container(
                            height: AppSpacing.sm,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.goldLight
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // ─── 标题 + 描述 ───
              if (title.isNotEmpty) ...[
                Text(
                  title,
                  style: AppTextStyles.title1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.stackSm),
              ],
              if (description != null) ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Text(
                    description!,
                    style: AppTextStyles.callout.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.stackXs),
              ],

              // ─── 内容区域 ───
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxContentHeight),
                    child: Padding(
                      padding: EdgeInsets.only(top: verticalPadding / 2),
                      child: SingleChildScrollView(
                        child: content,
                      ),
                    ),
                  ),
                ),
              ),

              // ─── 继续按钮 ───
              Padding(
                padding: EdgeInsets.only(bottom: verticalPadding * 1.4),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isNextDisabled ? null : onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isNextDisabled
                          ? AppColors.textSecondary.withValues(alpha: 0.5)
                          : AppColors.primary,
                      foregroundColor: AppColors.cardBg,
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      elevation: isNextDisabled ? 0 : AppSpacing.md,
                      shadowColor: AppColors.primary.withValues(alpha: 0.35),
                    ),
                    child: Text(
                      '继续',
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.cardBg,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
