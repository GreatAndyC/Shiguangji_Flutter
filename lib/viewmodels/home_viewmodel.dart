import 'package:flutter/foundation.dart';
import 'package:shiguangji/models/models.dart';

/// 首页 ViewModel
/// 负责管理首页的饮食记录列表和统计数据
class HomeViewModel extends ChangeNotifier {
  // 状态属性
  List<FoodRecord> _todayRecords = [];
  bool _isLoading = false;
  String? _errorMsg;

  // 获取今日记录
  List<FoodRecord> get todayRecords => _todayRecords;

  // 加载状态
  bool get isLoading => _isLoading;

  // 错误信息
  String? get errorMsg => _errorMsg;

  // 计算今日总热量
  double get totalCalories => _todayRecords.fold(
        0,
        (sum, record) => sum + record.calories,
      );

  // 计算今日总蛋白质
  double get totalProtein => _todayRecords.fold(
        0,
        (sum, record) => sum + record.protein,
      );

  // 计算今日总脂肪
  double get totalFat => _todayRecords.fold(
        0,
        (sum, record) => sum + record.fat,
      );

  // 计算今日总碳水
  double get totalCarbs => _todayRecords.fold(
        0,
        (sum, record) => sum + record.carbs,
      );

  // 按餐食类型分组
  Map<MealType, List<FoodRecord>> get recordsByMealType {
    final Map<MealType, List<FoodRecord>> grouped = {};
    for (final type in MealType.values) {
      grouped[type] = _todayRecords.where((r) => r.mealType == type).toList();
    }
    return grouped;
  }

  // 刷新数据
  Future<void> refresh() async {
    _isLoading = true;
    _errorMsg = null;
    notifyListeners();

    try {
      // TODO: 从数据仓库加载今日记录
      // 这里需要接入实际的数据服务
      _todayRecords = [];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMsg = '加载数据失败: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // 删除记录
  Future<void> deleteRecord(FoodRecord record) async {
    try {
      // TODO: 从数据仓库删除记录
      _todayRecords.removeWhere((r) => r.id == record.id);
      notifyListeners();
    } catch (e) {
      _errorMsg = '删除失败: $e';
      notifyListeners();
    }
  }

  // 更新记录
  void updateRecord(FoodRecord record) {
    final index = _todayRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _todayRecords[index] = record;
      notifyListeners();
    }
  }

  // 添加记录（刷新后回调）
  void addRecord(FoodRecord record) {
    _todayRecords.add(record);
    notifyListeners();
  }
}
