import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/local_db.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 初始化本地数据库
    await LocalDbService.init();
  } catch (e) {
    debugPrint('数据库初始化失败: $e');
  }

  // TODO: 初始化 Supabase
  // TODO: 初始化内购

  runApp(const ProviderScope(child: ShiguangJiApp()));
}
