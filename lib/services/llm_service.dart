import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/enums/model_enums.dart';
import '../models/chat/chat_session.dart';
import '../models/food/food_nutrients.dart';
import '../models/food/food_unit.dart';
import '../models/user/app_settings.dart';
import 'supabase_manager.dart';

/// LLM Service Error
class LLMError implements Exception {
  final String message;

  LLMError.missingApiKey() : message = '未配置 API Key，请在设置中完善 AI 服务配置';
  LLMError.invalidURL() : message = '无效的 API 请求地址';
  LLMError.httpError(int code, String msg) : message = '请求失败 ($code): $msg';
  LLMError.decodingError() : message = '解析响应失败';
  LLMError.networkError(String msg) : message = '网络错误: $msg';
  LLMError.unserializableBody() : message = '请求体序列化失败';
  LLMError.streamingError(String msg) : message = '流式传输错误: $msg';

  LLMError(this.message);

  @override
  String toString() => message;
}

/// LLM Service - AI Chat unified interface
class LLMService extends ChangeNotifier {
  static final LLMService shared = LLMService();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isStreaming = false;
  String? _errorMessage;
  String _streamingContent = '';
  ChatSession? _currentSession;
  AppSettings? _settings;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isStreaming => _isStreaming;
  String? get errorMessage => _errorMessage;
  String get streamingContent => _streamingContent;
  ChatSession? get currentSession => _currentSession;

  LLMService();

  bool get isConfigured {
    if (_settings == null) return false;
    final provider = _settings!.selectedLLMProvider;
    switch (provider) {
      case LLMProvider.gemini:
        return _settings!.chatApiKey.isNotEmpty;
      case LLMProvider.deepSeek:
        return _settings!.deepSeekApiKey.isNotEmpty;
      case LLMProvider.openAI:
        return _settings!.openAIKey.isNotEmpty;
      case LLMProvider.custom:
        return _settings!.customBaseURL.isNotEmpty && _settings!.customApiKey.isNotEmpty;
      case LLMProvider.supabase:
        return true;
    }
  }

  bool get canEstimateNutrients => _settings != null && isConfigured;

