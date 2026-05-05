import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'providers/providers.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_flow.dart';

class ShiguangJiApp extends ConsumerWidget {
  const ShiguangJiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = ref.watch(isOnboardingCompleteProvider);

    return MaterialApp(
      title: '食光机',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: isComplete ? const MainShell() : const OnboardingFlow(),
    );
  }
}
