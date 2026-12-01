import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../modules/ai_tutor/models/ai_chat_message.dart';
import '../modules/ai_tutor/models/ai_chat_session.dart';

class AiChatHistoryService {
  static const String _storageKey = 'kimiaxplore_ai_chat_sessions';
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static String generateUuid() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  static bool _isValidUuid(String id) => _uuidRegex.hasMatch(id);

  SupabaseClient get _client => Supabase.instance.client;

  User? get _currentUser {
    try {
      return _client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<List<AiChatSession>> getSessions() async {
    final user = _currentUser;
    if (user != null) {
      try {
        final rows = await _client
            .from('ai_chat_sessions')
            .select('id, title, is_pinned, messages, created_at, updated_at')
            .eq('user_id', user.id)
            .order('is_pinned', ascending: false)
            .order('updated_at', ascending: false);

        final remoteSessions = (rows as List)
            .map((row) => _fromSupabaseRow(row as Map<String, dynamic>))
            .toList();

        _sortSessions(remoteSessions);
        await _saveLocalSessions(remoteSessions);
        return remoteSessions;
      } catch (e) {
        debugPrint('Error fetching AI chat history from Supabase: $e');
      }
    }

    return _getLocalSessions();
  }

  Future<void> saveSession(AiChatSession session) async {
    final normalized = _isValidUuid(session.id)
        ? session
        : session.copyWith(id: generateUuid());

    final sessions = await _getLocalSessions();
    final existingIndex = sessions.indexWhere((s) => s.id == normalized.id);
    if (existingIndex >= 0) {
      sessions[existingIndex] = normalized;
    } else {
      sessions.insert(0, normalized);
    }
    _sortSessions(sessions);
    await _saveLocalSessions(sessions);

    final user = _currentUser;
    if (user != null) {
      try {
        await _client.from('ai_chat_sessions').upsert({
          'id': normalized.id,
          'user_id': user.id,
          'title': normalized.title,
          'is_pinned': normalized.isPinned,
          'messages': normalized.messages.map((m) => m.toJson()).toList(),
          'created_at': normalized.createdAt.toIso8601String(),
          'updated_at': normalized.updatedAt.toIso8601String(),
        });
      } catch (e) {
        debugPrint('Error saving AI chat session to Supabase: $e');
      }
    }
  }

  Future<void> deleteSession(String sessionId) async {
    final sessions = await _getLocalSessions();
    sessions.removeWhere((s) => s.id == sessionId);
    await _saveLocalSessions(sessions);

    final user = _currentUser;
    if (user != null && _isValidUuid(sessionId)) {
      try {
        await _client
            .from('ai_chat_sessions')
            .delete()
            .eq('id', sessionId)
            .eq('user_id', user.id);
      } catch (e) {
        debugPrint('Error deleting AI chat session from Supabase: $e');
      }
    }
  }

  Future<void> clearAllSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (e) {
      debugPrint('Error clearing local AI chat sessions: $e');
    }

    final user = _currentUser;
    if (user != null) {
      try {
        await _client
            .from('ai_chat_sessions')
            .delete()
            .eq('user_id', user.id);
      } catch (e) {
        debugPrint('Error clearing AI chat sessions from Supabase: $e');
      }
    }
  }

  AiChatSession _fromSupabaseRow(Map<String, dynamic> row) {
    final rawMessages = row['messages'];
    final messagesList = rawMessages is List
        ? rawMessages
            .whereType<Map>()
            .map((m) => AiChatMessage.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <AiChatMessage>[];

    return AiChatSession(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Percakapan',
      isPinned: row['is_pinned'] as bool? ?? false,
      messages: messagesList,
      createdAt: row['created_at'] != null
          ? DateTime.tryParse(row['created_at'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
      updatedAt: row['updated_at'] != null
          ? DateTime.tryParse(row['updated_at'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
    );
  }

  Future<List<AiChatSession>> _getLocalSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_storageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return [];
      }
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      final sessions = decoded
          .map((item) => AiChatSession.fromJson(item as Map<String, dynamic>))
          .toList();
      _sortSessions(sessions);
      return sessions;
    } catch (e) {
      debugPrint('Error getting local AI chat history: $e');
      return [];
    }
  }

  Future<void> _saveLocalSessions(List<AiChatSession> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      debugPrint('Error saving local AI chat history: $e');
    }
  }

  void _sortSessions(List<AiChatSession> sessions) {
    sessions.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }
}
