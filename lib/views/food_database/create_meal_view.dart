import 'package:flutter/material.dart';

// MARK: - 创建餐品视图
class CreateMealView extends StatefulWidget {
  final VoidCallback onDismiss;
  final List<SelectedFoodItem> Function(List<SelectedFoodItem>) onSave;

  const CreateMealView({
    super.key,
    required this.onDismiss,
    required this.onSave,
  });

  @override
  State<CreateMealView> createState() => _CreateMealViewState();
}

class _CreateMealViewState extends State<CreateMealView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final List<SelectedFoodItem> _mealFoods = [];
  dynamic _selectedImage;

  double get totalCalories =>
      _mealFoods.fold(0, (sum, item) => sum + item.calories);

  double get totalProtein =>
      _mealFoods.fold(0, (sum, item) => sum + item.protein);

  double get totalFat =>
      _mealFoods.fold(0, (sum, item) => sum + item.fat);

  double get totalCarbs =>
      _mealFoods.fold(0, (sum, item) => sum + item.carbs);

  String get proteinPercent {
    final total = totalProtein + totalFat + totalCarbs;
    if (total == 0) return '--%';
    return '${(totalProtein / total * 100).toStringAsFixed(0)}%';
  }

  String get fatPercent {
    final total = totalProtein + totalFat + totalCarbs;
    if (total == 0) return '--%';
    return '${(totalFat / total * 100).toStringAsFixed(0)}%';
  }

  String get carbsPercent {
    final total = totalProtein + totalFat + totalCarbs;
    if (total == 0) return '--%';
    return '${(totalCarbs / total * 100).toStringAsFixed(0)}%';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('创建餐品'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: widget.onDismiss,
        ),
        actions: [
          TextButton(
            onPressed: _nameController.text.isEmpty ? null : _saveMeal,
            child: const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 基础信息区
            _buildSection(
              title: '基础信息',
              child: Column(
                children: [
                  _buildNameRow(),
                  const Divider(height: 1),
                  _buildImageRow(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // 食物列表区
            _buildSection(
              title: '食物列表',
              trailing: IconButton(
                icon: const Icon(Icons.add, color: Colors.teal),
                onPressed: () => _navigateToFoodSearch(),
              ),
              child: _mealFoods.isEmpty ? _buildEmptyFoodsState() : _buildFoodsList(),
            ),
            const SizedBox(height: 20),
            // 营养汇总
            _buildNutritionSummary(),
            const SizedBox(height: 20),
            // 备注
            _buildSection(
              title: '备注',
              child: TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: '添加备注...',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              if (trailing != null) ...[const Spacer(), trailing],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildNameRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Text('名称', style: TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          SizedBox(
            width: 200,
            child: TextField(
              controller: _nameController,
              textAlign: TextAlign.end,
              decoration: const InputDecoration(
                hintText: '必填',
                border: InputBorder.none,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Text('图片', style: TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          GestureDetector(
            onTap: _showImagePicker,
            child: _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.memory(
                      _selectedImage,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Row(
                    children: [
                      Icon(Icons.camera_alt, color: Colors.grey, size: 20),
                      Icon(Icons.chevron_right, color: Colors.grey, size: 16),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFoodsState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          Icon(Icons.shopping_bag, size: 40, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 12),
          const Text('暂无内容', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('点击右上角 + 添加食物', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFoodsList() {
    return Column(
      children: _mealFoods.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Column(
          children: [
            if (index > 0) const Divider(height: 1, indent: 52),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[200],
                    child: Text(
                      item.food.nameCn.isNotEmpty ? item.food.nameCn[0] : '?',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.food.nameCn, style: const TextStyle(fontWeight: FontWeight.w500)),
                        Text(
                          '${item.quantity.toInt()}g · ${item.calories} kcal',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: Colors.red.withOpacity(0.7)),
                    onPressed: () => _removeFood(index),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildNutritionSummary() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_fire_department, color: Colors.orange),
              const SizedBox(width: 4),
              Text(
                totalCalories.toStringAsFixed(1),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              const Text('kcal', style: TextStyle(color: Colors.grey)),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: _NutrientMiniLabel(name: '蛋白', value: '${totalProtein.toStringAsFixed(1)}g', percent: proteinPercent),
              ),
              Expanded(
                child: _NutrientMiniLabel(name: '脂肪', value: '${totalFat.toStringAsFixed(1)}g', percent: fatPercent),
              ),
              Expanded(
                child: _NutrientMiniLabel(name: '碳水', value: '${totalCarbs.toStringAsFixed(1)}g', percent: carbsPercent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showImagePicker() {
    // TODO: 显示图片选择器
  }

  void _navigateToFoodSearch() {
    // TODO: 导航到食物搜索页面
  }

  void _removeFood(int index) {
    setState(() {
      _mealFoods.removeAt(index);
    });
  }

  void _saveMeal() {
    if (_nameController.text.isEmpty) return;
    // TODO: 保存餐品
    widget.onDismiss();
  }
}

// MARK: - Nutrient Mini Label
class _NutrientMiniLabel extends StatelessWidget {
  final String name;
  final String value;
  final String percent;

  const _NutrientMiniLabel({
    required this.name,
    required this.value,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(name, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(percent, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

// MARK: - Food Library Item
class FoodLibraryItem {
  final String id;
  final String nameCn;
  final String nameEn;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final bool isOfficial;

  const FoodLibraryItem({
    required this.id,
    required this.nameCn,
    required this.nameEn,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.isOfficial,
  });
}

// MARK: - Selected Food Item
class SelectedFoodItem {
  final FoodLibraryItem food;
  final double quantity;
  final String unit;
  final int calories;
  final double protein;
  final double fat;
  final double carbs;
  final dynamic imageData;
  final DateTime? captureTime;

  const SelectedFoodItem({
    required this.food,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.imageData,
    this.captureTime,
  });
}
