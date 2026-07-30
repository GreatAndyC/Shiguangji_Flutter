import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/stats_viewmodel.dart';
import '../../widgets/page_state_views.dart';

class StatsScreen extends ConsumerWidget {
  static const double _topSafeGap = AppSpacing.xxl;

  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsViewModelProvider);
    final viewModel = ref.read(statsViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: switch (state.status) {
        StatsPageStatus.loading => const SafeArea(child: AppLoadingView()),
        StatsPageStatus.error => SafeArea(
            child: AppErrorView(
              message: state.errorMessage ?? '统计数据加载失败',
              onRetry: viewModel.load,
            ),
          ),
        _ => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                0,
                AppSpacing.pageHorizontal,
                120,
              ),
              children: [
                const SafeArea(
                  bottom: false,
                  child: SizedBox(height: _topSafeGap),
                ),
                const SizedBox(height: AppSpacing.xl),
                _StatsBoard(
                  bmiValue: state.bmiValue,
                  bmiLabel: state.bmiLabel,
                  distanceToTargetKg: state.distanceToTargetKg,
                  basalMetabolism: state.basalMetabolism,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                Row(
                  children: [
                    Text(
                      '体重趋势',
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    _RangeSegmentedControl(
                      selectedRange: state.selectedRange,
                      onSelected: viewModel.updateRange,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                _WeightTrendCard(
                  points: state.visibleTrendPoints,
                  selectedRange: state.selectedRange,
                  currentWeightKg: state.currentWeightKg,
                  trendDeltaKg: state.trendDeltaKg,
                ),
                if (state.errorMessage != null &&
                    state.status == StatsPageStatus.error) ...[
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  AppInlineErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
      },
    );
  }
}

class _StatsBoard extends StatelessWidget {
  final double bmiValue;
  final String bmiLabel;
  final double distanceToTargetKg;
  final int basalMetabolism;

  const _StatsBoard({
    required this.bmiValue,
    required this.bmiLabel,
    required this.distanceToTargetKg,
    required this.basalMetabolism,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BoardMetricCard(
            icon: Icons.health_and_safety,
            iconColor: AppColors.success,
            title: 'BMI 指数',
            value: bmiValue <= 0 ? '--' : bmiValue.toStringAsFixed(1),
            footer: bmiLabel,
            footerColor: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        Expanded(
          child: _BoardMetricCard(
            icon: Icons.flag,
            iconColor: AppColors.premium,
            title: '距目标',
            value: distanceToTargetKg <= 0
                ? '0.0'
                : distanceToTargetKg.toStringAsFixed(1),
            footer: 'kg',
            footerColor: AppColors.premium,
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        Expanded(
          child: _BoardMetricCard(
            icon: Icons.local_fire_department,
            iconColor: AppColors.danger,
            title: '基础代谢',
            value: basalMetabolism <= 0 ? '--' : '$basalMetabolism',
            footer: 'kcal',
            footerColor: AppColors.danger,
          ),
        ),
      ],
    );
  }
}

class _BoardMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String footer;
  final Color footerColor;

  const _BoardMetricCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.footer,
    required this.footerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: AppSpacing.base),
              const SizedBox(width: AppSpacing.stackSm),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            value,
            style: AppTextStyles.title3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.stackSm),
          Text(
            footer,
            style: AppTextStyles.caption1.copyWith(
              color: footerColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeSegmentedControl extends StatelessWidget {
  final StatsTimeRange selectedRange;
  final ValueChanged<StatsTimeRange> onSelected;

  const _RangeSegmentedControl({
    required this.selectedRange,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.stackSm),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final range in StatsTimeRange.values)
            _RangeSegmentCell(
              range: range,
              isSelected: range == selectedRange,
              onTap: () => onSelected(range),
            ),
        ],
      ),
    );
  }
}

class _RangeSegmentCell extends StatelessWidget {
  static const double _cellWidth =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final StatsTimeRange range;
  final bool isSelected;
  final VoidCallback onTap;

  const _RangeSegmentCell({
    required this.range,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        right: range == StatsTimeRange.all ? 0 : AppSpacing.stackSm,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Ink(
          width: _cellWidth,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.cardBg : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Text(
            _rangeLabel(range),
            textAlign: TextAlign.center,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightTrendCard extends StatelessWidget {
  static const double _headlineFontSize = 28;
  static const double _trendPillRadius = AppSpacing.sm;
  static const double _chartHeight = 300;
  static const double _yAxisWidth =
      AppSpacing.huge + AppSpacing.base - AppSpacing.stackXs;
  static const double _xAxisHeight = AppSpacing.xxl + AppSpacing.sm;

  final List<WeightTrendPoint> points;
  final StatsTimeRange selectedRange;
  final double currentWeightKg;
  final double trendDeltaKg;

  const _WeightTrendCard({
    required this.points,
    required this.selectedRange,
    required this.currentWeightKg,
    required this.trendDeltaKg,
  });

  @override
  Widget build(BuildContext context) {
    final domain = _weightDomain(points);
    final xAxisLabels = _xAxisLabels(points, selectedRange);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    points.isEmpty ? '暂无数据' : '最新体重',
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.stackSm),
                  if (points.isNotEmpty)
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: currentWeightKg.toStringAsFixed(1),
                            style: AppTextStyles.title1.copyWith(
                              fontSize: _headlineFontSize,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text: ' kg',
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const Spacer(),
              if (points.length >= 2)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.stackSm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(_trendPillRadius),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _trendIcon(trendDeltaKg),
                        color: _trendColor(trendDeltaKg),
                        size: AppSpacing.base,
                      ),
                      const SizedBox(width: AppSpacing.stackSm),
                      Text(
                        '${trendDeltaKg >= 0 ? '+' : ''}${trendDeltaKg.toStringAsFixed(1)} kg',
                        style: AppTextStyles.caption1.copyWith(
                          color: _trendColor(trendDeltaKg),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: _chartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _yAxisWidth,
                  child: _YAxisLabels(domain: domain),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _WeightTrendPainter(
                            points: points,
                            domain: domain,
                            yTickCount: 3,
                            xTickCount: math.max(2, xAxisLabels.length),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      SizedBox(
                        height: _xAxisHeight,
                        child: Row(
                          children: xAxisLabels.map((label) {
                            return Expanded(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.title3.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _YAxisLabels extends StatelessWidget {
  final _WeightDomain domain;

  const _YAxisLabels({
    required this.domain,
  });

  @override
  Widget build(BuildContext context) {
    final top = domain.maxWeight.round();
    final middle = ((domain.maxWeight + domain.minWeight) / 2).round();
    final bottom = domain.minWeight.round();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _axisLabel('$top'),
        _axisLabel('$middle'),
        _axisLabel('$bottom'),
      ],
    );
  }

  Widget _axisLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.title3.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  final List<WeightTrendPoint> points;
  final _WeightDomain domain;
  final int yTickCount;
  final int xTickCount;

  const _WeightTrendPainter({
    required this.points,
    required this.domain,
    required this.yTickCount,
    required this.xTickCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizontalPaint = Paint()
      ..color = AppColors.separator.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    final verticalPaint = Paint()
      ..color = AppColors.separator.withValues(alpha: 0.8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final dashedPath = Path();
    final yStep = size.height / (yTickCount - 1);
    for (var i = 0; i < yTickCount; i++) {
      final y = i * yStep;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), horizontalPaint);
    }

    final xStep = size.width / (xTickCount - 1);
    for (var i = 0; i < xTickCount; i++) {
      final x = i * xStep;
      dashedPath.reset();
      var cursor = 0.0;
      while (cursor < size.height) {
        dashedPath.moveTo(x, cursor);
        dashedPath.lineTo(x, math.min(cursor + 6, size.height));
        cursor += 12;
      }
      canvas.drawPath(dashedPath, verticalPaint);
    }

    if (points.isEmpty) {
      return;
    }

    final linePath = Path();
    final fillPath = Path();
    final spots = <Offset>[];
    final denominator = math.max(1, points.length - 1);

    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final x =
          denominator == 0 ? size.width / 2 : size.width * index / denominator;
      final ratio = (point.weight - domain.minWeight) /
          math.max(0.0001, domain.maxWeight - domain.minWeight);
      final y = size.height - (ratio * size.height);
      final spot = Offset(x, y);
      spots.add(spot);

      if (index == 0) {
        linePath.moveTo(spot.dx, spot.dy);
        fillPath.moveTo(spot.dx, size.height);
        fillPath.lineTo(spot.dx, spot.dy);
      } else {
        linePath.lineTo(spot.dx, spot.dy);
        fillPath.lineTo(spot.dx, spot.dy);
      }
    }

    fillPath.lineTo(spots.last.dx, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.18),
          AppColors.primary.withValues(alpha: 0.02),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.primaryLight, AppColors.primary],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    final pointFill = Paint()..color = AppColors.cardBg;
    final pointStroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final spot in spots) {
      canvas.drawCircle(spot, 5, pointFill);
      canvas.drawCircle(spot, 5, pointStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.domain != domain ||
        oldDelegate.xTickCount != xTickCount;
  }
}

class _WeightDomain {
  final double minWeight;
  final double maxWeight;

  const _WeightDomain({
    required this.minWeight,
    required this.maxWeight,
  });

  @override
  bool operator ==(Object other) {
    return other is _WeightDomain &&
        other.minWeight == minWeight &&
        other.maxWeight == maxWeight;
  }

  @override
  int get hashCode => Object.hash(minWeight, maxWeight);
}

_WeightDomain _weightDomain(List<WeightTrendPoint> points) {
  if (points.isEmpty) {
    return const _WeightDomain(minWeight: 50, maxWeight: 100);
  }

  final weights = points.map((point) => point.weight).toList();
  final minWeight = weights.reduce(math.min);
  final maxWeight = weights.reduce(math.max);
  final range = maxWeight - minWeight;
  final lowerPadding = math.max(range * 0.2, 2);
  final upperPadding = math.max(range * 0.3, 5);

  return _WeightDomain(
    minWeight: minWeight - lowerPadding,
    maxWeight: maxWeight + upperPadding,
  );
}

List<String> _xAxisLabels(
  List<WeightTrendPoint> points,
  StatsTimeRange range,
) {
  if (points.isEmpty) {
    return switch (range) {
      StatsTimeRange.week => const ['-6天', '-4天', '-2天', '今天'],
      StatsTimeRange.month => const ['月初', '月中', '本周', '今天'],
      StatsTimeRange.year => const ['去年', '春', '夏', '秋', '冬'],
      StatsTimeRange.all => const ['最早', '', '', '最近'],
    };
  }

  final ticks = switch (range) {
    StatsTimeRange.week => 4,
    StatsTimeRange.month => 6,
    StatsTimeRange.year => 6,
    StatsTimeRange.all => 6,
  };
  final labels = <String>[];
  for (var index = 0; index < ticks; index++) {
    final pointIndex = points.length == 1
        ? 0
        : ((points.length - 1) * index / (ticks - 1)).round();
    final point = points[pointIndex];
    labels.add(_dateLabel(point.date, range));
  }
  return labels;
}

String _dateLabel(DateTime date, StatsTimeRange range) {
  switch (range) {
    case StatsTimeRange.week:
    case StatsTimeRange.month:
      return '${date.month}/${date.day}';
    case StatsTimeRange.year:
    case StatsTimeRange.all:
      return '${date.month}/${date.day}';
  }
}

String _rangeLabel(StatsTimeRange range) {
  switch (range) {
    case StatsTimeRange.week:
      return '周';
    case StatsTimeRange.month:
      return '月';
    case StatsTimeRange.year:
      return '年';
    case StatsTimeRange.all:
      return '全部';
  }
}

IconData _trendIcon(double delta) {
  if (delta > 0) {
    return Icons.arrow_upward;
  }
  if (delta < 0) {
    return Icons.arrow_downward;
  }
  return Icons.arrow_forward;
}

Color _trendColor(double delta) {
  if (delta > 0) {
    return AppColors.danger;
  }
  if (delta < 0) {
    return AppColors.success;
  }
  return AppColors.textSecondary;
}
