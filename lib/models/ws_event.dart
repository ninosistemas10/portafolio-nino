import 'chat_message.dart';

enum WsEventType {
  messageNew('message.new'),
  typing('typing'),
  conversationUpdated('conversation.updated'),
  error('error'),
  unknown('unknown');

  const WsEventType(this.value);
  final String value;

  static WsEventType fromString(String type) {
    return WsEventType.values.firstWhere(
      (e) => e.value == type,
      orElse: () => WsEventType.unknown,
    );
  }
}

class WsEvent {
  const WsEvent({required this.type, this.payload});

  factory WsEvent.fromJson(Map<String, dynamic> json) {
    return WsEvent(
      type: WsEventType.fromString(json['type'] as String? ?? ''),
      payload: json['payload'] as Map<String, dynamic>?,
    );
  }

  final WsEventType type;
  final Map<String, dynamic>? payload;

  ChatMessage? toMessage({String? conversationId}) {
    final data = payload;
    if (data == null) return null;
    try {
      return ChatMessage.fromJson(data, conversationId: conversationId);
    } catch (_) {
      return null;
    }
  }

  /// El backend envía is_typing true/false; si falta, asumimos true.
  bool get isAdminTypingActive {
    if (payload?['sender_type'] != 'admin') return false;
    return payload?['is_typing'] as bool? ?? true;
  }

  String? get errorMessage => payload?['message']?.toString();
}
