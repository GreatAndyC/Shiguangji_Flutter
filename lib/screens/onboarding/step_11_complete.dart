import 'package:flutter/material.dart';
import '../../config/design_system.dart';

/// Step 11: 全部完成
class Step11Complete extends StatelessWidget {
  final VoidCallback onNext;

  const Step11Complete({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0x4DFF9500), Color(0x4DFFD60A)], // 0.3 opacity
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              const Text(
                '全部完成！',
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),

              const Text(
                '是时候生成您的个性化计划啦！',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // 生成计划按钮
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    shadowColor: AppColors.primary.withValues(alpha: 0.4),
                    elevation: 8,
                  ),
                  child: const Text(
                    '生成计划',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
