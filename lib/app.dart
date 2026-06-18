import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'providers/providers.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_flow.dart';

class ShiguangJiApp extends ConsumerWidget {
  final bool enableErrorBoundary;

  const ShiguangJiApp({
    super.key,
    this.enableErrorBoundary = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = ref.watch(isOnboardingCompleteProvider);
    final appSettings = ref.watch(runtimeAppSettingsProvider);
    final locale = switch (appSettings?.language) {
      'en' => const Locale('en'),
      _ => const Locale('zh'),
    };
    final themeMode = switch (appSettings?.isDarkMode) {
      true => ThemeMode.dark,
      false => ThemeMode.light,
      null => ThemeMode.system,
    };

    return MaterialApp(
      title: '食光机',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [
        Locale('zh'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: isComplete ? const MainShell() : const OnboardingFlow(),
      builder: (context, child) {
        if (enableErrorBoundary) {
          // 错误边界
          ErrorWidget.builder = (details) {
            return Material(
              child: Container(
                color: Colors.white,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      '启动错误:\n${details.exception}',
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ),
                ),
              ),
            );
          };
        }
        return child ?? const SizedBox();
      },
    );
  }
}
