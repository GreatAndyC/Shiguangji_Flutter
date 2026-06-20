import 'package:flutter/material.dart';

import '../config/design_system.dart';

/// 通用食物记录卡片组件
class FoodRecordCard extends StatelessWidget {
  final String name;
  final double calories;
  final DateTime time;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const FoodRecordCard({
    super.key,
    required this.name,
    required this.calories,
    required this.time,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.stackSm,
      ),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.restaurant),
        ),
        title: Text(name),
        subtitle: Text('${calories.toStringAsFixed(0)} kcal'),
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

/// 热量汇总圆环
class CalorieRing extends StatelessWidget {
  static const double _ringSize =
      AppSpacing.huge * 3 + AppSpacing.xxl + AppSpacing.base;

  final double consumed;
  final double target;

  const CalorieRing({
    super.key,
    required this.consumed,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (consumed / target).clamp(0.0, 1.0);
    return SizedBox(
      width: _ringSize,
      height: _ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: AppSpacing.md,
            backgroundColor: AppColors.fill,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                consumed.toStringAsFixed(0),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                '/ ${target.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
