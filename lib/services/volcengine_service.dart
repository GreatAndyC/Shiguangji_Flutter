import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';

/// 火山引擎图片识别结果
class RecognitionResult {
  final String name;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final double confidence;

  const RecognitionResult({
    required this.name,
    required this.calories,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.confidence = 0,
  });
}

/// 火山引擎食物识别服务
class VolcengineService {
  static const String _baseUrl = 'https://visual.volcengineapi.com';
  static const String _apiVersion = '2022-08-31';
  static const String _action = 'FoodDetect';

  final Dio _dio;
  final String accessKeyId;
  final String secretAccessKey;

  VolcengineService({
    required this.accessKeyId,
    required this.secretAccessKey,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  /// 识别图片中的食物
  Future<List<RecognitionResult>> recognizeFood(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final base64Image = base64Encode(bytes);

    // TODO: 实现火山引擎 API 签名和请求
    // 参考: https://www.volcengine.com/docs/6757/79812

    final response = await _dio.post(
      '$_baseUrl/?Action=$_action&Version=$_apiVersion',
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          // TODO: 添加签名头部
        },
      ),
      data: jsonEncode({
        'image_base64': base64Image,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('识别失败: ${response.statusCode}');
    }

    final data = response.data;
    final results = <RecognitionResult>[];

    // TODO: 根据火山引擎返回格式解析
    // 临时示例结构
    if (data['results'] != null) {
      for (final item in data['results']) {
        results.add(RecognitionResult(
          name: item['name'] ?? '未知食物',
          calories: (item['calories'] ?? 0).toDouble(),
          protein: (item['protein'] ?? 0).toDouble(),
          fat: (item['fat'] ?? 0).toDouble(),
          carbs: (item['carbs'] ?? 0).toDouble(),
          confidence: (item['confidence'] ?? 0).toDouble(),
        ));
      }
    }

    return results;
  }
}
