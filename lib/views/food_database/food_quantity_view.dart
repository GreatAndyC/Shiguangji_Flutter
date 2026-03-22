import 'package:flutter/material.dart';

// MARK: - 食物数量调节页面
class FoodQuantityView extends StatefulWidget {
  final FoodLibraryItem food;
  final dynamic imageData;
  final List<SelectedFoodItem> Function(List<SelectedFoodItem>) onAdd;
  final VoidCallback onDismiss;

  const FoodQuantityView({
    super.key,
    required this.food,
    this.imageData,
    required this.onAdd,
    required this.onDismiss,
  });

  @override
  State<FoodQuantityView> createState() => _FoodQuantityViewState();
}

class _FoodQuantityViewState extends State<FoodQuantityView> {
  double _quantity = 100;
  bool _showManualInput = false;
  final TextEditingController _manualInputController = TextEditingController();

  double get ratio => _quantity / 100.0;

  @override
  void dispose() {
    _manualInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('调整数量'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: widget.onDismiss,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 食物信息头部
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.grey[200],
                    child: Text(
                      widget.food.nameCn.isNotEmpty ? widget.food.nameCn[0] : '?',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.food.nameCn,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.food.nameEn,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 数量调节区域
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // 可点击的数字
                  GestureDetector(
                    onTap: () => setState(() => _showManualInput = true),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      children: [
                        Text(
                          _quantity.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '克',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.orange.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '点击数字可手动输入',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  // 滑块 + 左右微调按钮
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle, size: 32, color: Colors.orange),
                        onPressed: () => setState(() => _quantity = (_quantity - 10).clamp(0, 2000)),
                      ),
                      Expanded(
                        child: Slider(
                          value: _quantity,
                          min: 0,
                          max: 2000,
                          divisions: 200,
                          activeColor: Colors.orange,
                          onChanged: (value) => setState(() => _quantity = value),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle, size: 32, color: Colors.orange),
                        onPressed: () => setState(() => _quantity = (_quantity + 10).clamp(0, 2000)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 快捷按钮
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [50, 100, 200, 500].map((value) {
                      final isSelected = _quantity == value;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () => setState(() => _quantity = value.toDouble()),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.orange : Colors.orange.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${value}g',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            // 营养信息
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    '营养成分',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _NutrientPill(
                          label: '热量',
                          value: (widget.food.calories * ratio).toInt().toString(),
                          unit: 'kcal',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NutrientPill(
                          label: '蛋白',
                          value: (widget.food.protein * ratio).toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NutrientPill(
                          label: '脂肪',
                          value: (widget.food.fat * ratio).toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.yellow[700]!,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NutrientPill(
                          label: '碳水',
                          value: (widget.food.carbs * ratio).toStringAsFixed(1),
                          unit: 'g',
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        color: Colors.white,
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _addToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              '添加到列表',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  void _addToCart() {
    final item = SelectedFoodItem(
      food: widget.food,
      quantity: _quantity,
      unit: 'g',
      calories: (widget.food.calories * ratio).toInt(),
      protein: widget.food.protein * ratio,
      fat: widget.food.fat * ratio,
      carbs: widget.food.carbs * ratio,
      imageData: widget.imageData,
      captureTime: DateTime.now(),
    );
    widget.onAdd([item]);
    widget.onDismiss();
  }
}

// MARK: - Nutrient Pill
class _NutrientPill extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _NutrientPill({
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
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(unit, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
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
