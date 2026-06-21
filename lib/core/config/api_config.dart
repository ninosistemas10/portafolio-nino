/// URLs del backend Go (REST + WebSocket).
///
/// Desarrollo web:
/// ```bash
/// flutter run -d chrome \
///   --dart-define=API_BASE_URL=http://localhost:8092 \
///   --dart-define=WS_BASE_URL=ws://localhost:8092/ws/chat
/// ```
///
/// El backend debe estar corriendo: `cd backend && make run`
class ApiConfig {
  ApiConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8092',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://localhost:8092/ws/chat',
  );

  static const Duration wsReconnectBaseDelay = Duration(seconds: 1);
  static const int wsMaxReconnectAttempts = 5;
}
