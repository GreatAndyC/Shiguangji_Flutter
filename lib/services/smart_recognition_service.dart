import 'package:flutter/foundation.dart';
import '../models/food/food_library_item.dart';
import '../models/food/user_food_item.dart';
import '../models/food/food_nutrients.dart';
import '../models/food/food_unit.dart';
import 'supabase_manager.dart';
import 'llm_service.dart';

/// 智能识别结果
class SmartFoodResult {
  final String name;
  final FoodNutrients? baseNutrients;
  final List<FoodUnit> units;
  final SmartFoodSource source;
  final String? category;
  double? estimatedWeight;
  String? thinking;

  SmartFoodResult({
    required this.name,
    this.baseNutrients,
    required this.units,
    required this.source,
    this.category,
    this.estimatedWeight,
    this.thinking,
  });
}

enum SmartFoodSource {
  database('数据库'),
  aiEstimation('AI 估算'),
  unknown('未识别');

  final String label;
  const SmartFoodSource(this.label);
}

enum SmartRecognitionError {
  invalidResponse('识别结果无效'),
  notFood('未识别到食物');

  final String message;
  const SmartRecognitionError(this.message);
}

/// 智能食物识别服务
class SmartRecognitionService extends ChangeNotifier {
  static final SmartRecognitionService shared = SmartRecognitionService();

  SmartRecognitionService();

  /// 执行智能识别流程
  Future<SmartFoodResult> identify({
    required Uint8List imageBytes,
    String? requestId,
    Function(String)? onThink,
    String imageDetail = 'low',
    String thinkingMode = 'disabled',
  }) async {
    // Step 1: 检查登录状态
    if (!SupabaseManager.shared.isAuthenticated) {
      throw SupabaseError.notAuthenticated;
    }

    try {
      // 调用 Supabase Edge Function 识别
      final result = await SupabaseManager.shared.recognizeFood(
        imageBytes: imageBytes,
        imageDetail: imageDetail,
        thinkingMode: thinkingMode,
      );

      print(
          '⚡️ [SmartRecognition] Supabase Edge 识别: ${result.name}, 估算克重: ${result.estimatedWeight}g');

      // 检查是否是非菜
      if (result.name == '非菜') {
        throw SmartRecognitionError.notFood;
      }

      // TODO: 查找本地数据库
      // 暂时返回 AI 识别结果
      if (result.caloriesPer100g > 0) {
        return SmartFoodResult(
          name: result.name,
          baseNutrients: FoodNutrients(
            calories: result.caloriesPer100g,
            carbs: result.carbsPer100g,
            protein: result.proteinPer100g,
            fat: result.fatPer100g,
          ),
          units: [const FoodUnit(name: '克', gramWeight: 100)],
          source: SmartFoodSource.aiEstimation,
          category: 'AI 识别',
          estimatedWeight: result.estimatedWeight.toDouble(),
          thinking: result.thinking,
        );
      }

      // 最终兜底
      return SmartFoodResult(
        name: result.name,
        baseNutrients: null,
        units: [const FoodUnit(name: '克', gramWeight: 100)],
        source: SmartFoodSource.unknown,
        category: null,
        estimatedWeight: result.estimatedWeight.toDouble(),
        thinking: result.thinking,
      );
    } catch (e) {
      if (e is SmartRecognitionError) rethrow;
      if (e is SupabaseError) rethrow;
      rethrow;
    }
  }

  /// 根据名称执行识别流程
  Future<SmartFoodResult> identifyByName({
    required String name,
  }) async {
    // TODO: 实现本地数据库查找
    // 暂时使用 LLM 估算
    if (LLMService.shared.isConfigured) {
      try {
        final (nutrients, units) =
            await LLMService.shared.estimateNutrients(name);
        return SmartFoodResult(
          name: name,
          baseNutrients: nutrients,
          units: units,
          source: SmartFoodSource.aiEstimation,
          category: 'AI 识别',
        );
      } catch (e) {
        print('⚠️ [SmartRecognition] AI 估算失败: $e');
      }
    }

    return SmartFoodResult(
      name: name,
      baseNutrients: null,
      units: [const FoodUnit(name: '克', gramWeight: 100)],
      source: SmartFoodSource.unknown,
      category: null,
    );
  }

  /// 去除中英文括号内容
  String _removeBrackets(String text) {
    return text
        .replaceAll(RegExp(r'（.*?）'), '')
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim();
  }

  /// 在本地数据库中查找（智能模糊匹配）
  FoodLibraryItem? findInDatabase(String name) {
    // TODO: 实现完整的模糊匹配逻辑
    return null;
  }

  /// 在用户自定义数据库中查找
  UserFoodItem? findInUserDatabase(String name) {
    // TODO: 实现用户食物库查找
    return null;
  }
}
