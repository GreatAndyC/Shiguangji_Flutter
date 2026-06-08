import 'package:flutter/material.dart';

import '../config/design_system.dart';

class RecordDateTimeTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const RecordDateTimeTile({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.fill.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            ),
            const Spacer(),
            Text(
              value,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

Future<void> pickRecordDateTime(
  BuildContext context, {
  required DateTime initialValue,
  required ValueChanged<DateTime> onSelected,
}) async {
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: initialValue,
    firstDate: DateTime(2020),
    lastDate: DateTime.now(),
  );
  if (pickedDate == null || !context.mounted) return;

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialValue),
  );
  if (pickedTime == null) return;

  onSelected(
    DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    ),
  );
}

String formatRecordDateTime(DateTime dateTime) {
  return '${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}
