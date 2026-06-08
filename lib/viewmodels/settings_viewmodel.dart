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
  final String? errorMessage;

  SettingsViewState({
    this.status = SettingsPageStatus.idle,
    AppSettings? settings,
    UserProfile? profile,
    this.errorMessage,
  })  : settings = settings ?? AppSettings(),
        profile = profile ?? UserProfile();

  SettingsViewState copyWith({
    SettingsPageStatus? status,
    AppSettings? settings,
    UserProfile? profile,
    String? errorMessage,
  }) {
    return SettingsViewState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      profile: profile ?? this.profile,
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

      state = SettingsViewState(
        status: SettingsPageStatus.success,
        settings: settings,
        profile: profile,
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
    UserGoal? goal,
    int? dailyCalorieTarget,
    int? dailyWaterTarget,
    int? activityLevel,
  }) async {
    final updatedProfile = state.profile.copyWith(
      nickname: nickname,
      heightCm: heightCm,
      weightKg: weightKg,
      targetWeightKg: targetWeightKg,
      goal: goal,
      dailyCalorieTarget: dailyCalorieTarget,
      dailyWaterTarget: dailyWaterTarget,
      activityLevel: activityLevel,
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
