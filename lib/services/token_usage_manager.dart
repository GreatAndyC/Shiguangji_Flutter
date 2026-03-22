import 'package:hive/hive.dart';

/// Token Usage Manager
/// Records AI token usage for monitoring and billing
class TokenUsageManager {
  static final TokenUsageManager shared = TokenUsageManager();

  TokenUsageManager();

  /// Record token usage
  Future<void> log({
    required String type,
    required String model,
    required int prompt,
    required int completion,
  }) async {
    if (prompt <= 0 && completion <= 0) return;

    try {
      final box = await Hive.openBox<dynamic>('token_usage_logs');

      final record = TokenUsageLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        usageType: type,
        promptTokens: prompt,
        completionTokens: completion,
        modelName: model,
      );

      await box.add(record);
      debugPrint('Token usage recorded: $type | Prompt: $prompt | Completion: $completion');
    } catch (e) {
      debugPrint('Failed to record token usage: $e');
    }
  }

  /// Get token usage logs
  Future<List<TokenUsageLog>> getLogs({String? type, int? limit}) async {
    try {
      final box = await Hive.openBox<dynamic>('token_usage_logs');
      var logs = box.values.whereType<TokenUsageLog>().toList();

      if (type != null) {
        logs = logs.where((l) => l.usageType == type).toList();
      }

      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      if (limit != null && limit > 0) {
        logs = logs.take(limit).toList();
      }

      return logs;
    } catch (e) {
      debugPrint('Failed to get token logs: $e');
      return [];
    }
  }

  /// Get total usage for today
  Future<Map<String, int>> getTodayUsage() async {
    final logs = await getLogs();
    final today = DateTime.now();
    final todayLogs = logs.where((l) =>
        l.timestamp.year == today.year &&
        l.timestamp.month == today.month &&
        l.timestamp.day == today.day);

    int totalPrompt = 0;
    int totalCompletion = 0;

    for (final log in todayLogs) {
      totalPrompt += log.promptTokens;
      totalCompletion += log.completionTokens;
    }

    return {
      'prompt': totalPrompt,
      'completion': totalCompletion,
      'total': totalPrompt + totalCompletion,
    };
  }

  /// Clear old logs
  Future<void> clearOldLogs({int keepDays = 30}) async {
    try {
      final box = await Hive.openBox<dynamic>('token_usage_logs');
      final cutoff = DateTime.now().subtract(Duration(days: keepDays));

      final keysToDelete = <dynamic>[];
      for (int i = 0; i < box.length; i++) {
        final log = box.getAt(i);
        if (log is TokenUsageLog && log.timestamp.isBefore(cutoff)) {
          keysToDelete.add(box.keyAt(i));
        }
      }

      await box.deleteAll(keysToDelete);
      debugPrint('Cleared ${keysToDelete.length} old token logs');
    } catch (e) {
      debugPrint('Failed to clear old logs: $e');
    }
  }
}

/// Token usage log model
class TokenUsageLog {
  final String id;
  final DateTime timestamp;
  final String usageType;
  final int promptTokens;
  final int completionTokens;
  final String modelName;

  TokenUsageLog({
    required this.id,
    required this.timestamp,
    required this.usageType,
    required this.promptTokens,
    required this.completionTokens,
    required this.modelName,
  });

  int get totalTokens => promptTokens + completionTokens;
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
