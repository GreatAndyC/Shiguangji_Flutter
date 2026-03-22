import 'package:flutter/foundation.dart';

/// Search Cart Manager (Singleton)
/// Manages the selected food items cart for search/add functionality
class SearchCartManager extends ChangeNotifier {
  static final SearchCartManager shared = SearchCartManager();

  final List<SelectedFoodItem> _selectedFoods = [];

  List<SelectedFoodItem> get selectedFoods => _selectedFoods;

  SearchCartManager();

  // MARK: - Actions

  void add(SelectedFoodItem item) {
    _selectedFoods.add(item);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index >= 0 && index < _selectedFoods.length) {
      _selectedFoods.removeAt(index);
      notifyListeners();
    }
  }

  void removeById(String id) {
    _selectedFoods.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void clear() {
    _selectedFoods.clear();
    notifyListeners();
  }

  void updateItem(SelectedFoodItem item) {
    final index = _selectedFoods.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _selectedFoods[index] = item;
      notifyListeners();
    }
  }

  // Check if cart is empty
  bool get isEmpty => _selectedFoods.isEmpty;

  // Total count
  int get count => _selectedFoods.length;
}

/// Selected food item model (placeholder - should be defined in models)
class SelectedFoodItem {
  final String id;
  final String name;
  final double quantity;
  final int calories;
  final int carbs;
  final int protein;
  final int fat;

  SelectedFoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
  });
}
