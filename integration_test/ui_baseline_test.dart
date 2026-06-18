import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shiguangji_flutter/app.dart';
import 'package:shiguangji_flutter/models/user/app_settings.dart';
import 'package:shiguangji_flutter/models/user/user_profile.dart';
import 'package:shiguangji_flutter/services/local_db.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await LocalDbService.init();
  });

  testWidgets('主导航 UI 基线截图', (tester) async {
    await _resetAndSeedBaselineData();
    if (!Platform.isIOS) {
      await binding.convertFlutterSurfaceToImage();
    }

    await tester.pumpWidget(
      const ProviderScope(
        child: ShiguangJiApp(enableErrorBoundary: false),
      ),
    );
    await tester.pumpAndSettle();

    await binding.takeScreenshot('01-home-main');

    await tester.tap(find.byKey(const Key('home_floating_menu_toggle')));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('02-home-fab-expanded');

    await tester.tapAt(const Offset(32, 120));
    await tester.pumpAndSettle();

    await tester.tap(find.text('统计'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('03-main-stats');

    await tester.tap(find.text('历史'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('04-main-history');

    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05-main-ai');

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('06-main-settings');
  });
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
