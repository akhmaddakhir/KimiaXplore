import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_generated_study_item.dart';

class AiGeneratedStudyService {
  static const String _storageKey = 'ai_generated_study_history_v1';

  Future<List<AiGeneratedStudyItem>> getItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = decoded
          .whereType<Map<String, dynamic>>()
          .map(AiGeneratedStudyItem.fromJson)
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<AiGeneratedStudyItem?> getItemById(String id) async {
    final list = await getItems();
    for (final item in list) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> saveItem(AiGeneratedStudyItem item) async {
    final list = await getItems();
    list.removeWhere((e) => e.id == item.id);
    list.insert(0, item);
    if (list.length > 30) {
      list.removeRange(30, list.length);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> deleteItem(String id) async {
    final list = await getItems();
    list.removeWhere((e) => e.id == id);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
