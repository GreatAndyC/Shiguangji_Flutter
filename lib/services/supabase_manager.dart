import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Supabase 错误类型
enum SupabaseError {
  notAuthenticated('用户未登录'),
  parseError('数据解析失败'),
  networkError('网络请求失败'),
  serverError('服务器错误'),
  quotaExceeded('今日识别次数已达上限'),
  userBanned('账号已被封禁/限制');

  final String message;
  const SupabaseError(this.message);
}

/// 识别结果
class RecognitionResult {
  final String name;
  final int estimatedWeight;
  final double caloriesPer100g;
  final double carbsPer100g;
  final double proteinPer100g;
  final double fatPer100g;
  final String description;
  final String? thinking;
  final int? tokensUsed;

  RecognitionResult({
    required this.name,
    required this.estimatedWeight,
    required this.caloriesPer100g,
    required this.carbsPer100g,
    required this.proteinPer100g,
    required this.fatPer100g,
    required this.description,
    this.thinking,
    this.tokensUsed,
  });
}

/// 兑换结果
class RedeemResult {
  final bool success;
  final int? durationDays;
  final String message;

  RedeemResult({
    required this.success,
    this.durationDays,
    required this.message,
  });
}

/// Premium 状态
class PremiumStatus {
  final bool isPremium;
  final DateTime? expiresAt;
  final String? source;

  PremiumStatus({
    required this.isPremium,
    this.expiresAt,
    this.source,
  });
}

/// Supabase 管理器
class SupabaseManager {
  static final SupabaseManager shared = SupabaseManager();

  // 公开的 Supabase 配置
  final String supabaseURL = 'https://tbmejkvozodfdfllzffq.supabase.co';
  final String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRibWVqa3Zvem9kZmRmbGx6ZmZxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA1MjAyMTEsImV4cCI6MjA4NjA5NjIxMX0.NmHPJGx7TmRPmStscSXx0IkMiO2Wo56kkb-YWyt7lno';

  // Session Storage Keys
  static const String _accessTokenKey = 'supabase_access_token';
  static const String _refreshTokenKey = 'supabase_refresh_token';
  static const String _expiresAtKey = 'supabase_expires_at';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  SupabaseManager();

  // MARK: - Auth Methods

  /// 使用 Apple Identity Token 登录 Supabase
  Future<bool> signInWithApple(String identityToken) async {
    try {
      final uri = Uri.parse('$supabaseURL/auth/v1/token?grant_type=id_token');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'apikey': supabaseAnonKey,
        },
        body: jsonEncode({
          'provider': 'apple',
          'id_token': identityToken,
        }),
      );

