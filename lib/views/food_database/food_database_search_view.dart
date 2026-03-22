import 'package:flutter/material.dart';
import 'package:shiguangji/models/food/food_library_item.dart';
import 'package:shiguangji/services/batch_recognition_manager.dart';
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
    // TODO: 实现全部食物标签
    return const Center(child: Text('全部食物'));
  }

  Widget _buildMyFoodsTab() {
    // TODO: 实现我的食物标签
    return const Center(child: Text('我的食物'));
  }

  Widget _buildMealsTab() {
    // TODO: 实现餐品标签
    return const Center(child: Text('餐品'));
  }

  void _confirmAddAllFoods() {
    if (widget.onSelect != null) {
      widget.onSelect!(_selectedFoods);
      _selectedFoods.clear();
      widget.onDismiss();
      return;
    }
    // 无回调旧逻辑
    widget.onComplete?.call();
    widget.onDismiss();
  }
}

// MARK: - MealType
enum MealType {
  breakfast('早餐'),
  lunch('午餐'),
  dinner('晚餐'),
  snack('加餐');

  final String rawValue;
  const MealType(this.rawValue);

  static MealType fromTime(DateTime date) {
    final hour = date.hour;
    if (hour >= 5 && hour < 10) return MealType.breakfast;
    if (hour >= 10 && hour < 14) return MealType.lunch;
    if (hour >= 14 && hour < 17) return MealType.snack;
    return MealType.dinner;
  }
}

// MARK: - FoodSortOption
enum FoodSortOption {
  defaultOrder('默认'),
  pinyin('拼音'),
  caloriesDesc('热量从高到低'),
  caloriesAsc('热量从低到高');

  final String rawValue;
  const FoodSortOption(this.rawValue);
}
