import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Step 1: 欢迎页（全屏渐变，不用 OnboardingLayout）
class Step01Welcome extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const Step01Welcome({super.key, required this.onNext, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryLight, AppColors.primary],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部图片区域
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Image.asset(
                    'assets/images/cover_food.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // 底部内容区域
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Text(
                      '轻松进行卡路里追踪',
                      style: AppTextStyles.title2.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.huge),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.huge,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textPrimary,
                            foregroundColor: AppColors.cardBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            '开始使用',
                            style: AppTextStyles.headline.copyWith(
                              color: AppColors.cardBg,
                            ),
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
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.stackSm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '已经有账号？',
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.textPrimary.withValues(alpha: 0.6),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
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
                                  padding:
                                      const EdgeInsets.all(AppSpacing.xxxl),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '登录功能即将开放',
                                        style: AppTextStyles.title3.copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.base),
                                      Text(
                                        '当前版本先把饮食记录和计划体验打磨完整，账号同步会在后续版本接入。',
                                        style:
                                            AppTextStyles.subheadline.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          child: Text(
                            '登录',
                            style: AppTextStyles.subheadline.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
