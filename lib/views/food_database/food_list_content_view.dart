import 'package:flutter/material.dart';

// MARK: - 食物列表内容
class FoodListContentView extends StatelessWidget {
  final List<FoodLibraryItem> foods;
  final bool allFoodsEmpty;
  final List<SelectedFoodItem> selectedFoods;
  final Function(List<SelectedFoodItem>) onSelectedFoodsChanged;
  final Function(FoodLibraryItem?) onEditingFoodChanged;
  final Function(bool) onNavigateToQuantityChanged;
  final bool isMyFoodsTab;

  const FoodListContentView({
    super.key,
    required this.foods,
    required this.allFoodsEmpty,
    required this.selectedFoods,
    required this.onSelectedFoodsChanged,
    required this.onEditingFoodChanged,
    required this.onNavigateToQuantityChanged,
    this.isMyFoodsTab = false,
  });

  @override
  Widget build(BuildContext context) {
    if (allFoodsEmpty && !isMyFoodsTab) {
      return _buildEmptyState();
    } else if (isMyFoodsTab) {
      return _buildMyFoodsTab(context);
    } else {
      return _buildAllFoodsTab();
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('食物数据库为空', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('请重启 App 以导入官方数据', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMyFoodsTab(BuildContext context) {
    return Column(
      children: [
        // 创建食物按钮 + 批量导入按钮
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.add_circle,
                  iconColor: Colors.teal,
                  label: '创建食物',
                  onTap: () => _showCreateFood(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.download,
                  iconColor: Colors.orange,
                  label: '批量导入',
                  onTap: () => _showImportFood(context),
                ),
              ),
            ],
          ),
        ),
        // TODO: 显示用户自定义食物列表
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant, size: 48, color: Colors.grey.withOpacity(0.5)),
                const SizedBox(height: 16),
                const Text('还没有自定义食物', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('点击上方「创建食物」添加\n常吃的食物到这里',
                    style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllFoodsTab() {
    return Column(
      children: [
        // 食物库标题
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text('食物库 (${foods.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              // TODO: 排序选项
            ],
          ),
        ),
        // 食物列表
        Expanded(
          child: ListView.separated(
            itemCount: foods.length,
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 70),
            itemBuilder: (context, index) {
              final food = foods[index];
              final isSelected = selectedFoods.any((item) => item.food.id == food.id);
              return FoodRowItemView(
                food: food,
                isSelected: isSelected,
                onAdd: () {
                  onEditingFoodChanged(food);
                  onNavigateToQuantityChanged(true);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showCreateFood(BuildContext context) {
    // TODO: 显示创建食物页面
  }

  void _showImportFood(BuildContext context) {
    // TODO: 显示批量导入页面
  }
}

// MARK: - Action Button
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: iconColor, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

// MARK: - Food Row Item View
class FoodRowItemView extends StatelessWidget {
  final FoodLibraryItem food;
  final bool isSelected;
  final VoidCallback onAdd;

  const FoodRowItemView({
    super.key,
    required this.food,
    required this.isSelected,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onAdd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // 食物图标
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.lunch_dining, color: Colors.orange),
            ),
            const SizedBox(width: 12),
            // 食物信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.nameCn, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(
                    '${food.calories.toInt()} kcal',
                    style: const TextStyle(fontSize: 14, color: Colors.orange),
                  ),
                ],
              ),
            ),
            // 添加按钮
            IconButton(
              icon: Icon(isSelected ? Icons.check_circle : Icons.add_circle_outline),
              color: isSelected ? Colors.teal : Colors.grey,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: - 食物库条目模型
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

// MARK: - 选中的食物条目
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

// MARK: - Food Sort Option
enum FoodSortOption {
  defaultOrder('默认'),
  pinyin('拼音'),
  caloriesDesc('热量从高到低'),
  caloriesAsc('热量从低到高');

  final String rawValue;
  const FoodSortOption(this.rawValue);
}
