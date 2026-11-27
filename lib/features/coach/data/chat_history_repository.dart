import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/chat_history_entry.dart';

class ChatHistoryRepository {
  static const _key = 'coach_chat_history_v1';
  static const _maxEntries = 50;
  static Future<void> _pending = Future.value();

  Future<void> _writeSerial(Future<void> Function() operation) {
    final next = _pending.catchError((Object _) {}).then((_) => operation());
    _pending = next;
    return next;
  }

  Future<List<ChatHistoryEntry>> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return const [];
    try {
      final values = jsonDecode(raw) as List<dynamic>;
      return values
          .whereType<Map<String, dynamic>>()
          .map(ChatHistoryEntry.fromJson)
          .whereType<ChatHistoryEntry>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addQuestion(String question, DateTime createdAt) async {
    final normalized = question.trim();
    if (normalized.isEmpty) return;
    final entry = ChatHistoryEntry(
      title: normalized.length > 80
          ? '${normalized.substring(0, 77)}...'
          : normalized,
      createdAt: createdAt,
    );
    await saveConversation(entry);
  }

  Future<void> clear() => _writeSerial(() async {
    await (await SharedPreferences.getInstance()).remove(_key);
  });

  Future<void> saveConversation(ChatHistoryEntry entry) =>
      _writeSerial(() async {
        final entries = await load();
        final updated = [
          entry,
          ...entries.where((item) => item.createdAt != entry.createdAt),
        ].take(_maxEntries).toList();
        await _save(updated);
      });

  Future<void> deleteConversation(DateTime createdAt) => _writeSerial(() async {
    final entries = await load();
    await _save(entries.where((item) => item.createdAt != createdAt).toList());
  });

  Future<void> _save(List<ChatHistoryEntry> entries) async =>
      (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );
}
