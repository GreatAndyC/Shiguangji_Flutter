import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 本地记录刷新版本，用于触发各页重新读取 Hive 数据。
final recordsVersionProvider = StateProvider<int>((ref) {
  return 0;
});
