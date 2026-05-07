import 'package:flutter/material.dart';
import '../../services/local_db.dart';
import '../../models/user/user_profile.dart';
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
            colors: [Color(0xFFFDB750), Color(0xFFFABD3C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // 顶部图片区域
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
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

                        // 主标题
                        const Text(
                          '轻松进行卡路里追踪',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // 开始按钮
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(27),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                '开始使用',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // 跳过按钮
                        TextButton(
                          onPressed: onSkip,
                          child: Text(
                            '先体验，不填资料',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Colors.black.withOpacity(0.6),
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),

                        // 已有账号？登录
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '已经有账号？',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.black.withOpacity(0.6),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // TODO: 打开登录页
                              },
                              child: const Text(
                                '登录',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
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

              // 调试按钮：重置引导（仅开发模式）
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.black54),
                  onPressed: () {
                    // 清除引导完成标记
                    final profile = LocalDbService.getUserProfile() ?? UserProfile();
                    profile.hasCompletedOnboarding = false;
                    LocalDbService.saveUserProfile(profile);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已重置引导状态')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
