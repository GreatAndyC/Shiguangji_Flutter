// MARK: - 餐食类型枚举
enum MealType {
  breakfast('早餐'),
  lunch('午餐'),
  dinner('晚餐'),
  snack('加餐');

  final String label;
  const MealType(this.label);

  /// 根据时间自动推断餐类型（使用默认时间段）
  static MealType fromTime(DateTime date) {
    final hour = date.hour;
    if (hour >= 6 && hour < 10) return MealType.breakfast;
    if (hour >= 10 && hour < 14) return MealType.lunch;
    if (hour >= 14 && hour < 17) return MealType.snack;
    if (hour >= 17 && hour < 22) return MealType.dinner;
    return MealType.snack;
  }
}

// MARK: - 营养素分配策略枚举
enum MacroStrategy {
  balanced('均衡膳食 (默认)'),
  highProtein('增肌/高蛋白'),
  lowCarb('减脂/低碳'),
  keto('生酮饮食'),
  custom('自定义');

  final String label;
  const MacroStrategy(this.label);

  /// 返回 (carbs, protein, fat) 比例
  ({double carbs, double protein, double fat}) get ratios {
    switch (this) {
      case MacroStrategy.balanced:
        return (carbs: 0.50, protein: 0.20, fat: 0.30);
      case MacroStrategy.highProtein:
        return (carbs: 0.40, protein: 0.40, fat: 0.20);
      case MacroStrategy.lowCarb:
        return (carbs: 0.20, protein: 0.40, fat: 0.40);
      case MacroStrategy.keto:
        return (carbs: 0.05, protein: 0.20, fat: 0.75);
      case MacroStrategy.custom:
        return (carbs: 0, protein: 0, fat: 0);
    }
  }
}

// MARK: - LLM 服务提供商枚举
enum LLMProvider {
  supabase('supabase'),
  gemini('gemini'),
  deepSeek('deepSeek'),
  openAI('openAI'),
  custom('custom');

  final String value;
  const LLMProvider(this.value);

  String get displayName {
    switch (this) {
      case LLMProvider.supabase:
        return '食光机 AI (官方)';
      case LLMProvider.gemini:
        return 'Google Gemini';
      case LLMProvider.deepSeek:
        return 'DeepSeek';
      case LLMProvider.openAI:
        return 'OpenAI';
      case LLMProvider.custom:
        return '自定义 (OpenAI 协议)';
    }
  }

  static LLMProvider fromValue(String value) {
    return LLMProvider.values.firstWhere(
      (p) => p.value == value,
      orElse: () => LLMProvider.gemini,
    );
  }
}

// MARK: - 食物排序选项枚举
enum FoodSortOption {
  defaultOrder('默认'),
  pinyin('拼音'),
  caloriesDesc('热量↓'),
  caloriesAsc('热量↑');

  final String label;
  const FoodSortOption(this.label);
}

// MARK: - 食物分类枚举
enum FoodCategory {
  grain('谷物'),
  vegetable('蔬菜'),
  fruit('水果'),
  meat('肉类'),
  seafood('海鲜'),
  dairy('乳制品'),
  egg('蛋类'),
  legume('豆类'),
  nut('坚果'),
  oil('油脂'),
  beverage('饮料'),
  snack('零食'),
  sauce('调味品'),
  other('其他');

  final String label;
  const FoodCategory(this.label);

  static FoodCategory fromLabel(String label) {
    return FoodCategory.values.firstWhere(
      (c) => c.label == label,
      orElse: () => FoodCategory.other,
    );
  }
}
