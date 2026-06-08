enum AiChatRole { user, assistant }

class AiChatMessage {
  final String id;
  final AiChatRole role;
  final String text;
  final DateTime createdAt;

  const AiChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.index,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AiChatMessage.fromJson(Map<dynamic, dynamic> json) {
    return AiChatMessage(
      id: json['id'] as String,
      role: AiChatRole.values[json['role'] as int? ?? 0],
      text: json['text'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class AiChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AiChatMessage> messages;

  const AiChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  AiChatSession copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<AiChatMessage>? messages,
  }) {
    return AiChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  factory AiChatSession.fromJson(Map<dynamic, dynamic> json) {
    final rawMessages = json['messages'] as List? ?? const [];
    return AiChatSession(
      id: json['id'] as String,
      title: json['title'] as String? ?? '新的对话',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messages: rawMessages
          .map((item) => AiChatMessage.fromJson(item as Map))
          .toList(),
    );
  }
}
