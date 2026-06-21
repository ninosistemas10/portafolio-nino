import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/api_config.dart';
import '../../models/ws_event.dart';

enum WsConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

class ChatWebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  String? _sessionId;
  String? _conversationId;
  int _reconnectAttempts = 0;
  bool _manualDisconnect = false;
  Timer? _reconnectTimer;

  final _eventController = StreamController<WsEvent>.broadcast();
  final _statusController =
      StreamController<WsConnectionStatus>.broadcast();

  Stream<WsEvent> get onEvent => _eventController.stream;
  Stream<WsConnectionStatus> get onStatus => _statusController.stream;
  WsConnectionStatus _status = WsConnectionStatus.disconnected;

  WsConnectionStatus get status => _status;

  Future<void> connect({
    required String sessionId,
    required String conversationId,
  }) async {
    _sessionId = sessionId;
    _conversationId = conversationId;
    _manualDisconnect = false;
    _reconnectAttempts = 0;
    await _openConnection();
  }

  Future<void> _openConnection() async {
    await _closeChannel();

    if (_sessionId == null || _conversationId == null) return;

    _updateStatus(
      _reconnectAttempts > 0
          ? WsConnectionStatus.reconnecting
          : WsConnectionStatus.connecting,
    );

    final uri = Uri.parse(ApiConfig.wsBaseUrl).replace(
      queryParameters: {
        'role': 'visitor',
        'session_id': _sessionId!,
        'conversation_id': _conversationId!,
      },
    );

    try {
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;

      _reconnectAttempts = 0;
      _updateStatus(WsConnectionStatus.connected);

      _subscription = _channel!.stream.listen(
        _handleMessage,
        onError: (_) => _scheduleReconnect(),
        onDone: () {
          if (!_manualDisconnect) {
            _scheduleReconnect();
          } else {
            _updateStatus(WsConnectionStatus.disconnected);
          }
        },
        cancelOnError: false,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _handleMessage(dynamic raw) {
    if (raw is! String) return;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final type = json['type'] as String? ?? '';

      if (type == 'ping') {
        _sendRaw({'type': 'pong'});
        return;
      }

      _eventController.add(WsEvent.fromJson(json));
    } catch (_) {
      // Ignorar mensajes malformados.
    }
  }

  void sendMessage(String content) {
    _sendRaw({
      'type': 'message.send',
      'payload': {'content': content},
    });
  }

  void sendTypingStart() {
    _sendRaw({'type': 'typing.start'});
  }

  void sendTypingStop() {
    _sendRaw({'type': 'typing.stop'});
  }

  void _sendRaw(Map<String, dynamic> data) {
    final channel = _channel;
    if (channel == null || _status != WsConnectionStatus.connected) return;
    channel.sink.add(jsonEncode(data));
  }

  void _scheduleReconnect() {
    if (_manualDisconnect) return;
    if (_reconnectAttempts >= ApiConfig.wsMaxReconnectAttempts) {
      _updateStatus(WsConnectionStatus.disconnected);
      _eventController.add(
        WsEvent(
          type: WsEventType.error,
          payload: {
            'message': 'Conexión perdida. Intenta cerrar y abrir el chat.',
          },
        ),
      );
      return;
    }

    _updateStatus(WsConnectionStatus.reconnecting);
    _reconnectAttempts++;

    final delayMs = ApiConfig.wsReconnectBaseDelay.inMilliseconds *
        pow(2, _reconnectAttempts - 1).toInt();

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), _openConnection);
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;
    await _closeChannel();
    _updateStatus(WsConnectionStatus.disconnected);
  }

  Future<void> _closeChannel() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  void _updateStatus(WsConnectionStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  void dispose() {
    disconnect();
    _eventController.close();
    _statusController.close();
  }
}
