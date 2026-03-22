import 'package:flutter/material.dart';

// MARK: - Nutrient Pill
/// 用于显示单个营养素的紧凑视图
class NutrientPill extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const NutrientPill({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$label $unit',
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Nutrient Mini Label
/// 用于餐品创建页面的紧凑营养素显示
class NutrientMiniLabel extends StatelessWidget {
  final String name;
  final String value;
  final String percent;

  const NutrientMiniLabel({
    super.key,
    required this.name,
    required this.value,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    if (name == '蛋白') {
      dotColor = Colors.blue;
    } else if (name == '脂肪') {
      dotColor = Colors.yellow;
    } else {
      dotColor = Colors.green;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(name, style: const TextStyle(fontSize: 11)),
            Text(' $percent', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
