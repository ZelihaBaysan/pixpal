class ChatMessage {
  final int id;
  final int characterId;
  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime timestamp;
  final double? valenceDelta;
  final double? arousalDelta;
  final String? expressionKey;

  const ChatMessage({
    required this.id,
    required this.characterId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.valenceDelta,
    this.arousalDelta,
    this.expressionKey,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      characterId: json['character_id'] as int,
      role: json['role'] as String,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      valenceDelta: (json['valence_delta'] as num?)?.toDouble(),
      arousalDelta: (json['arousal_delta'] as num?)?.toDouble(),
      expressionKey: json['expression_key'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'character_id': characterId,
      'role': role,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'valence_delta': valenceDelta,
      'arousal_delta': arousalDelta,
      'expression_key': expressionKey,
    };
  }

  ChatMessage copyWith({
    int? id,
    int? characterId,
    String? role,
    String? content,
    DateTime? timestamp,
    double? valenceDelta,
    double? arousalDelta,
    String? expressionKey,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      valenceDelta: valenceDelta ?? this.valenceDelta,
      arousalDelta: arousalDelta ?? this.arousalDelta,
      expressionKey: expressionKey ?? this.expressionKey,
    );
  }

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get isSystem => role == 'system';
}