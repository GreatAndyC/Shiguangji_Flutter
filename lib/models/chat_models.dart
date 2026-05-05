/// 聊天消息
class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
  });
}

/// 食物数据库项（本地食物库）
class FoodLibraryItem {
  final String name;
  final String nameZh;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final String? imagePath;

  const FoodLibraryItem({
    required this.name,
    required this.nameZh,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.imagePath,
  });
}

/// 餐食模板
class MealTemplate {
  final String name;
  final List<FoodLibraryItem> items;

  const MealTemplate({
    required this.name,
    required this.items,
  });
}
