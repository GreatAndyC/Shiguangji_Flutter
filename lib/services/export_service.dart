import 'dart:convert';
import 'package:intl/intl.dart';

/// Export Service - Data export functionality
class ExportService {
  static final ExportService shared = ExportService();

  ExportService();

  // MARK: - Export Food Records

  /// Export food records as JSON format
  String exportFoodRecordsToJSON(List<FoodRecordExport> records) {
    final exports = records.map((record) => {
      'name': record.name,
      'calories': record.calories,
      'carbs': record.carbs,
      'protein': record.protein,
      'fat': record.fat,
      'date': record.date,
      'type': record.type,
      'description': record.description,
    }).toList();

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(exports);
  }

  /// Export food records as TXT format (readable list)
  String exportFoodRecordsToTXT(List<FoodRecordExport> records) {
    final buffer = StringBuffer();
    final now = DateTime.now();
    final displayFormatter = DateFormat('yyyy-MM-dd HH:mm');

    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('        食光机 - 饮食记录导出');
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('导出时间: ${displayFormatter.format(now)}');
    buffer.writeln('记录数量: ${records.length} 条');
    buffer.writeln('═══════════════════════════════════════\n');

    // Group by date
    final grouped = <DateTime, List<FoodRecordExport>>{};
    for (final record in records) {
      final date = DateTime.parse(record.date);
      final dayStart = DateTime(date.year, date.month, date.day);
      grouped.putIfAbsent(dayStart, () => []).add(record);
    }

    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final dayFormatter = DateFormat('yyyy-MM-dd (EEEE)');
    final timeFormatter = DateFormat('HH:mm');

    for (final date in sortedDates) {
      final dayRecords = grouped[date]!;
      buffer.writeln('📅 ${dayFormatter.format(date)}');
      buffer.writeln('───────────────────────────────────────');

      int dayTotal = 0;
      for (final record in dayRecords) {
        final recordDate = DateTime.parse(record.date);
        buffer.writeln('  [${record.type}] ${timeFormatter.format(recordDate)} - ${record.name}');
        buffer.writeln('         热量: ${record.calories} kcal | 碳水: ${record.carbs}g | 蛋白质: ${record.protein}g | 脂肪: ${record.fat}g');

        if (record.description != null && record.description!.isNotEmpty) {
          buffer.writeln('         备注: ${record.description}');
        }

        dayTotal += record.calories;
      }

      buffer.writeln('  ─────────────────────────────');
      buffer.writeln('  📊 当日合计: $dayTotal kcal\n');
    }

    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('          导出完成 · 食光机');
    buffer.writeln('═══════════════════════════════════════');

    return buffer.toString();
  }

  // MARK: - Export Chat History

  /// Export chat history as JSON format
  String exportChatHistoryToJSON(List<ChatSessionExport> sessions) {
    final exports = sessions.map((session) => {
      'title': session.title,
      'createdAt': session.createdAt,
      'messages': session.messages.map((msg) => {
        'role': msg.role,
        'content': msg.content,
        'timestamp': msg.timestamp,
      }).toList(),
    }).toList();

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(exports);
  }

  /// Export chat history as Markdown format
  String exportChatHistoryToMarkdown(List<ChatSessionExport> sessions) {
    final buffer = StringBuffer();
    final now = DateTime.now();
    final displayFormatter = DateFormat('yyyy-MM-dd HH:mm');

    buffer.writeln('# 食光机 - AI 对话历史\n');
    buffer.writeln('导出时间: ${displayFormatter.format(now)}\n');
    buffer.writeln('对话数量: ${sessions.length} 个\n');
    buffer.writeln('---\n');

    final sortedSessions = List<ChatSessionExport>.from(sessions)
      ..sort((a, b) => DateTime.parse(b.createdAt).compareTo(DateTime.parse(a.createdAt)));

    final sessionDateFormatter = DateFormat('yyyy年MM月dd日 HH:mm');

    for (final session in sortedSessions) {
      buffer.writeln('## ${session.title}\n');
      buffer.writeln('*创建于: ${sessionDateFormatter.format(DateTime.parse(session.createdAt))}*\n');

      final messages = List<ChatMessageExport>.from(session.messages)
        ..sort((a, b) => DateTime.parse(a.timestamp).compareTo(DateTime.parse(b.timestamp)));

      for (final message in messages) {
        if (message.role == 'user') {
          buffer.writeln('**Q:** ${message.content}\n');
        } else {
          buffer.writeln('**A:** ${message.content}\n');
        }
      }

      buffer.writeln('\n---\n');
    }

    buffer.writeln('\n*由食光机导出*');

    return buffer.toString();
  }
}

/// Food record export model
class FoodRecordExport {
  final String name;
  final int calories;
  final int carbs;
  final int protein;
  final int fat;
  final String date;
  final String type;
  final String? description;

  FoodRecordExport({
    required this.name,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.date,
    required this.type,
    this.description,
  });
}

/// Chat message export model
class ChatMessageExport {
  final String role;
  final String content;
  final String timestamp;

  ChatMessageExport({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

/// Chat session export model
class ChatSessionExport {
  final String title;
  final String createdAt;
  final List<ChatMessageExport> messages;

  ChatSessionExport({
    required this.title,
    required this.createdAt,
    required this.messages,
  });
}
