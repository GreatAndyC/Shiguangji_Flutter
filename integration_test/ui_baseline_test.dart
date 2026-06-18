import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shiguangji_flutter/app.dart';
import 'package:shiguangji_flutter/models/user/app_settings.dart';
import 'package:shiguangji_flutter/models/user/user_profile.dart';
import 'package:shiguangji_flutter/services/local_db.dart';

const bool _enableInternalScreenshots = bool.fromEnvironment(
  'ENABLE_INTERNAL_SCREENSHOTS',
  defaultValue: true,
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await LocalDbService.init();
  });

  testWidgets('主导航 UI 基线截图', (tester) async {
    await _resetAndSeedBaselineData();

    await tester.pumpWidget(
      const ProviderScope(
        child: ShiguangJiApp(enableErrorBoundary: false),
      ),
    );
    await tester.pumpAndSettle();

    if (!Platform.isIOS && _enableInternalScreenshots) {
      // Android 需要在首帧稳定后再切换截图模式，否则容易读不到像素缓冲。
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    await _captureIfEnabled(binding, '01-home-main');

    await tester.tap(find.byKey(const Key('home_floating_menu_toggle')));
    await tester.pumpAndSettle();
    await _captureIfEnabled(binding, '02-home-fab-expanded');

    await tester.tapAt(const Offset(32, 120));
    await tester.pumpAndSettle();

    await tester.tap(find.text('统计'));
    await tester.pumpAndSettle();
    await _captureIfEnabled(binding, '03-main-stats');

    await tester.tap(find.text('历史'));
    await tester.pumpAndSettle();
    await _captureIfEnabled(binding, '04-main-history');

    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();
    await _captureIfEnabled(binding, '05-main-ai');

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await _captureIfEnabled(binding, '06-main-settings');
  });
}

Future<void> _captureIfEnabled(
  IntegrationTestWidgetsFlutterBinding binding,
  String screenshotName,
) async {
  if (!_enableInternalScreenshots) {
    return;
  }
  await binding.takeScreenshot(screenshotName);
}

Future<void> _resetAndSeedBaselineData() async {
  await LocalDbService.resetAllData();
  await LocalDbService.saveUserProfile(
    UserProfile(
      nickname: '',
      dailyCalorieTarget: 1850,
      dailyWaterTarget: 2000,
      hasCompletedOnboarding: true,
    ),
  );
  await LocalDbService.saveAppSettings(
    AppSettings(
      language: 'zh',
      notificationsEnabled: true,
      breakfastStartHour: 7,
      lunchStartHour: 12,
      dinnerStartHour: 18,
    ),
  );
  await LocalDbService.saveAiConsentGranted(true);
}
