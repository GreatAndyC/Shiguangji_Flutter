import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';

/// Step 12: 生成中（iOS 风格进度页）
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

enum _GenerationPhase { running, finished }

class _Step12GeneratingState extends State<Step12Generating> {
  static const _items = ['热量', '蛋白质', '碳水化合物', '脂肪', '健康评分'];
  static const _tips = [
    '正在自定义健康计划...',
    '正在应用基础代谢公式...',
    '正在计算营养配额...',
    '正在确定最终结果...',
    '你的专属计划已经准备好了！',
  ];
  static const double _statusDotSize = AppSpacing.xxl + AppSpacing.xl;
  static const double _buttonHeight =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm;

  final Set<int> _completedIndices = <int>{};
  Timer? _timer;
  int _progress = 18;
  _GenerationPhase _phase = _GenerationPhase.running;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAnimation() {
    _timer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_progress < 100) {
        setState(() {
          _progress++;
          final completedCount = ((_progress - 1) / 20).floor().clamp(0, 5);
          for (var i = 0; i < completedCount; i++) {
            _completedIndices.add(i);
          }
        });
        return;
      }

      timer.cancel();
      setState(() {
        _progress = 100;
        _phase = _GenerationPhase.finished;
        _completedIndices.addAll(List<int>.generate(_items.length, (i) => i));
      });
    });
  }

  String get _currentTip {
    final tipIndex = (_progress / 25).floor().clamp(0, _tips.length - 1);
    return _tips[tipIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxxl,
            AppSpacing.xxl,
            AppSpacing.xxxl,
            AppSpacing.xxl,
          ),
          child: Column(
            children: [
              const Spacer(flex: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  '$_progress%',
                  key: ValueKey(_progress),
                  style: AppTextStyles.largeTitle.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: Text(
                  _currentTip,
                  key: ValueKey(_currentTip),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    height: 1.18,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.huge + AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                child: LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.fill.withValues(alpha: 0.45),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.huge + AppSpacing.base),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  children: List.generate(_items.length, (index) {
                    final isDone = _completedIndices.contains(index);
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == _items.length - 1 ? 0 : AppSpacing.xl,
                      ),
                      child: Row(
                        children: [
                          Text(
                            _items[index],
                            style: AppTextStyles.title3.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: _statusDotSize,
                            height: _statusDotSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDone
                                  ? AppColors.success
                                  : Colors.transparent,
                              border: Border.all(
                                color: isDone
                                    ? AppColors.success
                                    : AppColors.separator
                                        .withValues(alpha: 0.45),
                                width: 1.4,
                              ),
                            ),
                            child: isDone
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.cardBg,
                                    size: AppSpacing.xxl + AppSpacing.xs,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const Spacer(flex: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _phase == _GenerationPhase.finished
                    ? SizedBox(
                        key: const ValueKey('continue_button'),
                        width: double.infinity,
                        height: _buttonHeight,
                        child: ElevatedButton(
                          onPressed: widget.onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.cardBg,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                            ),
                          ),
                          child: Text(
                            '继续',
                            style: AppTextStyles.headline.copyWith(
                              color: AppColors.cardBg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
