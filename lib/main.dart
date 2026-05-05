import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/local_db.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化本地数据库
  await LocalDbService.init();

  // TODO: 初始化 Supabase
  // TODO: 初始化内购

  runApp(const ProviderScope(child: ShiguangJiApp()));
}
