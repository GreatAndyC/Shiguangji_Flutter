import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user/app_settings.dart';
import '../models/user/user_profile.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum SettingsPageStatus { idle, loading, success, error }

class SettingsViewState {
  final SettingsPageStatus status;
  final AppSettings settings;
  final UserProfile profile;
  final int daysWithApp;
  final String? errorMessage;

  SettingsViewState({
    this.status = SettingsPageStatus.idle,
    AppSettings? settings,
    UserProfile? profile,
    this.daysWithApp = 1,
    this.errorMessage,
  })  : settings = settings ?? AppSettings(),
        profile = profile ?? UserProfile();

  SettingsViewState copyWith({
    SettingsPageStatus? status,
    AppSettings? settings,
    UserProfile? profile,
    int? daysWithApp,
    String? errorMessage,
  }) {
    return SettingsViewState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      profile: profile ?? this.profile,
      daysWithApp: daysWithApp ?? this.daysWithApp,
      errorMessage: errorMessage,
    );
  }
}

class SettingsViewModel extends StateNotifier<SettingsViewState> {
  SettingsViewModel(this.ref) : super(SettingsViewState()) {
    load();
  }

  final Ref ref;

  Future<void> load() async {
    state = state.copyWith(
      status: SettingsPageStatus.loading,
      errorMessage: null,
    );

    try {
      final settings = LocalDbService.getAppSettings() ?? AppSettings();
      final profile = LocalDbService.getUserProfile() ?? UserProfile();
      final daysWithApp = _resolveDaysWithApp();

      state = SettingsViewState(
        status: SettingsPageStatus.success,
        settings: settings,
        profile: profile,
        daysWithApp: daysWithApp,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: '设置加载失败，请稍后重试',
      );
    }
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    final updatedSettings = state.settings.copyWith(
      notificationsEnabled: enabled,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '通知设置保存失败，请稍后重试',
    );
  }

  Future<void> updateAutomation({
    bool? autoSaveToFoodLibrary,
  }) async {
    final updatedSettings = state.settings.copyWith(
      autoSaveToFoodLibrary: autoSaveToFoodLibrary,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '自动化设置保存失败，请稍后重试',
    );
  }

  Future<void> updateAppearance({
    String? language,
    bool? isDarkMode,
  }) async {
    final updatedSettings = state.settings.copyWith(
      language: language,
      isDarkMode: isDarkMode,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '外观设置保存失败，请稍后重试',
    );
  }

  Future<void> updateMembership({
    bool? isPro,
    DateTime? expiryDate,
  }) async {
    final updatedSettings = state.settings.copyWith(
      isPro: isPro,
      proExpiryDate: expiryDate,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '会员设置保存失败，请稍后重试',
    );
  }

  Future<void> updateProfile({
    String? nickname,
    double? heightCm,
    double? weightKg,
    double? targetWeightKg,
    DateTime? birthday,
    bool clearBirthday = false,
    UserGoal? goal,
    int? dailyCalorieTarget,
    int? dailyWaterTarget,
    int? activityLevel,
    double? weightChangeSpeed,
  }) async {
    final updatedProfile = state.profile.copyWith(
      nickname: nickname,
      heightCm: heightCm,
      weightKg: weightKg,
      targetWeightKg: targetWeightKg,
      birthday: birthday,
      clearBirthday: clearBirthday,
      goal: goal,
      dailyCalorieTarget: dailyCalorieTarget,
      dailyWaterTarget: dailyWaterTarget,
      activityLevel: activityLevel,
      weightChangeSpeed: weightChangeSpeed,
    );
    await _saveProfile(
      updatedProfile,
      errorMessage: '个人资料保存失败，请稍后重试',
    );
  }

  Future<void> updateMealHours({
    int? breakfastHour,
    int? lunchHour,
    int? dinnerHour,
  }) async {
    final updatedSettings = state.settings.copyWith(
      breakfastStartHour: breakfastHour,
      lunchStartHour: lunchHour,
      dinnerStartHour: dinnerHour,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '用餐时间保存失败，请稍后重试',
    );
  }

  Future<void> updateNutritionPlan({
    MacroStrategy? macroStrategy,
    double? customCarbRatio,
    double? customProteinRatio,
    double? customFatRatio,
  }) async {
    final updatedSettings = state.settings.copyWith(
      macroStrategy: macroStrategy,
      customCarbRatio: customCarbRatio,
      customProteinRatio: customProteinRatio,
      customFatRatio: customFatRatio,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: '营养分配保存失败，请稍后重试',
    );
  }

  Future<void> updateAiSettings({
    String? volcengineImageDetail,
    String? volcengineThinkingMode,
    LlmProvider? llmProvider,
    String? geminiApiKey,
    String? geminiModelName,
    String? deepSeekApiKey,
    String? deepSeekModelName,
    String? openAiApiKey,
    String? openAiModelName,
    String? customBaseUrl,
    String? customApiKey,
    String? customModelName,
    String? customSystemPrompt,
  }) async {
    final updatedSettings = state.settings.copyWith(
      volcengineImageDetail: volcengineImageDetail,
      volcengineThinkingMode: volcengineThinkingMode,
      llmProvider: llmProvider,
      geminiApiKey: geminiApiKey,
      geminiModelName: geminiModelName,
      deepSeekApiKey: deepSeekApiKey,
      deepSeekModelName: deepSeekModelName,
      openAiApiKey: openAiApiKey,
      openAiModelName: openAiModelName,
      customBaseUrl: customBaseUrl,
      customApiKey: customApiKey,
      customModelName: customModelName,
      customSystemPrompt: customSystemPrompt,
    );
    await _saveSettings(
      updatedSettings,
      errorMessage: 'AI 服务设置保存失败，请稍后重试',
    );
  }

  int _resolveDaysWithApp() {
    final timestamps = <DateTime>[
      ...LocalDbService.getAllFoodRecords().map((record) => record.recordedAt),
      ...LocalDbService.getAllExerciseRecords()
          .map((record) => record.recordedAt),
      ...LocalDbService.getAllWeightRecords()
          .map((record) => record.recordedAt),
      ...LocalDbService.getAllWaterLogs().map((record) => record.recordedAt),
    ];

    if (timestamps.isEmpty) {
      return 1;
    }

    timestamps.sort();
    final firstDay = DateTime(
      timestamps.first.year,
      timestamps.first.month,
      timestamps.first.day,
    );
    final today = DateTime.now();
    final currentDay = DateTime(today.year, today.month, today.day);
    return currentDay.difference(firstDay).inDays + 1;
  }

  Future<void> _saveSettings(
    AppSettings settings, {
    required String errorMessage,
  }) async {
    state = state.copyWith(
      status: SettingsPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.saveAppSettings(settings);
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(
        status: SettingsPageStatus.success,
        settings: settings,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: errorMessage,
      );
    }
  }

  Future<void> _saveProfile(
    UserProfile profile, {
    required String errorMessage,
  }) async {
    state = state.copyWith(
      status: SettingsPageStatus.loading,
      errorMessage: null,
    );

    try {
      await LocalDbService.saveUserProfile(profile);
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(
        status: SettingsPageStatus.success,
        profile: profile,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: errorMessage,
      );
    }
  }
}
