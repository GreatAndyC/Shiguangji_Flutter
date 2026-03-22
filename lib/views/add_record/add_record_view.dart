import 'package:flutter/material.dart';

/// 餐食类型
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

/// 添加记录页面
class AddRecordView extends StatefulWidget {
  final MealType? preselectedMealType;
  final int initialTab;
  final Function(Map<String, dynamic>)? onWaterAdded;

  const AddRecordView({
    super.key,
    this.preselectedMealType,
    this.initialTab = 0,
    this.onWaterAdded,
  });

  @override
  State<AddRecordView> createState() => _AddRecordViewState();
}

class _AddRecordViewState extends State<AddRecordView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = ['饮食', '运动', '体重', '饮水'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加记录'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.orange,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FoodRecordSection(onDismiss: () => Navigator.of(context).pop()),
          ExerciseRecordSection(onDismiss: () => Navigator.of(context).pop()),
          WeightRecordSection(onDismiss: () => Navigator.of(context).pop()),
          WaterRecordSection(onDismiss: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

/// 饮食记录区域
class FoodRecordSection extends StatelessWidget {
  final VoidCallback onDismiss;
  final MealType? preselectedMealType;

  const FoodRecordSection({
    super.key,
    required this.onDismiss,
    this.preselectedMealType,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 餐食切换
          _MealTypePicker(
            selectedMealType: preselectedMealType ?? MealType.lunch,
            onChanged: (type) {},
          ),
          const SizedBox(height: 24),
          // 最近常吃
          _buildIntuitiveChoice(),
          const SizedBox(height: 24),
          // 视觉捕捉区域
          _buildVisualCapture(),
          const SizedBox(height: 24),
          // 搜索栏
          _buildSearchBar(context),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildIntuitiveChoice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('最近常吃', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _QuickAddChip(label: '米饭', onTap: () {}),
            _QuickAddChip(label: '鸡胸肉', onTap: () {}),
            _QuickAddChip(label: '西兰花', onTap: () {}),
          ],
        ),
      ],
    );
  }

  Widget _buildVisualCapture() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.camera_alt, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('拍照识别食物', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera),
                label: const Text('拍照'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.photo_library),
                label: const Text('相册'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return InkWell(
      onTap: () {
        // TODO: 导航到食物搜索页面
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.orange),
            SizedBox(width: 12),
            Text('搜索食物数据库', style: TextStyle(color: Colors.grey)),
            Spacer(),
            Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _MealTypePicker extends StatelessWidget {
  final MealType selectedMealType;
  final ValueChanged<MealType> onChanged;

  const _MealTypePicker({
    required this.selectedMealType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: MealType.values.map((type) {
        final isSelected = type == selectedMealType;
        return GestureDetector(
          onTap: () => onChanged(type),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? Colors.orange : Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              type.rawValue,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAddChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAddChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 16, color: Colors.orange),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.orange)),
          ],
        ),
      ),
    );
  }
}

/// 运动记录区域
class ExerciseRecordSection extends StatelessWidget {
  final VoidCallback onDismiss;

  const ExerciseRecordSection({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // 选择运动类型按钮
          _ExerciseTypeButton(
            icon: Icons.directions_run,
            label: '选择运动类型',
            onTap: () => _showExerciseSelection(context),
          ),
          const SizedBox(height: 16),
          // OCR 识别按钮 (功能开发中)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.center_focus_strong, color: Colors.grey),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('OCR 识别运动截图', style: TextStyle(color: Colors.grey)),
                    Text('功能开发中，请使用上方手动记录',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showExerciseSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _SelectExerciseSheet(onSaveSuccess: onDismiss),
    );
  }
}

class _ExerciseTypeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ExerciseTypeButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.green),
            const SizedBox(width: 12),
            Text(label),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _SelectExerciseSheet extends StatefulWidget {
  final VoidCallback onSaveSuccess;

  const _SelectExerciseSheet({required this.onSaveSuccess});

  @override
  State<_SelectExerciseSheet> createState() => _SelectExerciseSheetState();
}

class _SelectExerciseSheetState extends State<_SelectExerciseSheet> {
  String _selectedExercise = '跑步';
  final TextEditingController _caloriesController = TextEditingController();

  final List<Map<String, dynamic>> _exercises = [
    {'name': '跑步', 'icon': Icons.directions_run},
    {'name': '骑行', 'icon': Icons.directions_bike},
    {'name': '游泳', 'icon': Icons.pool},
    {'name': '瑜伽', 'icon': Icons.self_improvement},
    {'name': '力量训练', 'icon': Icons.fitness_center},
    {'name': '步行', 'icon': Icons.directions_walk},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('手动记录', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('仅记录额外运动，日常活动已包含在TDEE中',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 16),
          // 运动类型选择
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _exercises.map((ex) {
              final isSelected = _selectedExercise == ex['name'];
              return ChoiceChip(
                label: Text(ex['name']),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) setState(() => _selectedExercise = ex['name']);
                },
                avatar: Icon(ex['icon'], size: 18),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // 热量输入
          TextField(
            controller: _caloriesController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '消耗热量 (kcal)',
              hintText: '例如: 300',
              suffixText: 'kcal',
            ),
          ),
          const SizedBox(height: 24),
          // 保存按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _caloriesController.text.isEmpty ? null : _saveExercise,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('保存记录'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _saveExercise() {
    // TODO: 保存运动记录
    widget.onSaveSuccess();
  }
}

/// 体重记录区域
class WeightRecordSection extends StatelessWidget {
  final VoidCallback onDismiss;

  const WeightRecordSection({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // 当前体重显示
          const Text('当前体重', style: TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            children: const [
              Text('70.0', style: TextStyle(fontSize: 72, fontWeight: FontWeight.bold)),
              Text(' kg', style: TextStyle(fontSize: 20, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 32),
          // 滑块
          Row(
            children: [
              IconButton(
                icon: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.remove),
                ),
                onPressed: () {},
              ),
              Expanded(
                child: Slider(
                  value: 70.0,
                  min: 30,
                  max: 150,
                  divisions: 1200,
                  activeColor: Colors.orange,
                  onChanged: (value) {},
                ),
              ),
              IconButton(
                icon: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add),
                ),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 32),
          // 备注
          const TextField(
            decoration: InputDecoration(
              labelText: '备注',
              hintText: '记录当下的状态...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 32),
          // 保存按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const StadiumBorder(),
              ),
              child: const Text('保存记录', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 饮水记录区域
class WaterRecordSection extends StatelessWidget {
  final VoidCallback onDismiss;

  const WaterRecordSection({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // 快速添加网格
          const Text('快速添加', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _WaterOptionButton(amount: 200, icon: Icons.local_cafe, onTap: () {}),
              _WaterOptionButton(amount: 250, icon: Icons.coffee, onTap: () {}),
              _WaterOptionButton(amount: 350, icon: Icons.local_drink, onTap: () {}),
              _WaterOptionButton(amount: 500, icon: Icons.water_drop, onTap: () {}),
            ],
          ),
          const SizedBox(height: 32),
          // 自定义输入
          const Text('自定义', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '输入数量...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  padding: const EdgeInsets.all(16),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterOptionButton extends StatelessWidget {
  final int amount;
  final IconData icon;
  final VoidCallback onTap;

  const _WaterOptionButton({
    required this.amount,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.cyan.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.cyan),
            const SizedBox(height: 8),
            Text('$amount ml', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
