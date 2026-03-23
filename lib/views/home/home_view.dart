import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shiguangji/models/models.dart';
import 'package:shiguangji/viewmodels/home_viewmodel.dart';
import 'package:shiguangji/views/add_record/add_record_view.dart';
import 'package:shiguangji/views/food_database/food_database_search_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('食光机'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black54),
            onPressed: () {
              // TODO: 跳转到通知页面
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('通知功能开发中')),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 问候语
              _buildGreetingSection(),
              const SizedBox(height: 24),
              // 今日摄入概览
              _buildTodayOverview(viewModel),
              const SizedBox(height: 24),
              // 饮食时间线
              _buildDietTimeline(context, viewModel),
              const SizedBox(height: 24),
              // 快捷操作
              _buildQuickActions(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecordView()),
          );
        },
        backgroundColor: Colors.orange,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildGreetingSection() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 6) {
      greeting = '凌晨好';
    } else if (hour < 9) {
      greeting = '早上好';
    } else if (hour < 12) {
      greeting = '上午好';
    } else if (hour < 14) {
      greeting = '中午好';
    } else if (hour < 18) {
      greeting = '下午好';
    } else if (hour < 22) {
      greeting = '晚上好';
    } else {
      greeting = '夜深了';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '今天也要好好吃饭哦',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildTodayOverview(HomeViewModel viewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '今日摄入',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNutrientCircle('热量', viewModel.totalCalories, 'kcal', Colors.orange),
                _buildNutrientCircle('碳水', viewModel.totalCarbs, 'g', Colors.blue),
                _buildNutrientCircle('蛋白质', viewModel.totalProtein, 'g', Colors.red),
                _buildNutrientCircle('脂肪', viewModel.totalFat, 'g', Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientCircle(String label, double value, String unit, Color color) {
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            value: 0,
            strokeWidth: 6,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$value$unit',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDietTimeline(BuildContext context, HomeViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '饮食记录',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildMealSection(
          context, 
          MealType.breakfast, 
          (viewModel.recordsByMealType[MealType.breakfast] ?? []).map((r) => _buildFoodItemRow(r)).toList(),
        ),
        _buildMealSection(
          context, 
          MealType.lunch, 
          (viewModel.recordsByMealType[MealType.lunch] ?? []).map((r) => _buildFoodItemRow(r)).toList(),
        ),
        _buildMealSection(
          context, 
          MealType.dinner, 
          (viewModel.recordsByMealType[MealType.dinner] ?? []).map((r) => _buildFoodItemRow(r)).toList(),
        ),
        _buildMealSection(
          context, 
          MealType.snack, 
          (viewModel.recordsByMealType[MealType.snack] ?? []).map((r) => _buildFoodItemRow(r)).toList(),
        ),
      ],
    );
  }

  Widget _buildFoodItemRow(FoodRecord record) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(record.name),
          Text('${record.calories.toInt()} kcal', style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMealSection(BuildContext context, MealType mealType, List<Widget> foods) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      mealType.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddRecordView(
                          initialMealType: mealType,
                        ),
                      ),
                    );
                  },
                  child: const Text('添加', style: TextStyle(color: Colors.orange)),
                ),
              ],
            ),
            if (foods.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '暂无记录',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              )
            else
              ...foods,
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '快捷操作',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                Icons.camera_alt,
                '拍照识别',
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.restaurant,
                '快速添加',
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.search,
                '搜索食物',
                Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {
        switch (label) {
          case '拍照识别':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddRecordView(initialIndex: 0),
              ),
            );
            break;
          case '快速添加':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddRecordView(initialIndex: 0),
              ),
            );
            break;
          case '搜索食物':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FoodDatabaseSearchView(
                  onDismiss: () => Navigator.pop(context),
                  mealType: MealType.fromTime(DateTime.now()),
                ),
              ),
            );
            break;
        }
      },
      borderRadius: BorderRadius.circular(15),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
