import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Backend Configuration
class BackendConfig {
  // TODO: Update this to your server IP
  static const String baseURL = 'http://192.168.1.4:8000';
}

/// API Error types
class APIError implements Exception {
  final String message;

  APIError.invalidURL() : message = 'URL地址无效。';
  APIError.compressionFailed() : message = '图片压缩失败，请尝试换一张图片。';
  APIError.serverError(int statusCode, String detail)
      : message = '服务器错误 $statusCode：$detail';
  APIError.decodingFailed(String detail)
      : message = '数据解析失败：$detail';

  @override
  String toString() => message;
}

/// Backend Service - Core image upload and AI recognition
class BackendService {
  static final BackendService shared = BackendService();

  BackendService();

  /// Upload image to FastAPI backend for AI recognition
  /// Returns DishRecordDTO with ID and URL
  Future<DishRecordDTO> uploadImageToFastAPI(Uint8List imageBytes) async {
    final uri = Uri.parse('${BackendConfig.baseURL}/upload');

    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: 'dish_image.jpeg',
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw APIError.serverError(response.statusCode, response.body);
    }

    try {
      const decoder = JsonDecoder();
      final data = decoder.convert(response.body);
      return DishRecordDTO.fromJson(data);
    } catch (e) {
      throw APIError.decodingFailed(e.toString());
    }
  }
}

/// Dish Record Data Transfer Object
class DishRecordDTO {
  final String id;
  final String url;
  final String name;
  final int calories;
  final int carbs;
  final int protein;
  final int fat;
  final DateTime createdAt;

  DishRecordDTO({
    required this.id,
    required this.url,
    required this.name,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.createdAt,
  });

  factory DishRecordDTO.fromJson(Map<String, dynamic> json) {
    return DishRecordDTO(
      id: json['id'] ?? '',
      url: json['url'] ?? '',
      name: json['name'] ?? '',
      calories: json['calories'] ?? 0,
      carbs: json['carbs'] ?? 0,
      protein: json['protein'] ?? 0,
      fat: json['fat'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'name': name,
    'calories': calories,
    'carbs': carbs,
    'protein': protein,
    'fat': fat,
    'created_at': createdAt.toIso8601String(),
  };
}
