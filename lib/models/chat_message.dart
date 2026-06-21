enum SenderType { visitor, admin }

SenderType senderTypeFromString(String value) {
  return value == 'admin' ? SenderType.admin : SenderType.visitor;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderType,
    required this.content,
    required this.createdAt,
    this.senderName,
    this.isRead = false,
    this.isSystem = false,
  });

  /// [conversationId] se usa cuando el WS envía MessageNewPayload sin ese campo.
  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    String? conversationId,
  }) {
    return ChatMessage(
      id: json['id'] as String,
      conversationId:
          json['conversation_id'] as String? ?? conversationId ?? '',
      senderType: senderTypeFromString(json['sender_type'] as String? ?? ''),
      senderName: json['sender_name'] as String?,
      content: json['content'] as String,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  factory ChatMessage.system(String content) {
    return ChatMessage(
      id: 'system-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: '',
      senderType: SenderType.admin,
      content: content,
      createdAt: DateTime.now(),
      isSystem: true,
    );
  }

  final String id;
  final String conversationId;
  final SenderType senderType;
  final String? senderName;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final bool isSystem;
}
