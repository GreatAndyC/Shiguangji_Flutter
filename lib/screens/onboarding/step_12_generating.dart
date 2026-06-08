import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';

/// Step 12: 生成中（动画进度条 + 逐项打勾）
class Step12Generating extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onNext;

  const Step12Generating({
    super.key,
    required this.profile,
    required this.onNext,
  });

  @override
  State<Step12Generating> createState() => _Step12GeneratingState();
}

class _Step12GeneratingState extends State<Step12Generating> {
  int _progress = 1;
  final List<bool> _showChecks = List.filled(5, false);
  bool _isFinished = false;
  Timer? _timer;

  static const _items = ['热量', '蛋白质', '碳水化合物', '脂肪', '健康评分'];
  static const _tips = [
    '正在自定义健康计划...',
    '正在应用基础代谢公式...',
    '正在计算营养配额...',
    '正在确定最终结果...',
    '你的专属计划已经准备好了！',
  ];

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() {
    _timer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (_progress < 100) {
        setState(() {
          _progress++;
          // 每 20% 打一个勾
          final checkIndex = (_progress / 20).floor() - 1;
          if (checkIndex >= 0 && checkIndex < 5 && !_showChecks[checkIndex]) {
            _showChecks[checkIndex] = true;
          }
        });
      } else {
        timer.cancel();
        setState(() => _isFinished = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _currentTip {
    final tipIndex = (_progress / 25).floor().clamp(0, _tips.length - 1);
    return _tips[tipIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Spacer(),

              // 百分比
              Text(
                '$_progress%',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 20),

              // 提示文字
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  _currentTip,
                  key: ValueKey(_currentTip),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 30),

              // 黄色进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),

              const SizedBox(height: 40),

              // 打勾列表
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.fill,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 2),
                  ],
                ),
                child: Column(
                  children: List.generate(5, (i) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Text(
                            _items[i],
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                          const Spacer(),
                          if (_showChecks[i])
                            const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                          else
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 30),

              // 完成后显示按钮
              if (_isFinished)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                    child: const Text('查看我的计划', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
