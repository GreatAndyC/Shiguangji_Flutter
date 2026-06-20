import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/design_system.dart';

final NumberFormat _numberFormat = NumberFormat('#,##0');

String _formatNumber(int value) => _numberFormat.format(value);

/// 热量汇总卡片 — 环形进度 + 三大营养素
class SummaryCard extends StatelessWidget {
  final int consumedCalories;
  final int goalCalories;
  final int burnedCalories;
  final int consumedCarbs;
  final int consumedProtein;
  final int consumedFat;
  final int targetCarbs;
  final int targetProtein;
  final int targetFat;

  const SummaryCard({
    super.key,
    this.consumedCalories = 0,
    this.goalCalories = 2000,
    this.burnedCalories = 0,
    this.consumedCarbs = 0,
    this.consumedProtein = 0,
    this.consumedFat = 0,
    this.targetCarbs = 250,
    this.targetProtein = 100,
    this.targetFat = 67,
  });

  int get _remaining => goalCalories - consumedCalories + burnedCalories;
  bool get _isOverflow => consumedCalories > goalCalories;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: BoxDecoration(
          color: AppColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Column(
          children: [
            // 顶部：剩余热量 + 热量环
            Row(
              children: [
                // 左侧
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今日剩余',
                        style: AppTextStyles.caption1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _formatNumber(_remaining),
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w700,
                              color: _remaining < 0
                                  ? AppColors.danger
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'KCAL',
                            style: AppTextStyles.caption2.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.stackSm),
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department,
                            size: 12,
                            color: _isOverflow
                                ? AppColors.danger
                                : AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '摄入 ${_formatNumber(consumedCalories)}',
                            style: AppTextStyles.caption2.copyWith(
                              fontSize: 11,
                              color: _isOverflow
                                  ? AppColors.danger
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Text('·',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                          const SizedBox(width: AppSpacing.sm),
                          const Icon(Icons.directions_run,
                              size: 12, color: AppColors.success),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '消耗 ${_formatNumber(burnedCalories)}',
                            style: AppTextStyles.caption2.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 右侧：热量环
                SizedBox(
                  width: 90,
                  height: 90,
                  child: _CalorieRing(
                    consumed: consumedCalories,
                    goal: goalCalories,
                    isOverflow: _isOverflow,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.xl),

            // 三大营养素
            Row(
              children: [
                Expanded(
                  child: _MacroNutrientBar(
                    name: '碳水',
                    consumed: consumedCarbs,
                    target: targetCarbs,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: _MacroNutrientBar(
                    name: '蛋白质',
                    consumed: consumedProtein,
                    target: targetProtein,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: _MacroNutrientBar(
                    name: '脂肪',
                    consumed: consumedFat,
                    target: targetFat,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 环形热量进度
class _CalorieRing extends StatelessWidget {
  final int consumed;
  final int goal;
  final bool isOverflow;

  const _CalorieRing({
    required this.consumed,
    required this.goal,
    required this.isOverflow,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? min(consumed / goal, 1.0) : 0.0;

    return CustomPaint(
      size: const Size(90, 90),
      painter: _RingPainter(
        progress: progress,
        isOverflow: isOverflow,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatNumber(consumed),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isOverflow ? AppColors.danger : AppColors.textPrimary,
              ),
            ),
            Text(
              '/ ${_formatNumber(goal)}',
              style: AppTextStyles.caption2.copyWith(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final bool isOverflow;

  _RingPainter({
    required this.progress,
    required this.isOverflow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    // 背景环
    final bgPaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, bgPaint);

    // 进度环
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: 3 * pi / 2,
        colors: isOverflow
            ? [AppColors.danger, AppColors.danger.withValues(alpha: 0.7)]
            : [AppColors.primary, AppColors.warning],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );

    if (progress > 0) {
      canvas.drawShadow(
        Path()
          ..addArc(Rect.fromCircle(center: center, radius: radius), -pi / 2,
              2 * pi * progress),
        (isOverflow ? AppColors.danger : AppColors.primary)
            .withValues(alpha: 0.3),
        5,
        false,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.isOverflow != isOverflow;
}

/// 营养素进度条
class _MacroNutrientBar extends StatelessWidget {
  final String name;
  final int consumed;
  final int target;
  final Color color;

  const _MacroNutrientBar({
    required this.name,
    required this.consumed,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isOverflow = consumed > target;
    final progress = target > 0 ? min(consumed / target, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 名称 + 推荐
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                name,
                style: AppTextStyles.caption2.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '推荐 ${_formatNumber(target)}',
                style: AppTextStyles.caption2.copyWith(
                  fontSize: 8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // 进度条
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // 数值
          Row(
            children: [
              if (isOverflow)
                Icon(Icons.warning_amber_rounded,
                    size: 8, color: AppColors.danger),
              const Spacer(),
              Text(
                '${_formatNumber(consumed)} / ${_formatNumber(target)} g',
                style: AppTextStyles.caption2.copyWith(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
