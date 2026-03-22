import 'package:flutter/foundation.dart';
import '../models/user/app_settings.dart';
import '../models/user/user_profile.dart';
import '../services/storage_service.dart';

/// 全局状态管理
class AppProvider extends ChangeNotifier {
  AppSettings _settings = const AppSettings();
  UserProfile? _profile;
  bool _isLoading = true;

  AppSettings get settings => _settings;
  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;

  AppProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    // 加载设置
    final savedSettings = StorageService.shared.loadSettings();
    if (savedSettings != null) {
      _settings = savedSettings;
    }

    // 加载用户档案
    _profile = StorageService.shared.loadProfile();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await StorageService.shared.saveSettings(settings);
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await StorageService.shared.saveProfile(profile);
    notifyListeners();
  }

  // 计算每日营养目标
  double get dailyCarbsGoal {
    return _settings.dailyCalorieGoal * _settings.macroStrategy.ratios.carbs / 4;
  }

  double get dailyProteinGoal {
    return _settings.dailyCalorieGoal * _settings.macroStrategy.ratios.protein / 4;
  }

  double get dailyFatGoal {
    return _settings.dailyCalorieGoal * _settings.macroStrategy.ratios.fat / 9;
  }
}
