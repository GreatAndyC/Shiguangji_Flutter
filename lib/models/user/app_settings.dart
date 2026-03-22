import '../enums/model_enums.dart';

/// 应用设置
class AppSettings {
  // AI 设置
  final LLMProvider selectedLLMProvider;
  final String chatApiKey;
  final String geminiModelName;
  final String deepSeekApiKey;
  final String deepSeekModelName;
  final String openAIKey;
  final String openAIModelName;
  final String customBaseURL;
  final String customApiKey;
  final String customModelName;
  final String systemPrompt;

  // 餐食时间设置
  final int breakfastStartHour;
  final int breakfastEndHour;
  final int lunchStartHour;
  final int lunchEndHour;
  final int dinnerStartHour;
  final int dinnerEndHour;

  // 营养目标
  final double dailyCalorieGoal;
  final MacroStrategy macroStrategy;

  const AppSettings({
    this.selectedLLMProvider = LLMProvider.gemini,
    this.chatApiKey = '',
    this.geminiModelName = 'gemini-2.0-flash',
    this.deepSeekApiKey = '',
    this.deepSeekModelName = 'deepseek-chat',
    this.openAIKey = '',
    this.openAIModelName = 'gpt-4o-mini',
    this.customBaseURL = '',
    this.customApiKey = '',
    this.customModelName = 'default',
    this.systemPrompt = '你是一个专业的营养师助手，名字叫食光机。',
    this.breakfastStartHour = 6,
    this.breakfastEndHour = 10,
    this.lunchStartHour = 10,
    this.lunchEndHour = 14,
    this.dinnerStartHour = 17,
    this.dinnerEndHour = 22,
    this.dailyCalorieGoal = 2000,
    this.macroStrategy = MacroStrategy.balanced,
  });

  AppSettings copyWith({
    LLMProvider? selectedLLMProvider,
    String? chatApiKey,
    String? geminiModelName,
    String? deepSeekApiKey,
    String? deepSeekModelName,
    String? openAIKey,
    String? openAIModelName,
    String? customBaseURL,
    String? customApiKey,
    String? customModelName,
    String? systemPrompt,
    int? breakfastStartHour,
    int? breakfastEndHour,
    int? lunchStartHour,
    int? lunchEndHour,
    int? dinnerStartHour,
    int? dinnerEndHour,
    double? dailyCalorieGoal,
    MacroStrategy? macroStrategy,
  }) =>
      AppSettings(
        selectedLLMProvider: selectedLLMProvider ?? this.selectedLLMProvider,
        chatApiKey: chatApiKey ?? this.chatApiKey,
        geminiModelName: geminiModelName ?? this.geminiModelName,
        deepSeekApiKey: deepSeekApiKey ?? this.deepSeekApiKey,
        deepSeekModelName: deepSeekModelName ?? this.deepSeekModelName,
        openAIKey: openAIKey ?? this.openAIKey,
        openAIModelName: openAIModelName ?? this.openAIModelName,
        customBaseURL: customBaseURL ?? this.customBaseURL,
        customApiKey: customApiKey ?? this.customApiKey,
        customModelName: customModelName ?? this.customModelName,
        systemPrompt: systemPrompt ?? this.systemPrompt,
        breakfastStartHour: breakfastStartHour ?? this.breakfastStartHour,
        breakfastEndHour: breakfastEndHour ?? this.breakfastEndHour,
        lunchStartHour: lunchStartHour ?? this.lunchStartHour,
        lunchEndHour: lunchEndHour ?? this.lunchEndHour,
        dinnerStartHour: dinnerStartHour ?? this.dinnerStartHour,
        dinnerEndHour: dinnerEndHour ?? this.dinnerEndHour,
        dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
        macroStrategy: macroStrategy ?? this.macroStrategy,
      );

  Map<String, dynamic> toJson() => {
        'selectedLLMProvider': selectedLLMProvider.value,
        'chatApiKey': chatApiKey,
        'geminiModelName': geminiModelName,
        'deepSeekApiKey': deepSeekApiKey,
        'deepSeekModelName': deepSeekModelName,
        'openAIKey': openAIKey,
        'openAIModelName': openAIModelName,
        'customBaseURL': customBaseURL,
        'customApiKey': customApiKey,
        'customModelName': customModelName,
        'systemPrompt': systemPrompt,
        'breakfastStartHour': breakfastStartHour,
        'breakfastEndHour': breakfastEndHour,
        'lunchStartHour': lunchStartHour,
        'lunchEndHour': lunchEndHour,
        'dinnerStartHour': dinnerStartHour,
        'dinnerEndHour': dinnerEndHour,
        'dailyCalorieGoal': dailyCalorieGoal,
        'macroStrategy': macroStrategy.label,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        selectedLLMProvider: LLMProvider.fromValue(
            json['selectedLLMProvider'] as String? ?? 'gemini'),
        chatApiKey: json['chatApiKey'] as String? ?? '',
        geminiModelName: json['geminiModelName'] as String? ?? 'gemini-2.0-flash',
        deepSeekApiKey: json['deepSeekApiKey'] as String? ?? '',
        deepSeekModelName:
            json['deepSeekModelName'] as String? ?? 'deepseek-chat',
        openAIKey: json['openAIKey'] as String? ?? '',
        openAIModelName: json['openAIModelName'] as String? ?? 'gpt-4o-mini',
        customBaseURL: json['customBaseURL'] as String? ?? '',
        customApiKey: json['customApiKey'] as String? ?? '',
        customModelName: json['customModelName'] as String? ?? 'default',
        systemPrompt: json['systemPrompt'] as String? ??
            '你是一个专业的营养师助手，名字叫食光机。',
        breakfastStartHour: json['breakfastStartHour'] as int? ?? 6,
        breakfastEndHour: json['breakfastEndHour'] as int? ?? 10,
        lunchStartHour: json['lunchStartHour'] as int? ?? 10,
        lunchEndHour: json['lunchEndHour'] as int? ?? 14,
        dinnerStartHour: json['dinnerStartHour'] as int? ?? 17,
        dinnerEndHour: json['dinnerEndHour'] as int? ?? 22,
        dailyCalorieGoal:
            (json['dailyCalorieGoal'] as num?)?.toDouble() ?? 2000,
        macroStrategy: MacroStrategy.values.firstWhere(
          (m) => m.label == json['macroStrategy'],
          orElse: () => MacroStrategy.balanced,
        ),
      );
}
