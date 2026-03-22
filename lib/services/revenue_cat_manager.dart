import 'package:flutter/foundation.dart';

/// RevenueCat Manager
/// Manages subscription status, purchases and restore logic
class RevenueCatManager extends ChangeNotifier {
  static final RevenueCatManager shared = RevenueCatManager();

  bool _isPro = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentPlanName;
  bool _isYearlyPlan = false;
  DateTime? _expirationDate;

  bool get isPro => _isPro;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentPlanName => _currentPlanName;
  bool get isYearlyPlan => _isYearlyPlan;
  DateTime? get expirationDate => _expirationDate;

  RevenueCatManager();

  /// Initialize SDK (call at app startup)
  Future<void> configure() async {
    debugPrint('RevenueCat Manager configured');
    await refreshStatus();
  }

  /// Refresh subscription status
  Future<void> refreshStatus() async {
    try {
      // In a real app, this would use RevenueCat SDK
      // For now, we check Supabase premium status as fallback
      final supabasePro = await _checkSupabasePremiumStatus();
      _isPro = supabasePro;

      if (supabasePro) {
        _currentPlanName = '兑换码';
        _isYearlyPlan = false;
      } else {
        _currentPlanName = null;
        _isYearlyPlan = false;
        _expirationDate = null;
      }

      debugPrint('RevenueCat isPro = $_isPro, plan = $_currentPlanName');
    } catch (e) {
      debugPrint('RevenueCat refresh failed: $e');
    }
    notifyListeners();
  }

  Future<bool> _checkSupabasePremiumStatus() async {
    // Placeholder - in real app, check Supabase
    return false;
  }

  /// Login with user ID (sync with Supabase)
  Future<void> login(String userId) async {
    debugPrint('RevenueCat login: $userId');
    await refreshStatus();
  }

  /// Load offerings
  Future<void> loadOfferings() async {
    _isLoading = true;
    notifyListeners();

    try {
      // In real app, load from RevenueCat
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      _errorMessage = '加载订阅方案失败，请稍后重试';
      debugPrint('RevenueCat load offerings failed: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Purchase subscription
  Future<bool> purchase(String packageId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // In real app, call RevenueCat purchase
      await Future.delayed(const Duration(seconds: 1));
      _isPro = true;
      _currentPlanName = '月卡';
      _isYearlyPlan = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = '购买失败：$e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Restore purchases
  Future<bool> restorePurchases() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // In real app, call RevenueCat restore
      await Future.delayed(const Duration(seconds: 1));
      _isPro = true;
      _isLoading = false;
      notifyListeners();
      return _isPro;
    } catch (e) {
      _errorMessage = '恢复失败：$e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  void logout() {
    _isPro = false;
    _currentPlanName = null;
    _isYearlyPlan = false;
    _expirationDate = null;
    notifyListeners();
  }
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
