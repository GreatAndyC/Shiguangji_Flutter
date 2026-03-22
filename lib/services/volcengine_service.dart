import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Volcengine Service
/// ByteDance Doubao/Volcengine AI integration for food recognition
class VolcengineService {
  static final VolcengineService shared = VolcengineService();

  static const String _baseURL = 'https://ark.cn-beijing.volces.com/api/v3/chat/completions';

  VolcengineService();


  /// Recognize dish with streaming support
  Future<VolcengineResult> recognizeDish({
    required Uint8List imageBytes,
    required String apiKey,
    required String endpointID,
    String imageDetail = 'low',
    String thinkingMode = 'disabled',
    void Function(String)? onThink,
  }) async {
    debugPrint('Volcengine params | Image mode: ${imageDetail == 'high' ? 'High' : 'Low'} | Thinking: $thinkingMode');
    onThink?.call('【参数配置】\n图片分析模式: ${imageDetail == 'high' ? '高清' : '快速'}\n\n【开始识别】\n');

    if (apiKey.isEmpty || endpointID.isEmpty) {
      throw VolcengineError.missingConfig();
    }

    // Compress image
    final maxDim = imageDetail == 'high' ? 2048.0 : 800.0;
    final jpegData = _compressJpeg(imageBytes, maxDimension: maxDim);
    if (jpegData == null) {
      throw VolcengineError.makeImageData();
    }
    final base64Image = base64Encode(jpegData);

    final uri = Uri.parse(_baseURL);
    final request = http.Request('POST', uri);
    request.headers.addAll({
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    });

    // Build prompt
    const prompt = '''
你是一个资深的营养学专家和视觉识别专家。你的核心任务是精准识别食物并根据物理规律估算重量。

请严格分两步执行任务：

第一步：【深度物理推理】
请在 [THINKING] ... [/THINKING] 标签内，一步步进行空间与物理分析...

第二步：【输出结果】
请在 [JSON] ... [/JSON] 标签内，输出最终 JSON。

JSON 格式要求：
{
    "name": "食物名称",
    "weight_g": 估算总克重,
    "calories_per_100g": 0.0,
    "carbs_per_100g": 0.0,
    "protein_per_100g": 0.0,
    "fat_per_100g": 0.0,
    "description": "简短描述"
}
''';

    final messages = [
      {
        'role': 'user',
        'content': [
          {'type': 'text', 'text': prompt},
          {
            'type': 'image_url',
            'image_url': {
              'url': 'data:image/jpeg;base64,$base64Image',
              'detail': imageDetail,
            }
          }
        ]
      }
    ];

    final body = {
      'model': endpointID,
      'messages': messages,
      'stream': true,
      'temperature': 0.1,
      'max_completion_tokens': thinkingMode == 'enabled' ? 8192 : 2048,
      'thinking': {'type': thinkingMode},
      'stream_options': {'include_usage': true},
    };

    request.body = jsonEncode(body);

    final streamedResponse = await request.send().timeout(const Duration(minutes: 5));
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw VolcengineError.badResponse();
    }

    // Parse SSE stream
    var fullContent = '';
    int? promptTokens;
    int? completionTokens;

    // For simplicity, use non-streaming approach
    // In real app, parse SSE lines from response.body
    final lines = response.body.split('\n');
    for (final line in lines) {
      if (line.startsWith('data:')) {
        final dataStr = line.substring(5).trim();
        if (dataStr == '[DONE]') break;

        try {
          final data = jsonDecode(dataStr);
          if (data['choices']?[0]?['delta']?['content'] != null) {
            final delta = data['choices'][0]['delta']['content'];
            fullContent += delta;
            onThink?.call(delta);
          }
          if (data['usage'] != null) {
            promptTokens = data['usage']['prompt_tokens'];
            completionTokens = data['usage']['completion_tokens'];
          }
        } catch (_) {
          // Skip malformed JSON
        }
      }
    }

