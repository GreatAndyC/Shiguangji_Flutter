import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: 初始化 Isar 数据库
  // TODO: 初始化 Supabase
  // TODO: 初始化 RevenueCat
  runApp(const ProviderScope(child: ShiguangJiApp()));
}
