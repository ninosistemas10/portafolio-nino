import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../../models/chat_message.dart';

class ChatApiException implements Exception {
  ChatApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ChatApiClient {
  ChatApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/health');
      return response.data?['status'] == 'ok';
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        throw ChatApiException(
          'No se pudo conectar al backend en ${ApiConfig.apiBaseUrl}. '
          '¿Está corriendo? (puerto por defecto: 8092)',
        );
      }
      throw ChatApiException(
        'Error de red (${e.response?.statusCode ?? e.type.name}). '
        'Si usas Flutter Web, reinicia el backend Go tras actualizar CORS.',
      );
    } catch (e) {
      if (e is ChatApiException) rethrow;
      return false;
    }
  }

  Future<String> startConversation({
    required String visitorName,
    required String visitorSessionId,
    String? visitorEmail,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/conversations/start',
        data: {
          'visitor_name': visitorName,
          'visitor_session_id': visitorSessionId,
          if (visitorEmail != null && visitorEmail.isNotEmpty)
            'visitor_email': visitorEmail,
        },
      );

      final id = response.data?['conversation_id'] as String?;
      if (id == null) {
        throw ChatApiException('No se pudo iniciar la conversación.');
      }
      return id;
    } on DioException catch (e) {
      throw ChatApiException(_dioMessage(e));
    }
  }

  Future<List<ChatMessage>> getMessages({
    required String conversationId,
    required String sessionId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/conversations/$conversationId/messages',
        queryParameters: {'session_id': sessionId},
      );

      final raw = response.data?['messages'];
      if (raw is! List) return [];

      return raw
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ChatApiException(_dioMessage(e));
    }
  }

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String sessionId,
    required String content,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/conversations/$conversationId/messages',
        data: {
          'session_id': sessionId,
          'content': content,
        },
      );

      final data = response.data;
      if (data == null) {
        throw ChatApiException('Respuesta vacía del servidor.');
      }

      final messageJson = data['message'] as Map<String, dynamic>? ?? data;
      return ChatMessage.fromJson(messageJson);
    } on DioException catch (e) {
      throw ChatApiException(_dioMessage(e));
    }
  }

  String _dioMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'No se pudo conectar al backend en ${ApiConfig.apiBaseUrl}. '
          'Inicia el servidor: cd backend && make run (puerto 8092)';
    }
    return e.message ?? 'Error de red';
  }
}
