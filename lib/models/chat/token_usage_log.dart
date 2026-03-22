/// Token 使用日志 - 记录 AI API 调用消耗
class TokenUsageLog {
  final String id;
  final DateTime timestamp;
  // 类型: "chat" (对话), "recognition" (识别)
  final String usageType;
  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final String modelName;

  TokenUsageLog({
    String? id,
    DateTime? timestamp,
    required this.usageType,
    required this.promptTokens,
    required this.completionTokens,
    required this.modelName,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        timestamp = timestamp ?? DateTime.now(),
        totalTokens = promptTokens + completionTokens;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'usageType': usageType,
        'promptTokens': promptTokens,
        'completionTokens': completionTokens,
        'totalTokens': totalTokens,
        'modelName': modelName,
      };

  factory TokenUsageLog.fromJson(Map<String, dynamic> json) => TokenUsageLog(
        id: json['id'] as String?,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : null,
        usageType: json['usageType'] as String? ?? 'chat',
        promptTokens: json['promptTokens'] as int? ?? 0,
        completionTokens: json['completionTokens'] as int? ?? 0,
        modelName: json['modelName'] as String? ?? '',
      );
}
