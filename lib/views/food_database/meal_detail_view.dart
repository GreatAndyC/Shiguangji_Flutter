import 'package:flutter/material.dart';

// MARK: - Meal Detail View
class MealDetailView extends StatelessWidget {
  final String name;
  final String? notes;
  final int totalCalories;
  final double totalProtein;
  final double totalFat;
  final double totalCarbs;
  final String? imageData;
  final List<MealFoodItem> foods;
  final VoidCallback onAdd;
  final VoidCallback? onDelete;

  const MealDetailView({
    super.key,
    required this.name,
    this.notes,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalFat,
    required this.totalCarbs,
    this.imageData,
    required this.foods,
    required this.onAdd,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 顶部图片区域
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: imageData != null
                  ? Image.asset(
                      imageData!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                    )
                  : _buildPlaceholderImage(),
            ),
          ),
          // 内容
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题信息
                  Text(
                    name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  if (notes != null && notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      notes!,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // 营养概览
                  Row(
                    children: [
                      Expanded(
                        child: NutrientPill(
                          label: '热量',
                          value: '$totalCalories',
                          unit: 'kcal',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: NutrientPill(
                          label: '蛋白',
                          value: totalProtein.toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: NutrientPill(
                          label: '脂肪',
                          value: totalFat.toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.yellow,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: NutrientPill(
                          label: '碳水',
                          value: totalCarbs.toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // 食物列表
                  Text(
                    '包含食物 (${foods.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...foods.map((item) => MealFoodRowView(item: item)),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('添加到记录', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.teal.withOpacity(0.1),
      child: Center(
        child: Icon(
          Icons.fastfood,
          size: 80,
          color: Colors.teal.withOpacity(0.5),
        ),
      ),
    );
  }
}

// MARK: - Meal Food Row View
class MealFoodRowView extends StatelessWidget {
  final MealFoodItem item;

  const MealFoodRowView({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 缩略图
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
            ),
            child: item.imageData != null
                ? ClipOval(
                    child: Image.asset(
                      item.imageData!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(),
                    ),
                  )
                : _buildPlaceholder(),
          ),
          const SizedBox(width: 12),
          // 食物信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.foodName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity.toInt()}g · ${item.calories} kcal',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        item.foodName.isNotEmpty ? item.foodName[0] : '?',
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

// MARK: - Nutrient Pill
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
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// MARK: - Meal Food Item
class MealFoodItem {
  final String id;
  final String foodName;
  final double quantity;
  final int calories;
  final String? imageData;
  final String? imageId;
  final bool isOfficial;

  const MealFoodItem({
    required this.id,
    required this.foodName,
    required this.quantity,
    required this.calories,
    this.imageData,
    this.imageId,
    this.isOfficial = false,
  });
}
