enum MacroStrategy { balanced, lowCarb, highProtein, custom }

extension MacroStrategyX on MacroStrategy {
  String get label {
    switch (this) {
      case MacroStrategy.balanced:
        return '均衡膳食';
      case MacroStrategy.lowCarb:
        return '低碳优先';
      case MacroStrategy.highProtein:
        return '高蛋白';
      case MacroStrategy.custom:
        return '自定义';
    }
  }

  ({double carbs, double protein, double fat}) get ratios {
    switch (this) {
      case MacroStrategy.balanced:
        return (carbs: 0.50, protein: 0.20, fat: 0.30);
      case MacroStrategy.lowCarb:
        return (carbs: 0.30, protein: 0.30, fat: 0.40);
      case MacroStrategy.highProtein:
        return (carbs: 0.35, protein: 0.35, fat: 0.30);
      case MacroStrategy.custom:
        return (carbs: 0.50, protein: 0.20, fat: 0.30);
    }
  }
}

class AppSettings {
  bool isDarkMode;
  String language;
  bool notificationsEnabled;
  int breakfastStartHour;
  int lunchStartHour;
  int dinnerStartHour;
  bool isPro;
  DateTime? proExpiryDate;
  bool autoSaveToFoodLibrary;
  MacroStrategy macroStrategy;
  double customCarbRatio;
  double customProteinRatio;
  double customFatRatio;

  AppSettings({
    this.isDarkMode = false,
    this.language = 'zh',
    this.notificationsEnabled = true,
    this.breakfastStartHour = 7,
    this.lunchStartHour = 12,
    this.dinnerStartHour = 18,
    this.isPro = false,
    this.proExpiryDate,
    this.autoSaveToFoodLibrary = false,
    this.macroStrategy = MacroStrategy.balanced,
    this.customCarbRatio = 0.50,
    this.customProteinRatio = 0.20,
    this.customFatRatio = 0.30,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? language,
    bool? notificationsEnabled,
    int? breakfastStartHour,
    int? lunchStartHour,
    int? dinnerStartHour,
    bool? isPro,
    DateTime? proExpiryDate,
    bool clearProExpiryDate = false,
    bool? autoSaveToFoodLibrary,
    MacroStrategy? macroStrategy,
    double? customCarbRatio,
    double? customProteinRatio,
    double? customFatRatio,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      breakfastStartHour: breakfastStartHour ?? this.breakfastStartHour,
      lunchStartHour: lunchStartHour ?? this.lunchStartHour,
      dinnerStartHour: dinnerStartHour ?? this.dinnerStartHour,
      isPro: isPro ?? this.isPro,
      proExpiryDate:
          clearProExpiryDate ? null : proExpiryDate ?? this.proExpiryDate,
      autoSaveToFoodLibrary:
          autoSaveToFoodLibrary ?? this.autoSaveToFoodLibrary,
      macroStrategy: macroStrategy ?? this.macroStrategy,
      customCarbRatio: customCarbRatio ?? this.customCarbRatio,
      customProteinRatio: customProteinRatio ?? this.customProteinRatio,
      customFatRatio: customFatRatio ?? this.customFatRatio,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'language': language,
        'notificationsEnabled': notificationsEnabled,
        'breakfastStartHour': breakfastStartHour,
        'lunchStartHour': lunchStartHour,
        'dinnerStartHour': dinnerStartHour,
        'isPro': isPro,
        'proExpiryDate': proExpiryDate?.toIso8601String(),
        'autoSaveToFoodLibrary': autoSaveToFoodLibrary,
        'macroStrategy': macroStrategy.name,
        'customCarbRatio': customCarbRatio,
        'customProteinRatio': customProteinRatio,
        'customFatRatio': customFatRatio,
      };

  factory AppSettings.fromJson(Map<dynamic, dynamic> json) => AppSettings(
        isDarkMode: json['isDarkMode'] as bool? ?? false,
        language: json['language'] as String? ?? 'zh',
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        breakfastStartHour: json['breakfastStartHour'] as int? ?? 7,
        lunchStartHour: json['lunchStartHour'] as int? ?? 12,
        dinnerStartHour: json['dinnerStartHour'] as int? ?? 18,
        isPro: json['isPro'] as bool? ?? false,
        proExpiryDate: json['proExpiryDate'] != null
            ? DateTime.parse(json['proExpiryDate'] as String)
            : null,
        autoSaveToFoodLibrary: json['autoSaveToFoodLibrary'] as bool? ?? false,
        macroStrategy: MacroStrategy.values.byName(
          json['macroStrategy'] as String? ?? MacroStrategy.balanced.name,
        ),
        customCarbRatio: (json['customCarbRatio'] as num?)?.toDouble() ?? 0.50,
        customProteinRatio:
            (json['customProteinRatio'] as num?)?.toDouble() ?? 0.20,
        customFatRatio: (json['customFatRatio'] as num?)?.toDouble() ?? 0.30,
      );
}
