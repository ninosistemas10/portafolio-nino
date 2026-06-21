import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/chat/chat_api_client.dart';
import '../core/chat/chat_session_storage.dart';
import '../core/chat/chat_websocket_service.dart';
import '../models/chat_message.dart';
import '../models/ws_event.dart';

final chatApiClientProvider = Provider<ChatApiClient>((ref) => ChatApiClient());

final chatSessionStorageProvider =
    Provider<ChatSessionStorage>((ref) => ChatSessionStorage());

final chatWebSocketServiceProvider = Provider<ChatWebSocketService>((ref) {
  final service = ChatWebSocketService();
  ref.onDispose(service.dispose);
  return service;
});

final visitorChatProvider =
    NotifierProvider<VisitorChatNotifier, VisitorChatState>(
  VisitorChatNotifier.new,
);

class VisitorChatState {
  const VisitorChatState({
    this.isOpen = false,
    this.isLoading = false,
    this.isSending = false,
    this.hasStarted = false,
    this.backendAvailable = true,
    this.connectionStatus = WsConnectionStatus.disconnected,
    this.messages = const [],
    this.unreadCount = 0,
    this.isAdminTyping = false,
    this.error,
    this.visitorName,
    this.visitorEmail,
    this.sessionId,
    this.conversationId,
  });

  final bool isOpen;
  final bool isLoading;
  final bool isSending;
  final bool hasStarted;
  final bool backendAvailable;
  final WsConnectionStatus connectionStatus;
  final List<ChatMessage> messages;
  final int unreadCount;
  final bool isAdminTyping;
  final String? error;
  final String? visitorName;
  final String? visitorEmail;
  final String? sessionId;
  final String? conversationId;

  VisitorChatState copyWith({
    bool? isOpen,
    bool? isLoading,
    bool? isSending,
    bool? hasStarted,
    bool? backendAvailable,
    WsConnectionStatus? connectionStatus,
    List<ChatMessage>? messages,
    int? unreadCount,
    bool? isAdminTyping,
    String? error,
    bool clearError = false,
    String? visitorName,
    String? visitorEmail,
    String? sessionId,
    String? conversationId,
  }) {
    return VisitorChatState(
      isOpen: isOpen ?? this.isOpen,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      hasStarted: hasStarted ?? this.hasStarted,
      backendAvailable: backendAvailable ?? this.backendAvailable,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
      isAdminTyping: isAdminTyping ?? this.isAdminTyping,
      error: clearError ? null : (error ?? this.error),
      visitorName: visitorName ?? this.visitorName,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      sessionId: sessionId ?? this.sessionId,
      conversationId: conversationId ?? this.conversationId,
    );
  }
}

class VisitorChatNotifier extends Notifier<VisitorChatState> {
  StreamSubscription<WsEvent>? _wsEventSub;
  StreamSubscription<WsConnectionStatus>? _wsStatusSub;
  Timer? _adminTypingTimer;

  @override
  VisitorChatState build() {
    ref.onDispose(_disposeAll);
    Future.microtask(_bootstrap);
    return const VisitorChatState();
  }

  ChatApiClient get _api => ref.read(chatApiClientProvider);
  ChatSessionStorage get _storage => ref.read(chatSessionStorageProvider);
  ChatWebSocketService get _ws => ref.read(chatWebSocketServiceProvider);

  Future<void> _bootstrap() async {
    try {
      final healthy = await _api.checkHealth();
      state = state.copyWith(backendAvailable: healthy, clearError: true);
    } on ChatApiException catch (e) {
      state = state.copyWith(backendAvailable: false, error: e.message);
    }

    final name = await _storage.getVisitorName();
    final email = await _storage.getVisitorEmail();
    final sessionId = await _storage.getSessionId();
    final conversationId = await _storage.getConversationId();

    if (name != null && sessionId != null && conversationId != null) {
      state = state.copyWith(
        visitorName: name,
        visitorEmail: email,
        sessionId: sessionId,
        conversationId: conversationId,
        hasStarted: true,
      );
    }
  }

  Future<void> openChat() async {
    state = state.copyWith(isOpen: true, clearError: true);

    if (state.hasStarted &&
        state.sessionId != null &&
        state.conversationId != null) {
      await _loadAndConnect();
    }
  }

  Future<void> closeChat() async {
    _adminTypingTimer?.cancel();
    await _ws.disconnect();
    state = state.copyWith(isOpen: false, isAdminTyping: false);
  }

