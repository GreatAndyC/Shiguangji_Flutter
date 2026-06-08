import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user/app_settings.dart';
import '../models/user/user_profile.dart';
import '../providers/refresh_providers.dart';
import '../services/local_db.dart';

enum SettingsPageStatus { idle, loading, success, error, empty }

class SettingsViewState {
  final SettingsPageStatus status;
  final AppSettings? settings;
  final UserProfile? profile;
  final String? errorMessage;

  const SettingsViewState({
    this.status = SettingsPageStatus.idle,
    this.settings,
    this.profile,
    this.errorMessage,
  });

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
  SettingsViewModel(this.ref) : super(const SettingsViewState()) {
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
      final profile = LocalDbService.getUserProfile();

      state = SettingsViewState(
        status: SettingsPageStatus.success,
        settings: settings,
        profile: profile,
      );
    } catch (error) {
      state = SettingsViewState(
        status: SettingsPageStatus.error,
        errorMessage: '设置加载失败，请稍后重试',
      );
    }
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return;

    state = state.copyWith(status: SettingsPageStatus.loading);

    try {
      final updatedSettings = AppSettings(
        isDarkMode: currentSettings.isDarkMode,
        language: currentSettings.language,
        notificationsEnabled: enabled,
        breakfastStartHour: currentSettings.breakfastStartHour,
        lunchStartHour: currentSettings.lunchStartHour,
        dinnerStartHour: currentSettings.dinnerStartHour,
        isPro: currentSettings.isPro,
        proExpiryDate: currentSettings.proExpiryDate,
      );

      await LocalDbService.saveAppSettings(updatedSettings);

      state = state.copyWith(
        status: SettingsPageStatus.success,
        settings: updatedSettings,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: '通知设置保存失败，请稍后重试',
      );
    }
  }

  Future<void> updateProfile({
    String? nickname,
    int? dailyCalorieTarget,
    int? dailyWaterTarget,
  }) async {
    final currentProfile = state.profile ?? UserProfile();

    state = state.copyWith(
      status: SettingsPageStatus.loading,
      errorMessage: null,
    );

    try {
      final updatedProfile = UserProfile(
        nickname: nickname ?? currentProfile.nickname,
        gender: currentProfile.gender,
        heightCm: currentProfile.heightCm,
        weightKg: currentProfile.weightKg,
        targetWeightKg: currentProfile.targetWeightKg,
        birthday: currentProfile.birthday,
        goal: currentProfile.goal,
        dailyCalorieTarget:
            dailyCalorieTarget ?? currentProfile.dailyCalorieTarget,
        dailyWaterTarget: dailyWaterTarget ?? currentProfile.dailyWaterTarget,
        activityLevel: currentProfile.activityLevel,
        supabaseUserId: currentProfile.supabaseUserId,
        hasCompletedOnboarding: currentProfile.hasCompletedOnboarding,
      );

      await LocalDbService.saveUserProfile(updatedProfile);
      ref.read(recordsVersionProvider.notifier).state++;
      state = state.copyWith(
        status: SettingsPageStatus.success,
        profile: updatedProfile,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: '个人资料保存失败，请稍后重试',
      );
    }
  }

  Future<void> updateMealHours({
    int? breakfastHour,
    int? lunchHour,
    int? dinnerHour,
  }) async {
    final currentSettings = state.settings ?? AppSettings();

    state = state.copyWith(
      status: SettingsPageStatus.loading,
      errorMessage: null,
    );

    try {
      final updatedSettings = AppSettings(
        isDarkMode: currentSettings.isDarkMode,
        language: currentSettings.language,
        notificationsEnabled: currentSettings.notificationsEnabled,
        breakfastStartHour: breakfastHour ?? currentSettings.breakfastStartHour,
        lunchStartHour: lunchHour ?? currentSettings.lunchStartHour,
        dinnerStartHour: dinnerHour ?? currentSettings.dinnerStartHour,
        isPro: currentSettings.isPro,
        proExpiryDate: currentSettings.proExpiryDate,
      );

      await LocalDbService.saveAppSettings(updatedSettings);
      state = state.copyWith(
        status: SettingsPageStatus.success,
        settings: updatedSettings,
      );
    } catch (error) {
      state = state.copyWith(
        status: SettingsPageStatus.error,
        errorMessage: '用餐时间保存失败，请稍后重试',
      );
    }
  }
}