      if (response.statusCode != 200) {
        print('❌ Supabase Auth error: ${response.body}');
        throw SupabaseError.serverError;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;
      final expiresIn = data['expires_in'] as int;

      // 安全存储
      await _secureStorage.write(key: _accessTokenKey, value: accessToken);
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
      await _secureStorage.write(
        key: _expiresAtKey,
        value: DateTime.now()
            .add(Duration(seconds: expiresIn))
            .millisecondsSinceEpoch
            .toString(),
      );

      print('✅ Supabase Auth 登录成功');
      return true;
    } catch (e) {
      print('❌ Supabase Auth failed: $e');
      return false;
    }
  }

  /// 获取当前有效的 Access Token
  Future<String> getAccessToken() async {
    final accessToken = await _secureStorage.read(key: _accessTokenKey);
    final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
    final expiresAtStr = await _secureStorage.read(key: _expiresAtKey);

    if (accessToken == null || refreshToken == null) {
      throw SupabaseError.notAuthenticated;
    }

    if (expiresAtStr != null) {
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(
        int.parse(expiresAtStr),
      );

      // 如果 Token 还有 5 分钟以上有效期，直接返回
      if (expiresAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
        return accessToken;
      }
    }

    // 刷新 Token
    return _refreshSession(refreshToken);
  }

  /// 刷新 Session
  Future<String> _refreshSession(String refreshToken) async {
    final uri =
        Uri.parse('$supabaseURL/auth/v1/token?grant_type=refresh_token');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'apikey': supabaseAnonKey,
      },
      body: jsonEncode({'refresh_token': refreshToken}),
    );

    if (response.statusCode != 200) {
      signOut();
      throw SupabaseError.notAuthenticated;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final newAccessToken = data['access_token'] as String;
    final newRefreshToken = data['refresh_token'] as String;
    final expiresIn = data['expires_in'] as int;

    await _secureStorage.write(key: _accessTokenKey, value: newAccessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: newRefreshToken);
    await _secureStorage.write(
      key: _expiresAtKey,
      value: DateTime.now()
          .add(Duration(seconds: expiresIn))
          .millisecondsSinceEpoch
          .toString(),
    );

    print('🔄 Supabase Session 已刷新');
    return newAccessToken;
  }

  /// 登出
  Future<void> signOut() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _expiresAtKey);
    print('👋 Supabase Session 已清除');
  }

  /// 检查是否已登录
  bool get isAuthenticated {
    // 同步检查 - 需要异步验证用 isAuthenticatedAsync
    return _cachedAccessToken != null;
  }

  String? _cachedAccessToken;

  Future<bool> isAuthenticatedAsync() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    return token != null;
  }

  /// 获取当前用户 ID（从 JWT Token 解析）
  String? get currentUserId {
    final accessToken = _cachedAccessToken;
    if (accessToken == null) return null;

    // JWT 格式: header.payload.signature
    final parts = accessToken.split('.');
    if (parts.length != 3) return null;

    // 解码 payload
    var payload = parts[1];
    payload = payload.replaceAll('-', '+').replaceAll('_', '/');
    while (payload.length % 4 != 0) {
      payload += '=';
    }

    try {
      final payloadData = base64Decode(payload);
      final json = jsonDecode(utf8.decode(payloadData)) as Map<String, dynamic>;
      return json['sub'] as String?;
    } catch (e) {
      return null;
    }
  }

  // MARK: - Recognition Methods

  /// 识别食物
  Future<RecognitionResult> recognizeFood({
    required Uint8List imageBytes,
    String imageDetail = 'low',
    String thinkingMode = 'disabled',
  }) async {
    final accessToken = await getAccessToken();
    final uri = Uri.parse('$supabaseURL/functions/v1/recognize-food');

    final base64Image = base64Encode(imageBytes);

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $supabaseAnonKey',
        'X-User-Token': accessToken,
        'apikey': supabaseAnonKey,
      },
      body: jsonEncode({
        'image_base64': base64Image,
        'image_detail': imageDetail,
        'thinking_mode': thinkingMode,
      }),
    );

    if (response.statusCode == 401) {
      throw SupabaseError.notAuthenticated;
    }

    if (response.statusCode != 200) {
      throw SupabaseError.serverError;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (data['error'] != null) {
      throw SupabaseError.serverError;
    }

    final foodData = data['data'] as Map<String, dynamic>?;
    if (foodData == null) {
      throw SupabaseError.parseError;
    }

    return RecognitionResult(
      name: foodData['name'] as String? ?? '未识别',
      estimatedWeight: foodData['weight_g'] as int? ?? 100,
      caloriesPer100g: (foodData['calories_per_100g'] as num?)?.toDouble() ?? 0,
      carbsPer100g: (foodData['carbs_per_100g'] as num?)?.toDouble() ?? 0,
      proteinPer100g: (foodData['protein_per_100g'] as num?)?.toDouble() ?? 0,
      fatPer100g: (foodData['fat_per_100g'] as num?)?.toDouble() ?? 0,
      description: foodData['description'] as String? ?? '',
      thinking: data['thinking'] as String?,
      tokensUsed: data['usage']?['total_tokens'] as int?,
    );
  }

  /// 预热 AI 识别接口
  void warmupAI() {
    Future.microtask(() async {
      try {
        final uri = Uri.parse('$supabaseURL/functions/v1/recognize-food');

        await http.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $supabaseAnonKey',
            'apikey': supabaseAnonKey,
          },
          body: jsonEncode({'is_warmup': true}),
        );
        print('🔥 [Supabase] AI 预热请求完成');
      } catch (e) {
        print('⚠️ [Supabase] AI 预热请求失败: $e');
      }
    });
  }

  // MARK: - Redeem Code

  /// 兑换码兑换订阅
  Future<RedeemResult> redeemCode(String code) async {
    final accessToken = await getAccessToken();
    final uri = Uri.parse('$supabaseURL/functions/v1/redeem-code');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $supabaseAnonKey',
        'X-User-Token': accessToken,
        'apikey': supabaseAnonKey,
      },
      body: jsonEncode({'code': code.trim().toUpperCase()}),
    );

    if (response.statusCode != 200) {
      throw SupabaseError.serverError;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return RedeemResult(
      success: data['success'] as bool? ?? false,
      durationDays: data['duration_days'] as int?,
      message: data['message'] as String? ?? data['error'] as String? ?? '兑换失败',
    );
  }

  /// 查询 Premium 状态
  Future<PremiumStatus> checkPremiumStatus() async {
    final userId = currentUserId;
    if (userId == null) {
      return PremiumStatus(isPremium: false);
    }

    try {
      final uri = Uri.parse(
        '$supabaseURL/rest/v1/user_quotas?user_id=eq.$userId&select=is_premium,premium_expires_at,premium_source',
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer ${await getAccessToken()}',
          'apikey': supabaseAnonKey,
        },
      );

      if (response.statusCode != 200) {
        return PremiumStatus(isPremium: false);
      }

      final data = jsonDecode(response.body) as List;
      if (data.isEmpty) {
        return PremiumStatus(isPremium: false);
      }

      final row = data.first as Map<String, dynamic>;
      if (row['is_premium'] != true) {
        return PremiumStatus(isPremium: false);
      }

      DateTime? expiresAt;
      if (row['premium_expires_at'] != null) {
        expiresAt = DateTime.tryParse(row['premium_expires_at'] as String);
      }

      if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
        return PremiumStatus(
          isPremium: false,
          expiresAt: expiresAt,
          source: row['premium_source'] as String?,
        );
      }

      return PremiumStatus(
        isPremium: true,
        expiresAt: expiresAt,
        source: row['premium_source'] as String?,
      );
    } catch (e) {
      return PremiumStatus(isPremium: false);
    }
  }

  /// 同步 Premium 状态到后端
  Future<void> syncPremiumStatus(bool isPro, {String source = 'revenuecat'}) async {
    if (!isAuthenticated) return;

    try {
      final accessToken = await getAccessToken();
      final uri = Uri.parse('$supabaseURL/functions/v1/sync-premium');

      await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $supabaseAnonKey',
          'X-User-Token': accessToken,
          'apikey': supabaseAnonKey,
        },
        body: jsonEncode({'is_pro': isPro, 'source': source}),
      );
    } catch (e) {
      print('⚠️ [Sync] Pro 状态同步失败: $e');
    }
  }
}
