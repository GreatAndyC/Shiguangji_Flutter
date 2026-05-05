import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase 服务（仅用于额度统计）
class SupabaseService {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  static SupabaseClient get client => Supabase.instance.client;

  /// 初始化
  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  /// 匿名登录（获取游客身份，用于配额统计）
  static Future<void> signInAnonymously() async {
    await client.auth.signInAnonymously();
  }

  /// 获取当前用户 ID
  static String? get currentUserId => client.auth.currentUser?.id;

  /// 上报 token 使用量
  static Future<void> logTokenUsage({
    required int inputTokens,
    required int outputTokens,
  }) async {
    final userId = currentUserId;
    if (userId == null) return;

    await client.from('token_usage').insert({
      'user_id': userId,
      'input_tokens': inputTokens,
      'output_tokens': outputTokens,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// 检查用户配额
  static Future<Map<String, dynamic>?> getUserQuota() async {
    final userId = currentUserId;
    if (userId == null) return null;

    final response = await client
        .from('user_quotas')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    return response;
  }
}
