import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Onboarding 通用布局（进度条 + 标题 + 内容 + 继续按钮）
/// 对应 iOS 版 OnboardingLayout.swift
class OnboardingLayout extends StatelessWidget {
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
    final verticalPadding = screenHeight * 0.03;
    final maxContentHeight = screenHeight * 0.56;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0x12FFF7E8), Color(0x10FFF0C2)],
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
                children: [
                  if (showBack)
                    GestureDetector(
                      onTap: onBack,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                        ),
                      ),
                    ),
                  if (showBack) const SizedBox(width: 12),

                  // 进度条
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress.clamp(0.0, 1.0),
                              child: Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      Color(0xFFFFD60A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ─── 标题 + 描述 ───
              if (title.isNotEmpty) ...[
                Text(
                  title,
                  style: AppTextStyles.title2.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                    height: 1.05,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              if (description != null) ...[
                Text(
                  description!,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
              ],

              // ─── 内容区域 ───
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxContentHeight),
                    child: SingleChildScrollView(
                      child: content,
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
                          ? Colors.grey.withValues(alpha: 0.5)
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      elevation: isNextDisabled ? 0 : 10,
                      shadowColor: AppColors.primary.withValues(alpha: 0.35),
                    ),
                    child: const Text(
                      '继续',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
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
