import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LearningProgressService {
  final SupabaseClient _client = Supabase.instance.client;

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  String? get currentUserId => _client.auth.currentUser?.id;

  bool _isUuid(String? value) =>
      value != null && _uuidRegex.hasMatch(value.trim());

  Future<void> markActivityOpened({
    required String topicId,
    String? unitId,
    required String activityType,
    required String activityId,
  }) async {
    final userId = currentUserId;
    if (userId == null || !_isUuid(topicId)) {
      return;
    }

    try {
      final existingProgress = await _client
          .from('learning_progress')
          .select('id')
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId)
          .maybeSingle();

      final now = DateTime.now().toIso8601String();

      if (existingProgress == null) {
        final insertData = <String, dynamic>{
          'user_id': userId,
          'chapter_id': topicId,
          'activity_type': activityType,
          'activity_id': activityId,
          'progress': 0,
          'is_completed': false,
          'updated_at': now,
        };
        if (_isUuid(unitId)) {
          insertData['unit_id'] = unitId;
        }
        await _client.from('learning_progress').insert(insertData);
        return;
      }

      await _client
          .from('learning_progress')
          .update({'updated_at': now})
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId);
    } catch (e) {
      debugPrint('[LearningProgressService] markActivityOpened error: $e');
    }
  }

  Future<void> saveActivityProgress({
    required String topicId,
    String? unitId,
    required String activityType,
    required String activityId,
    required int progress,
    required int total,
    bool isCompleted = false,
    int? score,
  }) async {
    final userId = currentUserId;
    if (userId == null || !_isUuid(topicId)) {
      return;
    }

    try {
      final existingProgress = await _client
          .from('learning_progress')
          .select('id')
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId)
          .maybeSingle();

      final now = DateTime.now().toIso8601String();

      final data = <String, dynamic>{
        'chapter_id': topicId,
        'progress': progress,
        'is_completed': isCompleted,
        'updated_at': now,
        'completed_at': isCompleted ? now : null,
      };
      if (_isUuid(unitId)) {
        data['unit_id'] = unitId;
      }

      if (existingProgress == null) {
        await _client.from('learning_progress').insert({
          'user_id': userId,
          'activity_type': activityType,
          'activity_id': activityId,
          ...data,
        });
        return;
      }

      await _client
          .from('learning_progress')
          .update(data)
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId);
    } catch (e) {
      debugPrint('[LearningProgressService] saveActivityProgress error: $e');
    }
  }

  Future<void> completeActivity({
    required String topicId,
    String? unitId,
    required String activityType,
    required String activityId,
    int? score,
    int? progress,
    int? total,
  }) async {
    final userId = currentUserId;
    if (userId == null || !_isUuid(topicId)) {
      return;
    }

    try {
      final existingProgress = await _client
          .from('learning_progress')
          .select('id')
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId)
          .maybeSingle();

      final now = DateTime.now().toIso8601String();

      final data = <String, dynamic>{
        'chapter_id': topicId,
        'is_completed': true,
        'completed_at': now,
        'updated_at': now,
      };
      if (progress != null) {
        data['progress'] = progress;
      }
      if (_isUuid(unitId)) {
        data['unit_id'] = unitId;
      }

      if (existingProgress == null) {
        await _client.from('learning_progress').insert({
          'user_id': userId,
          'activity_type': activityType,
          'activity_id': activityId,
          if (!data.containsKey('progress')) 'progress': 100,
          ...data,
        });
        return;
      }

      await _client
          .from('learning_progress')
          .update(data)
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId);
    } catch (e) {
      debugPrint('[LearningProgressService] completeActivity error: $e');
    }
  }

  Future<bool> isActivityCompleted({
    required String activityType,
    required String activityId,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      return false;
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select('is_completed')
          .eq('user_id', userId)
          .eq('activity_type', activityType)
          .eq('activity_id', activityId)
          .maybeSingle();

      return data?['is_completed'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<Set<String>> getCompletedActivityIds({
    required String topicId,
    required String activityType,
  }) async {
    final userId = currentUserId;
    if (userId == null || !_isUuid(topicId)) {
      return {};
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select('activity_id')
          .eq('user_id', userId)
          .eq('chapter_id', topicId)
          .eq('activity_type', activityType)
          .eq('is_completed', true);

      return data.map<String>((item) => item['activity_id'] as String).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getTopicProgress(String topicId) async {
    final userId = currentUserId;
    if (userId == null || !_isUuid(topicId)) {
      return [];
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select()
          .eq('user_id', userId)
          .eq('chapter_id', topicId)
          .order('updated_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getUserProgress() async {
    final userId = currentUserId;
    if (userId == null) {
      return [];
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCompletedMaterials() async {
    final userId = currentUserId;
    if (userId == null) {
      return [];
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select()
          .eq('user_id', userId)
          .eq('activity_type', 'material')
          .eq('is_completed', true)
          .order('completed_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getLastActivity() async {
    final userId = currentUserId;
    if (userId == null) {
      return null;
    }

    try {
      final data = await _client
          .from('learning_progress')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false)
          .limit(1);

      if (data.isEmpty) {
        return null;
      }

      return Map<String, dynamic>.from(data.first);
    } catch (_) {
      return null;
    }
  }
}
