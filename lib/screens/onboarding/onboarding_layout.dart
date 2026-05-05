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
    final verticalPadding = screenHeight * 0.04;
    final maxContentHeight = screenHeight * 0.58;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0x1AFF9500), Color(0x1AFFD60A)], // orange/yellow opacity 0.1
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30),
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
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2),
                          ],
                        ),
                        child: const Icon(Icons.chevron_left, size: 18),
                      ),
                    ),
                  if (showBack) const SizedBox(width: 12),

                  // 进度条
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final totalWidth = constraints.maxWidth;
                        return Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress.clamp(0.0, 1.0),
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.primary, Color(0xFFFFD60A)],
                                  ),
                                  borderRadius: BorderRadius.circular(3),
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

              const SizedBox(height: 20),

              // ─── 标题 + 描述 ───
              if (title.isNotEmpty) ...[
                Text(
                  title,
                  style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
              ],
              if (description != null) ...[
                Text(
                  description!,
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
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
                padding: EdgeInsets.only(bottom: verticalPadding * 1.5),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isNextDisabled ? null : onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isNextDisabled
                          ? Colors.grey.withOpacity(0.5)
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      elevation: isNextDisabled ? 0 : 8,
                      shadowColor: AppColors.primary.withOpacity(0.4),
                    ),
                    child: const Text(
                      '继续',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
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
