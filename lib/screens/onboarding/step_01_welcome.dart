import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Step 1: 欢迎页（全屏渐变，不用 OnboardingLayout）
class Step01Welcome extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const Step01Welcome({super.key, required this.onNext, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xE6FF9500), Color(0xCCFFD60A)], // orange 0.9, yellow 0.8
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // 顶部图片（占 65% 高度）
          Expanded(
            flex: 65,
            child: Image.asset(
              'assets/images/cover_food.png',
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primary.withOpacity(0.3),
                child: const Center(
                  child: Icon(Icons.restaurant, size: 80, color: Colors.white54),
                ),
              ),
            ),
          ),

          const Spacer(),

          // 主标题
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              '轻松进行卡路里追踪',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 20),

          // 开始按钮
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                  shadowColor: Colors.black.withOpacity(0.3),
                  elevation: 8,
                ),
                child: const Text(
                  '开始使用',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),

          // 跳过按钮
          TextButton(
            onPressed: onSkip,
            child: Text(
              '先体验，不填资料',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black.withOpacity(0.6),
              ),
            ),
          ),

          // 已有账号？登录
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '已经有账号？',
                style: TextStyle(fontSize: 15, color: Colors.black.withOpacity(0.6)),
              ),
              GestureDetector(
                onTap: () {
                  // TODO: 打开登录页
                },
                child: const Text(
                  '登录',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
