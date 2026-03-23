import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shiguangji/models/models.dart';
import 'package:shiguangji/viewmodels/home_viewmodel.dart';

// MARK: - 食物数据库搜索页面
class FoodDatabaseSearchView extends StatefulWidget {
  final VoidCallback onDismiss;
  final MealType mealType;
  final Function(List<SelectedFoodItem>)? onSelect;
  final VoidCallback? onComplete;

  const FoodDatabaseSearchView({
    super.key,
    required this.onDismiss,
    this.mealType = MealType.lunch,
    this.onSelect,
    this.onComplete,
  });

  @override
  State<FoodDatabaseSearchView> createState() => _FoodDatabaseSearchViewState();
}

class _FoodDatabaseSearchViewState extends State<FoodDatabaseSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _tabs = ['全部', '我的食物', '餐品'];
  int _selectedTabIndex = 0;
  MealType _selectedMealType = MealType.lunch;
  final List<SelectedFoodItem> _selectedFoods = [];
  final bool _navigateToQuantity = false;
  bool _navigateToSelectedFoods = false;
  final bool _navigateToCreateMeal = false;
  FoodLibraryItem? _editingFood;
  final FoodSortOption _sortOption = FoodSortOption.defaultOrder;

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.mealType;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28),
          onPressed: widget.onDismiss,
        ),
      ),
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: '搜索食物或描述饮食',
                              border: InputBorder.none,
                            ),
                            onChanged: (value) => setState(() {}),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // 麦克风按钮
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F5F5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mic, color: Colors.grey),
                ),
              ],
            ),
          ),
          // 标签栏
          Row(
            children: List.generate(_tabs.length, (index) {
              final isSelected = _selectedTabIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTabIndex = index),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          _tabs[index],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? Colors.black : Colors.grey,
                          ),
                        ),
                      ),
                      Container(
                        height: 3,
                        width: 30,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.teal : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const Divider(height: 1),
          // 内容区域
          Expanded(
            child: _searchController.text.isNotEmpty
                ? _buildGlobalSearchResults()
                : _buildTabContent(),
          ),
          // 底部工具栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                // 已选列表按钮
                GestureDetector(
                  onTap: () => setState(() => _navigateToSelectedFoods = true),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_cart, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Text('已选 ${_selectedFoods.length} 项',
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
                const Spacer(),
                // 添加按钮
                ElevatedButton(
                  onPressed: _selectedFoods.isEmpty ? null : _confirmAddAllFoods,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedFoods.isEmpty ? Colors.grey : Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('添加'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalSearchResults() {
    // TODO: 实现全局搜索结果
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 48, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('搜索 "${_searchController.text}"', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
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

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildAllFoodsTab();
      case 1:
        return _buildMyFoodsTab();
      case 2:
        return _buildMealsTab();
      default:
        return const SizedBox();
    }
  }

  Widget _buildAllFoodsTab() {
    final List<FoodLibraryItem> sampleFoods = [
      FoodLibraryItem(nameCn: '燕麦片', calories: 367.0, protein: 12.0, fat: 7.0, carbs: 66.0, nameEn: 'Oatmeal'),
      FoodLibraryItem(nameCn: '全脂牛奶', calories: 61.0, protein: 3.2, fat: 3.5, carbs: 4.7, nameEn: 'Whole Milk'),
      FoodLibraryItem(nameCn: '水煮蛋', calories: 143.0, protein: 13.0, fat: 10.0, carbs: 1.1, nameEn: 'Boiled Egg'),
      FoodLibraryItem(nameCn: '香蕉', calories: 89.0, protein: 1.1, fat: 0.3, carbs: 22.8, nameEn: 'Banana'),
    ];

    return ListView.separated(
      itemCount: sampleFoods.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final food = sampleFoods[index];
        return ListTile(
          title: Text(food.displayName),
          subtitle: Text('${food.calories} kcal/100g'),
          trailing: IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.orange),
            onPressed: () {
              setState(() {
                _selectedFoods.add(SelectedFoodItem(
                  libraryItem: food,
                  grams: 100,
                  selectedUnit: FoodUnit.gram,
                ));
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已选择 ${food.displayName}'), duration: const Duration(seconds: 1)),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMyFoodsTab() {
    return const Center(child: Text('我的食物列表 (暂无)'));
  }

  Widget _buildMealsTab() {
    return const Center(child: Text('组合餐品列表 (暂无)'));
  }

  void _confirmAddAllFoods() {
    if (widget.onSelect != null) {
      widget.onSelect!(_selectedFoods);
      _selectedFoods.clear();
      widget.onDismiss();
      return;
    }

    // 无回调时，尝试直接添加到 ViewModel
    try {
      // Add provider and viewmodel imports here if they are missing from the top of the file.
      // For example:
      // import 'package:provider/provider.dart';
      // import 'package:your_app_name/viewmodels/home_viewmodel.dart'; // Adjust path as needed

      final viewModel = Provider.of<HomeViewModel>(context, listen: false);
      for (var food in _selectedFoods) {
        final nutrients = food.scaledNutrients;
        viewModel.addRecord(FoodRecord(
          name: food.name,
          mealType: _selectedMealType,
          recordDate: DateTime.now(),
          grams: food.grams,
          calories: nutrients.calories,
          protein: nutrients.protein,
          fat: nutrients.fat,
          carbs: nutrients.carbs,
          fiber: nutrients.fiber,
        ));
      }
      _selectedFoods.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('食物记录已添加')),
      );
    } catch (e) {
      // 如果没有 Provider 环境，则回退到 onComplete
      widget.onComplete?.call();
    }
    
    widget.onDismiss();
  }
}