  void configure(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void startNewSession() {
    _currentSession = null;
    _messages = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  void loadSession(ChatSession session) {
    _currentSession = session;
    _messages = List.from(session.messages)..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    notifyListeners();
  }

  void clearMessages() => startNewSession();

  // MARK: - Send Message (Streaming)

  Future<void> sendMessage(String userMessage, {String? context}) async {
    if (!isConfigured) {
      _errorMessage = '服务未配置';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _isStreaming = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final provider = _settings!.selectedLLMProvider;

      switch (provider) {
        case LLMProvider.gemini:
          await _streamGeminiAPI(userMessage, context: context);
          break;
        case LLMProvider.supabase:
          await _streamSupabaseAPI(userMessage, context: context);
          break;
        case LLMProvider.deepSeek:
        case LLMProvider.openAI:
        case LLMProvider.custom:
          await _streamOpenAICompatibleAPI(userMessage, context: context);
          break;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    _isStreaming = false;
    notifyListeners();
  }

  void stopGeneration() {
    _isStreaming = false;
    _isLoading = false;
    notifyListeners();
  }

  // MARK: - Gemini Streaming API

  Future<void> _streamGeminiAPI(String userMessage, {String? context}) async {
    final apiKey = _settings!.chatApiKey;
    final modelName = _settings!.geminiModelName.isEmpty ? 'gemini-2.0-flash' : _settings!.geminiModelName;
    final baseURL = 'https://generativelanguage.googleapis.com/v1beta/models/$modelName:streamGenerateContent';

    final uri = Uri.parse('$baseURL?key=$apiKey&alt=sse');

    final contents = <Map<String, dynamic>>[];

    // Add context if provided
    if (context != null && context.isNotEmpty) {
      contents.add({
        'role': 'user',
        'parts': [
          {'text': '【健康数据上下文】\n$context\n\n【用户问题】\n$userMessage'}
        ]
      });
    } else {
      contents.add({
        'role': 'user',
        'parts': [{'text': userMessage}]
      });
    }

    final requestBody = {
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'topP': 0.9,
        'maxOutputTokens': 1024,
      }
    };

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'Gemini API 请求失败');
    }

    // Parse SSE response
    final lines = response.body.split('\n');
    for (final line in lines) {
      if (line.startsWith('data: ')) {
        final jsonStr = line.substring(6);
        try {
          final data = jsonDecode(jsonStr);
          final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
          if (text != null) {
            _streamingContent += text;
            notifyListeners();
          }
        } catch (_) {}
      }
    }

    _messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSession?.id ?? '',
      role: 'assistant',
      content: _streamingContent,
      timestamp: DateTime.now(),
    ));
  }

  // MARK: - Supabase Streaming API

  Future<void> _streamSupabaseAPI(String userMessage, {String? context}) async {
    await SupabaseManager.shared.getAccessToken();
    final uri = Uri.parse('${SupabaseManager.shared.supabaseURL}/functions/v1/chat-completion');

    final messagesList = <Map<String, String>>[];

    if (context != null && context.isNotEmpty) {
      messagesList.add({'role': 'system', 'content': '【健康数据上下文】\n$context'});
    }
    messagesList.add({'role': 'user', 'content': userMessage});

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${SupabaseManager.shared.supabaseAnonKey}',
        'apikey': SupabaseManager.shared.supabaseAnonKey,
      },
      body: jsonEncode({
        'messages': messagesList,
        'stream': true,
        'max_tokens': 1024,
      }),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'Supabase API 请求失败');
    }

    // Parse SSE
    final lines = response.body.split('\n');
    for (final line in lines) {
      if (line.startsWith('data:')) {
        final dataStr = line.substring(5).trim();
        if (dataStr == '[DONE]') break;

        try {
          final data = jsonDecode(dataStr);
          final content = data['choices']?[0]?['delta']?['content'];
          if (content != null && content.isNotEmpty) {
            _streamingContent += content;
            notifyListeners();
          }
        } catch (_) {}
      }
    }

    _messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSession?.id ?? '',
      role: 'assistant',
      content: _streamingContent,
      timestamp: DateTime.now(),
    ));
  }

  // MARK: - OpenAI Compatible Streaming API

  Future<void> _streamOpenAICompatibleAPI(String userMessage, {String? context}) async {
    final provider = _settings!.selectedLLMProvider;
    var baseURL = '';
    var apiKey = '';
    var model = '';

    switch (provider) {
      case LLMProvider.deepSeek:
        baseURL = 'https://api.deepseek.com/chat/completions';
        apiKey = _settings!.deepSeekApiKey;
        model = _settings!.deepSeekModelName.isEmpty ? 'deepseek-chat' : _settings!.deepSeekModelName;
        break;
      case LLMProvider.openAI:
        baseURL = 'https://api.openai.com/v1/chat/completions';
        apiKey = _settings!.openAIKey;
        model = _settings!.openAIModelName.isEmpty ? 'gpt-4o-mini' : _settings!.openAIModelName;
        break;
      case LLMProvider.custom:
        baseURL = _settings!.customBaseURL;
        if (!baseURL.endsWith('/chat/completions')) {
          baseURL += baseURL.endsWith('/') ? 'chat/completions' : '/chat/completions';
        }
        apiKey = _settings!.customApiKey;
        model = _settings!.customModelName.isEmpty ? 'default' : _settings!.customModelName;
        break;
      default:
        throw LLMError.invalidURL();
    }

    final messagesList = <Map<String, String>>[];
    if (context != null && context.isNotEmpty) {
      messagesList.add({'role': 'user', 'content': '【健康数据上下文】\n$context\n\n【用户问题】\n$userMessage'});
    } else {
      messagesList.add({'role': 'user', 'content': userMessage});
    }

    final response = await http.post(
      Uri.parse(baseURL),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': messagesList,
        'temperature': 0.7,
        'stream': true,
      }),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'API 请求失败');
    }

    // Parse SSE
    final lines = response.body.split('\n');
    for (final line in lines) {
      if (line.startsWith('data:')) {
        final dataStr = line.substring(5).trim();
        if (dataStr == '[DONE]') break;

        try {
          final data = jsonDecode(dataStr);
          final content = data['choices']?[0]?['delta']?['content'];
          if (content != null && content.isNotEmpty) {
            _streamingContent += content;
            notifyListeners();
          }
        } catch (_) {}
      }
    }

    _messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSession?.id ?? '',
      role: 'assistant',
      content: _streamingContent,
      timestamp: DateTime.now(),
    ));
  }

  // MARK: - Estimate Nutrients

  Future<(FoodNutrients, List<FoodUnit>)> estimateNutrients(String foodName) async {
    if (!isConfigured) {
      throw LLMError.missingApiKey();
    }

    final prompt = '''
你是一个专业的营养师。请估算 100g 【$foodName】 的营养成分，并提供常用计量单位。

必须严格按照以下 JSON 格式返回：
{
    "calories": 123.4,
    "carbs": 12.3,
    "protein": 12.3,
    "fat": 12.3,
    "units": [
        {"name": "碗", "weight": 300},
        {"name": "份", "weight": 200}
    ]
}
''';

    final provider = _settings!.selectedLLMProvider;
    String responseText = '';

    switch (provider) {
      case LLMProvider.gemini:
        responseText = await _callGeminiNonStreaming(prompt);
        break;
      case LLMProvider.deepSeek:
      case LLMProvider.openAI:
      case LLMProvider.custom:
        responseText = await _callOpenAINonStreaming(prompt);
        break;
      case LLMProvider.supabase:
        responseText = await _callSupabaseNonStreaming(prompt);
        break;
    }

    // Parse JSON response
    final jsonStr = responseText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      final nutrients = FoodNutrients(
        calories: (data['calories'] as num?)?.toDouble() ?? 0,
        carbs: (data['carbs'] as num?)?.toDouble() ?? 0,
        protein: (data['protein'] as num?)?.toDouble() ?? 0,
        fat: (data['fat'] as num?)?.toDouble() ?? 0,
      );

      final units = <FoodUnit>[];
      final unitList = data['units'] as List<dynamic>? ?? [];
      for (final u in unitList) {
        units.add(FoodUnit(
          name: u['name'] ?? '份',
          gramWeight: (u['weight'] as num?)?.toDouble() ?? 100,
        ));
      }

      if (units.isEmpty) {
        units.add(const FoodUnit(name: '克', gramWeight: 100));
      }

      return (nutrients, units);
    } catch (e) {
      throw LLMError.decodingError();
    }
  }

  Future<String> _callGeminiNonStreaming(String prompt) async {
    final apiKey = _settings!.chatApiKey;
    final modelName = _settings!.geminiModelName.isEmpty ? 'gemini-2.0-flash' : _settings!.geminiModelName;
    final uri = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {'role': 'user', 'parts': [{'text': prompt}]}
        ],
        'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 2048}
      }),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'Gemini API 请求失败');
    }

    final data = jsonDecode(response.body);
    return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
  }

  Future<String> _callOpenAINonStreaming(String prompt) async {
    var baseURL = 'https://api.deepseek.com/chat/completions';
    var apiKey = _settings!.deepSeekApiKey;
    var model = _settings!.deepSeekModelName.isEmpty ? 'deepseek-chat' : _settings!.deepSeekModelName;

    final provider = _settings!.selectedLLMProvider;
    if (provider == LLMProvider.openAI) {
      baseURL = 'https://api.openai.com/v1/chat/completions';
      apiKey = _settings!.openAIKey;
      model = _settings!.openAIModelName.isEmpty ? 'gpt-4o-mini' : _settings!.openAIModelName;
    } else if (provider == LLMProvider.custom) {
      baseURL = _settings!.customBaseURL;
      apiKey = _settings!.customApiKey;
      model = _settings!.customModelName.isEmpty ? 'default' : _settings!.customModelName;
    }

    final response = await http.post(
      Uri.parse(baseURL),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [{'role': 'user', 'content': prompt}],
        'temperature': 0.7,
      }),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'API 请求失败');
    }

    final data = jsonDecode(response.body);
    return data['choices']?[0]?['message']?['content'] ?? '';
  }

  Future<String> _callSupabaseNonStreaming(String prompt) async {
    final uri = Uri.parse('${SupabaseManager.shared.supabaseURL}/functions/v1/chat-completion');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${SupabaseManager.shared.supabaseAnonKey}',
        'apikey': SupabaseManager.shared.supabaseAnonKey,
      },
      body: jsonEncode({
        'messages': [{'role': 'user', 'content': prompt}],
        'stream': false,
      }),
    );

    if (response.statusCode != 200) {
      throw LLMError.httpError(response.statusCode, 'Supabase API 请求失败');
    }

    final data = jsonDecode(response.body);
    return data['choices']?[0]?['message']?['content'] ?? '';
  }

  // MARK: - Meal Decomposition

  Future<List<DecomposedFoodItem>> decomposeMeal(String description) async {
    if (!isConfigured) {
      throw LLMError.missingApiKey();
    }

    const prompt = '''
你是一个专业的营养师。请分析以下饮食描述，将它拆解成多个独立的食物，并估算每个食物的重量和营养成分。

输入示例：
"中午吃了一份宫保鸡丁盖饭，鸡腿肉大概150g，米饭大概200g，再加了一碗紫菜蛋花汤"

输出要求：
- 将所有能识别的食物拆解出来
- 估算每种食物的重量（单位：克）
- 估算每100g的热量和营养成分

必须严格按照以下 JSON 格式返回：
{
    "foods": [
        {"name": "宫保鸡丁", "weight": 150, "calories": 195, "carbs": 8, "protein": 15, "fat": 12}
    ]
}
''';

    final response = await _callOpenAINonStreaming('$prompt\n\n用户的饮食描述：$description');

    final jsonStr = response
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final foods = data['foods'] as List<dynamic>? ?? [];

      return foods.map((item) => DecomposedFoodItem(
        name: item['name'] ?? '',
        weight: (item['weight'] as num?)?.toDouble() ?? 100,
        caloriesPer100g: (item['calories'] as num?)?.toDouble() ?? 0,
        carbsPer100g: (item['carbs'] as num?)?.toDouble() ?? 0,
        proteinPer100g: (item['protein'] as num?)?.toDouble() ?? 0,
        fatPer100g: (item['fat'] as num?)?.toDouble() ?? 0,
      )).toList();
    } catch (e) {
      throw LLMError.decodingError();
    }
  }

  // MARK: - Analysis Methods

  Future<void> analyzeAcne(String healthBriefing) async {
    final prompt = '''
请根据以下健康数据，分析可能导致长痘的原因，并给出改善建议：

$healthBriefing

请从饮食结构、水分摄入、营养均衡等角度分析。
''';
    await sendMessage(prompt, context: healthBriefing);
  }

  Future<void> analyzeSleep(String healthBriefing) async {
    final prompt = '''
请根据以下健康数据，分析可能影响睡眠质量的因素，并给出改善建议：

$healthBriefing

请从饮食时间、咖啡因摄入、运动量等角度分析。
''';
    await sendMessage(prompt, context: healthBriefing);
  }

  // MARK: - Test Connection

  Future<String> testConnection(AppSettings tempSettings) async {
    final originalSettings = _settings;
    _settings = tempSettings;
    try {
      const prompt = 'Hi';
      final provider = tempSettings.selectedLLMProvider;

      switch (provider) {
        case LLMProvider.gemini:
          return await _callGeminiNonStreaming(prompt);
        case LLMProvider.deepSeek:
        case LLMProvider.openAI:
        case LLMProvider.custom:
          return await _callOpenAINonStreaming(prompt);
        case LLMProvider.supabase:
          return await _callSupabaseNonStreaming(prompt);
      }
    } finally {
      _settings = originalSettings;
    }
  }
}

/// Decomposed food item
class DecomposedFoodItem {
  final String name;
  final double weight;
  final double caloriesPer100g;
  final double carbsPer100g;
  final double proteinPer100g;
  final double fatPer100g;

  DecomposedFoodItem({
    required this.name,
    required this.weight,
    required this.caloriesPer100g,
    required this.carbsPer100g,
    required this.proteinPer100g,
    required this.fatPer100g,
  });
}
