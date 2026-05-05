import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'screens/main_shell.dart';

class ShiguangJiApp extends StatelessWidget {
  const ShiguangJiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '食光机',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}
