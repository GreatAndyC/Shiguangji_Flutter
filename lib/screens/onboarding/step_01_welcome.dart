import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Step 1: 欢迎页（全屏渐变，不用 OnboardingLayout）
class Step01Welcome extends StatelessWidget {
  static const double _primaryButtonHeight =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.base;

  final VoidCallback onNext;
  final VoidCallback onSkip;

  const Step01Welcome({super.key, required this.onNext, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Container(
        color: AppColors.primaryLight,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.sm,
                  AppSpacing.xxl,
                  AppSpacing.base,
                ),
                child: Row(
                  children: [
                    const Spacer(),
                    _LanguageChip(onTap: () {
                      showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: AppColors.cardBg,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppSpacing.radiusXxl),
                          ),
                        ),
                        builder: (context) {
                          return Padding(
                            padding: const EdgeInsets.all(AppSpacing.xxxl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '语言设置即将开放',
                                  style: AppTextStyles.title3.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.base),
                                Text(
                                  '当前版本先对齐欢迎页结构，后续会补齐语言切换能力。',
                                  style: AppTextStyles.subheadline.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                flex: 58,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: size.width * 0.78,
                        maxHeight: size.height * 0.6,
                      ),
                      child: Image.asset(
                        'assets/images/cover_food.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 42,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxxl,
                    AppSpacing.xxl,
                    AppSpacing.xxxl,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    children: [
                      const Spacer(),
                      Text(
                        '轻松进行卡路里追踪',
                        style: AppTextStyles.title2.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      SizedBox(
                        width: double.infinity,
                        height: _primaryButtonHeight,
                        child: ElevatedButton(
                          onPressed: onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textPrimary,
                            foregroundColor: AppColors.cardBg,
                            shadowColor:
                                AppColors.textPrimary.withValues(alpha: 0.18),
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull,
                              ),
                            ),
                          ),
                          child: Text(
                            '开始使用',
                            style: AppTextStyles.headline.copyWith(
                              color: AppColors.cardBg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      TextButton(
                        onPressed: onSkip,
                        child: Text(
                          '先体验，不填资料',
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.textPrimary.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.textPrimary.withValues(alpha: 0.6),
                          ),
                          children: [
                            const TextSpan(text: '已经有账号？'),
                            TextSpan(
                              text: '登录',
                              style: AppTextStyles.subheadline.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                    ],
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

class _LanguageChip extends StatelessWidget {
  final VoidCallback onTap;

  const _LanguageChip({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language_rounded,
              size: AppSpacing.xl,
              color: Colors.white,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '跟随系统',
              style: AppTextStyles.headline.copyWith(
                color: AppColors.cardBg,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: AppSpacing.xl + 2,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
