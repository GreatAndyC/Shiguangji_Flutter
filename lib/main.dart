import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/llm_service.dart';
import 'views/main/main_tab_view.dart';
import 'views/onboarding/onboarding_view.dart';
import 'views/auth/login_view.dart';
import 'package:shiguangji/models/user/app_settings.dart';

import 'package:shiguangji/viewmodels/home_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化存储服务
  await StorageService.shared.init();

  // 初始化 LLM 服务
  LLMService.shared.configure(const AppSettings());

  runApp(const ShiguangJiApp());
}


class ShiguangJiApp extends StatelessWidget {
  const ShiguangJiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LLMService.shared),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        Provider(create: (_) => StorageService.shared),
      ],
      child: MaterialApp(
        title: '食光机',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.orange,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        home: const AppRoot(),
      ),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _isInitialized = false;
  bool _hasCompletedOnboarding = false;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // 检查是否已完成 onboarding
    final hasCompleted = StorageService.shared.hasCompletedOnboarding();
    setState(() {
      _hasCompletedOnboarding = hasCompleted;
      _isLoggedIn = SupabaseManager.shared.isAuthenticated;
      _isInitialized = true;
    });
  }

  void _onOnboardingComplete() async {
    await StorageService.shared.setOnboardingComplete(true);
    setState(() {
      _hasCompletedOnboarding = true;
    });
  }

  void _onLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // 未完成 onboarding
    if (!_hasCompletedOnboarding) {
      return OnboardingView(onComplete: _onOnboardingComplete);
    }

    // 未登录
    if (!_isLoggedIn) {
      return LoginView(
        onLoginSuccess: _onLoginSuccess,
        onSkip: _onLoginSuccess,
      );
    }

    // 已登录，显示主界面
    return const MainTabView();
  }
}

// Placeholder for SupabaseManager
class SupabaseManager {
  static final SupabaseManager shared = SupabaseManager();
  bool get isAuthenticated => false;
}