  Future<void> startConversation({
    required String name,
    String? email,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      var sessionId = await _storage.getSessionId();
      sessionId ??= const Uuid().v4();
      await _storage.saveSessionId(sessionId);
      await _storage.saveVisitorName(name);
      await _storage.saveVisitorEmail(email);

      final conversationId = await _api.startConversation(
        visitorName: name,
        visitorSessionId: sessionId,
        visitorEmail: email,
      );
      await _storage.saveConversationId(conversationId);

      state = state.copyWith(
        visitorName: name,
        visitorEmail: email,
        sessionId: sessionId,
        conversationId: conversationId,
        hasStarted: true,
        isLoading: false,
        messages: [
          ChatMessage.system(
            'Hola 👋 Soy Nino de Nino Sistemas. ¿En qué proyecto puedo ayudarte?',
          ),
        ],
      );

      await _loadAndConnect();
    } on ChatApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        backendAvailable: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e is ChatApiException
            ? e.message
            : 'Error al iniciar el chat: $e',
      );
    }
  }

  Future<void> _loadAndConnect() async {
    final sessionId = state.sessionId;
    final conversationId = state.conversationId;
    if (sessionId == null || conversationId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final history = await _api.getMessages(
        conversationId: conversationId,
        sessionId: sessionId,
      );

      final messages = history.isEmpty
          ? [
              ChatMessage.system(
                'Hola 👋 Soy Nino de Nino Sistemas. ¿En qué proyecto puedo ayudarte?',
              ),
            ]
          : _sorted(history);

      state = state.copyWith(messages: messages, isLoading: false);
      await _connectWebSocket();
    } on ChatApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        backendAvailable: false,
        error: e.message,
      );
    }
  }

  Future<void> _connectWebSocket() async {
    final sessionId = state.sessionId;
    final conversationId = state.conversationId;
    if (sessionId == null || conversationId == null) return;

    await _disposeSubscriptions();
    await _ws.disconnect();

    _wsStatusSub = _ws.onStatus.listen((status) {
      state = state.copyWith(connectionStatus: status);
    });

    _wsEventSub = _ws.onEvent.listen(_handleWsEvent);

    await _ws.connect(
      sessionId: sessionId,
      conversationId: conversationId,
    );
  }

  void _handleWsEvent(WsEvent event) {
    switch (event.type) {
      case WsEventType.messageNew:
        final message = event.toMessage(conversationId: state.conversationId);
        if (message == null || message.isSystem) return;
        _addMessageIfNew(message);
        state = state.copyWith(isAdminTyping: false);
        _adminTypingTimer?.cancel();
      case WsEventType.typing:
        if (event.payload?['sender_type'] != 'admin') return;
        if (event.isAdminTypingActive) {
          state = state.copyWith(isAdminTyping: true);
          _adminTypingTimer?.cancel();
          _adminTypingTimer = Timer(const Duration(seconds: 4), () {
            state = state.copyWith(isAdminTyping: false);
          });
        } else {
          _adminTypingTimer?.cancel();
          state = state.copyWith(isAdminTyping: false);
        }
      case WsEventType.conversationUpdated:
        final unread = event.payload?['unread_by_visitor'];
        if (unread is num) {
          state = state.copyWith(unreadCount: unread.toInt());
        }
      case WsEventType.error:
        state = state.copyWith(error: event.errorMessage);
      case WsEventType.unknown:
        break;
    }
  }

  void _addMessageIfNew(ChatMessage message) {
    if (state.messages.any((m) => m.id == message.id)) return;
    state = state.copyWith(
      messages: _sorted([...state.messages, message]),
      unreadCount: !state.isOpen && message.senderType == SenderType.admin
          ? state.unreadCount + 1
          : state.unreadCount,
    );
  }

  List<ChatMessage> _sorted(List<ChatMessage> items) {
    final copy = [...items];
    copy.sort((a, b) {
      if (a.isSystem) return -1;
      if (b.isSystem) return 1;
      return a.createdAt.compareTo(b.createdAt);
    });
    return copy;
  }

  Future<void> sendMessage(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final sessionId = state.sessionId;
    final conversationId = state.conversationId;
    if (sessionId == null || conversationId == null) return;

    state = state.copyWith(isSending: true, clearError: true);
    _ws.sendTypingStop();

    try {
      // Solo REST para enviar — el WS duplicaría el mensaje en el backend.
      final message = await _api.sendMessage(
        conversationId: conversationId,
        sessionId: sessionId,
        content: trimmed,
      );
      _addMessageIfNew(message);
    } on ChatApiException catch (e) {
      state = state.copyWith(error: e.message);
    } finally {
      state = state.copyWith(isSending: false);
    }
  }

  void notifyTyping() => _ws.sendTypingStart();

  void stopTyping() => _ws.sendTypingStop();

  Future<void> _disposeSubscriptions() async {
    await _wsEventSub?.cancel();
    await _wsStatusSub?.cancel();
    _wsEventSub = null;
    _wsStatusSub = null;
  }

  void _disposeAll() {
    _adminTypingTimer?.cancel();
    _disposeSubscriptions();
  }
}
