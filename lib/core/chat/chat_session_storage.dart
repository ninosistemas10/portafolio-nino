import 'package:shared_preferences/shared_preferences.dart';

/// Persiste la sesión del visitante. Si SharedPreferences falla (p. ej. hot
/// restart en web), usa memoria local para que el chat siga funcionando.
class ChatSessionStorage {
  static const _sessionIdKey = 'visitor_session_id';
  static const _conversationIdKey = 'conversation_id';
  static const _visitorNameKey = 'visitor_name';
  static const _visitorEmailKey = 'visitor_email';

  static final Map<String, String> _memory = {};

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSessionId() async {
    final prefs = await _prefs();
    return prefs?.getString(_sessionIdKey) ?? _memory[_sessionIdKey];
  }

  Future<void> saveSessionId(String id) async {
    _memory[_sessionIdKey] = id;
    final prefs = await _prefs();
    await prefs?.setString(_sessionIdKey, id);
  }

  Future<String?> getConversationId() async {
    final prefs = await _prefs();
    return prefs?.getString(_conversationIdKey) ?? _memory[_conversationIdKey];
  }

  Future<void> saveConversationId(String id) async {
    _memory[_conversationIdKey] = id;
    final prefs = await _prefs();
    await prefs?.setString(_conversationIdKey, id);
  }

  Future<String?> getVisitorName() async {
    final prefs = await _prefs();
    return prefs?.getString(_visitorNameKey) ?? _memory[_visitorNameKey];
  }

  Future<void> saveVisitorName(String name) async {
    _memory[_visitorNameKey] = name;
    final prefs = await _prefs();
    await prefs?.setString(_visitorNameKey, name);
  }

  Future<String?> getVisitorEmail() async {
    final prefs = await _prefs();
    return prefs?.getString(_visitorEmailKey) ?? _memory[_visitorEmailKey];
  }

  Future<void> saveVisitorEmail(String? email) async {
    if (email == null || email.isEmpty) {
      _memory.remove(_visitorEmailKey);
      final prefs = await _prefs();
      await prefs?.remove(_visitorEmailKey);
    } else {
      _memory[_visitorEmailKey] = email;
      final prefs = await _prefs();
      await prefs?.setString(_visitorEmailKey, email);
    }
  }

  Future<void> clear() async {
    _memory.remove(_conversationIdKey);
    final prefs = await _prefs();
    await prefs?.remove(_conversationIdKey);
  }
}
