import 'package:flutter/material.dart';

import '../config/design_system.dart';
import '../models/core/exercise_record.dart';

class HomeExerciseDetailSheet extends StatelessWidget {
  static const double _recordIconBoxSize =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final DateTime date;
  final List<ExerciseRecord> records;

  const HomeExerciseDetailSheet({
    super.key,
    required this.date,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    final totalCalories = records
        .fold<double>(0, (sum, record) => sum + record.caloriesBurned)
        .round();
    final totalMinutes =
        records.fold<int>(0, (sum, record) => sum + record.durationMinutes);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.huge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${date.month}月${date.day}日运动明细',
                        style: AppTextStyles.title3.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.stackXs),
                      Text(
                        '共 ${records.length} 条记录，累计 $totalMinutes 分钟，消耗 $totalCalories kcal。',
                        style: AppTextStyles.subheadline.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: records.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.base),
                itemBuilder: (context, index) {
                  final record = records[index];
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: _recordIconBoxSize,
                          height: _recordIconBoxSize,
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: const Icon(
                            Icons.directions_run,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.base),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.name,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.stackXs),
                              Text(
                                '${record.durationMinutes} 分钟 · ${_formatTime(record.recordedAt)}',
                                style: AppTextStyles.caption1.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.base),
                        Text(
                          '${record.caloriesBurned.toStringAsFixed(0)} kcal',
                          style: AppTextStyles.subheadline.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
