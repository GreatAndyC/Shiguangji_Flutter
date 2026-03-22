import 'package:flutter/material.dart';

// MARK: - 全局搜索结果视图
class GlobalSearchResultsView extends StatelessWidget {
  final String searchText;
  final List<FoodLibraryItem> officialFoods;
  final List<SelectedFoodItem> selectedFoods;
  final Function(List<SelectedFoodItem>) onSelectedFoodsChanged;
  final Function(FoodLibraryItem?) onEditingFoodChanged;
  final Function(bool) onNavigateToQuantityChanged;
  final VoidCallback? onAIClick;

  const GlobalSearchResultsView({
    super.key,
    required this.searchText,
    required this.officialFoods,
    required this.selectedFoods,
    required this.onSelectedFoodsChanged,
    required this.onEditingFoodChanged,
    required this.onNavigateToQuantityChanged,
    this.onAIClick,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: 需要实现用户食物和餐品的查询
    final totalResults = officialFoods.length; // + filteredUserFoods.length + filteredMeals.length

    return Column(
      children: [
        // 搜索统计
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              const Text('搜索结果', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('共 $totalResults 项',
                  style: const TextStyle(fontSize: 14, color: Colors.grey)),
            ],
          ),
        ),
        // 结果列表
        Expanded(
          child: totalResults == 0 ? _buildNoResults() : _buildResultsList(),
        ),
      ],
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 48, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('未找到 "$searchText"',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAIClick,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('让 AI 智能拆解'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    return ListView.separated(
      itemCount: officialFoods.length,
      separatorBuilder: (context, index) => const Divider(height: 1, indent: 70),
      itemBuilder: (context, index) {
        final food = officialFoods[index];
        final isSelected = selectedFoods.any((item) => item.food.id == food.id);
        return _SearchResultRow(
          title: food.nameCn,
          subtitle: '${food.calories.toInt()} kcal',
          isSelected: isSelected,
          onTap: () {
            onEditingFoodChanged(food);
            onNavigateToQuantityChanged(true);
          },
        );
      },
    );
  }
}

// MARK: - Search Result Row
class _SearchResultRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _SearchResultRow({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.orange)),
                ],
              ),
            ),
            IconButton(
              icon: Icon(isSelected ? Icons.check_circle : Icons.add_circle_outline),
              color: isSelected ? Colors.teal : Colors.grey,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: - FoodLibraryItem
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

// MARK: - SelectedFoodItem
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
