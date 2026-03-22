import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Baidu AI Service Error types
class BaiduAIError implements Exception {
  final String message;

  BaiduAIError.missingAKSK() : message = '缺少百度 AK/SK';
  BaiduAIError.makeImageData() : message = '图片数据无效';
  BaiduAIError.http(int code, String msg) : message = '接口错误 $code：$msg';
  BaiduAIError.badJSON() : message = '返回解析失败';

  @override
  String toString() => message;
}

/// Dish candidate result
class DishCandidate {
  final String name;
  final double? probability;
  final String? calorie;
  final String? desc;
  final String? baikeURL;

  DishCandidate({
    required this.name,
    this.probability,
    this.calorie,
    this.desc,
    this.baikeURL,
  });
}

/// Dish result
class DishResult {
  final String name;
  final String? calorie;
  final double? probability;
  final String? baikeURL;
  final String? desc;

  DishResult({
    required this.name,
    this.calorie,
    this.probability,
    this.baikeURL,
    this.desc,
  });
}

/// Baidu AI Configuration
class BaiduConfig {
  static String? _apiKey;
  static String? _secretKey;

  static void setup({required String apiKey, required String secretKey}) {
    _apiKey = apiKey;
    _secretKey = secretKey;
  }

  static String get apiKey => _apiKey ?? '';
  static String get secretKey => _secretKey ?? '';
}

/// Baidu Token Provider - Token caching
class BaiduTokenProvider {
  static final BaiduTokenProvider shared = BaiduTokenProvider();

  String? _cachedToken;
  DateTime? _expiresAt;
  static const String _tokenURL = 'https://aip.baidubce.com/oauth/2.0/token';

  BaiduTokenProvider();

  Future<String> getAccessToken() async {
    // Check cache
    if (_cachedToken != null && _expiresAt != null &&
        _expiresAt!.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      return _cachedToken!;
    }

    if (BaiduConfig.apiKey.isEmpty || BaiduConfig.secretKey.isEmpty) {
      throw BaiduAIError.missingAKSK();
    }

    final uri = Uri.parse(_tokenURL).replace(
      queryParameters: {
        'grant_type': 'client_credentials',
        'client_id': BaiduConfig.apiKey,
        'client_secret': BaiduConfig.secretKey,
      },
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    );

    if (response.statusCode != 200) {
      throw BaiduAIError.http(response.statusCode, response.body);
    }

    final data = jsonDecode(response.body);

    if (data['error'] != null) {
      throw BaiduAIError.http(
        response.statusCode,
        data['error_description'] ?? data['error'],
      );
    }

    _cachedToken = data['access_token'];
    _expiresAt = DateTime.now().add(Duration(seconds: data['expires_in'] ?? 0));

    return _cachedToken!;
  }
}

/// Baidu AI Service
class BaiduAIService {
  static final BaiduAIService shared = BaiduAIService();

  BaiduAIService();

  /// Recognize dish candidates (returns list for UI filtering)
  Future<List<DishCandidate>> recognizeDishCandidates({
    required Uint8List imageBytes,
    int topNum = 5,
    int baikeNum = 1,
  }) async {
    final jpegData = _compressJpeg(imageBytes);
    if (jpegData == null) {
      throw BaiduAIError.makeImageData();
    }

    final base64Image = base64Encode(jpegData);
    final encodedImage = _formURLEncodeBase64(base64Image);
    final token = await BaiduTokenProvider.shared.getAccessToken();

    final uri = Uri.parse(
      'https://aip.baidubce.com/rest/2.0/image-classify/v2/dish',
    ).replace(queryParameters: {'access_token': token});

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      body: 'image=$encodedImage&top_num=$topNum${baikeNum > 0 ? '&baike_num=$baikeNum' : ''}',
    );

    if (response.statusCode != 200) {
      throw BaiduAIError.http(response.statusCode, response.body);
    }

    final data = jsonDecode(response.body);

    if (data['error_code'] != null) {
      throw BaiduAIError.http(data['error_code'], data['error_msg'] ?? '');
    }

    final items = data['result'] as List<dynamic>? ?? [];

    return items.map((item) {
      final baikeInfo = item['baike_info'];
      return DishCandidate(
        name: item['name'] ?? '',
        probability: _parseDouble(item['probability']),
        calorie: item['calorie']?.toString(),
        desc: baikeInfo?['description'],
        baikeURL: baikeInfo?['baike_url'],
      );
    }).toList();
  }

  /// Recognize dish (auto filter non-dish and select best)
  Future<DishResult> recognizeDish({
    required Uint8List imageBytes,
    int topNum = 5,
    int baikeNum = 1,
  }) async {
    final candidates = await recognizeDishCandidates(
      imageBytes: imageBytes,
      topNum: topNum,
      baikeNum: baikeNum,
    );

    final filtered = candidates
        .where((c) => c.name != '非菜')
        .toList()
      ..sort((a, b) => (b.probability ?? 0).compareTo(a.probability ?? 0));

    final best = filtered.isNotEmpty ? filtered.first : candidates.first;

    return DishResult(
      name: best.name,
      calorie: best.calorie,
      probability: best.probability,
      baikeURL: best.baikeURL,
      desc: best.desc,
    );
  }

  String _formURLEncodeBase64(String s) {
    return s
        .replaceAll('+', '%2B')
        .replaceAll('/', '%2F')
        .replaceAll('=', '%3D');
  }

  Uint8List? _compressJpeg(Uint8List imageBytes, {int maxSize = 4000000}) {
    // Simple compression - in real app use image package
    if (imageBytes.length <= maxSize) return imageBytes;
    return imageBytes;
  }

  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