    // Extract JSON from content
    return _parseVolcengineResult(fullContent, promptTokens, completionTokens);
  }

  VolcengineResult _parseVolcengineResult(
    String content,
    int? promptTokens,
    int? completionTokens,
  ) {
    // Find JSON block
    final jsonStart = content.indexOf('[JSON]');
    final jsonEnd = content.indexOf('[/JSON]');

    if (jsonStart == -1 || jsonEnd == -1) {
      throw VolcengineError.parseError();
    }

    var jsonStr = content.substring(jsonStart + 7, jsonEnd).trim();
    jsonStr = _cleanJsonString(jsonStr);

    try {
      final data = jsonDecode(jsonStr);
      return VolcengineResult(
        name: data['name'] ?? '未识别',
        estimatedWeight: data['weight_g'] ?? 100,
        caloriesPer100g: (data['calories_per_100g'] ?? 0).toDouble(),
        carbsPer100g: (data['carbs_per_100g'] ?? 0).toDouble(),
        proteinPer100g: (data['protein_per_100g'] ?? 0).toDouble(),
        fatPer100g: (data['fat_per_100g'] ?? 0).toDouble(),
        description: data['description'] ?? '已识别',
        thinking: _extractThinking(content),
        usage: promptTokens != null && completionTokens != null
            ? TokenUsage(prompt: promptTokens, completion: completionTokens, total: promptTokens + completionTokens)
            : null,
      );
    } catch (e) {
      throw VolcengineError.parseError();
    }
  }

  String? _extractThinking(String content) {
    final thinkStart = content.indexOf('[THINKING]');
    final thinkEnd = content.indexOf('[/THINKING]');

    if (thinkStart == -1 || thinkEnd == -1) return null;
    return content.substring(thinkStart + 11, thinkEnd).trim();
  }

  String _cleanJsonString(String input) {
    var clean = input.trim();
    if (clean.startsWith('```json')) {
      clean = clean.substring(7);
    }
    if (clean.startsWith('```')) {
      clean = clean.substring(3);
    }
    if (clean.endsWith('```')) {
      clean = clean.substring(0, clean.length - 3);
    }
    return clean.trim();
  }

  Uint8List? _compressJpeg(Uint8List bytes, {required double maxDimension}) {
    // In a real app, use image package to resize
    // For now, return as-is if under 4MB
    if (bytes.length <= 4000000) return bytes;
    // Simple truncation for demo - real app should resize
    return bytes;
  }
}

/// Volcengine Result
class VolcengineResult {
  final String name;
  final int estimatedWeight;
  final double caloriesPer100g;
  final double carbsPer100g;
  final double proteinPer100g;
  final double fatPer100g;
  final String description;
  final String? thinking;
  final TokenUsage? usage;

  VolcengineResult({
    required this.name,
    required this.estimatedWeight,
    required this.caloriesPer100g,
    required this.carbsPer100g,
    required this.proteinPer100g,
    required this.fatPer100g,
    required this.description,
    this.thinking,
    this.usage,
  });

  bool get hasNutritionData =>
      caloriesPer100g > 0 || carbsPer100g > 0 || proteinPer100g > 0 || fatPer100g > 0;
}

/// Token Usage
class TokenUsage {
  final int prompt;
  final int completion;
  final int total;

  TokenUsage({
    required this.prompt,
    required this.completion,
    required this.total,
  });
}

/// Volcengine Error
class VolcengineError implements Exception {
  final String message;
  VolcengineError(this.message);

  factory VolcengineError.missingConfig() => VolcengineError('请先配置火山引擎 API Key 和接入点 ID');
  factory VolcengineError.makeImageData() => VolcengineError('图片数据无效');
  factory VolcengineError.badResponse() => VolcengineError('服务器响应错误');
  factory VolcengineError.parseError() => VolcengineError('结果解析失败');

  @override
  String toString() => message;
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
