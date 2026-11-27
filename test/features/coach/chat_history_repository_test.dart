import 'package:ai_food_calo_flutter/features/coach/data/chat_history_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_food_calo_flutter/features/coach/domain/chat_history_entry.dart';

void main() {
  test(
    'concurrent writes and individual deletion preserve other conversations',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = ChatHistoryRepository();
      final second = ChatHistoryRepository();
      final a = DateTime(2026, 1, 1);
      final b = DateTime(2026, 1, 2);
      await Future.wait([
        first.saveConversation(ChatHistoryEntry(title: 'A', createdAt: a)),
        second.saveConversation(ChatHistoryEntry(title: 'B', createdAt: b)),
      ]);
      expect(await first.load(), hasLength(2));
      await second.deleteConversation(a);
      expect((await first.load()).single.title, 'B');
    },
  );
  test(
    'conversation messages survive reload and update without duplication',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = ChatHistoryRepository();
      final date = DateTime(2026, 1, 1);
      await repository.saveConversation(
        ChatHistoryEntry(
          title: 'Question',
          createdAt: date,
          messages: const [ChatHistoryMessage(text: 'Question', isUser: true)],
        ),
      );
      await repository.saveConversation(
        ChatHistoryEntry(
          title: 'Question',
          createdAt: date,
          messages: const [
            ChatHistoryMessage(text: 'Question', isUser: true),
            ChatHistoryMessage(text: 'Answer', isUser: false),
          ],
        ),
      );
      final restored = await repository.load();
      expect(restored, hasLength(1));
      expect(restored.single.messages.map((m) => m.text), [
        'Question',
        'Answer',
      ]);
      expect(restored.single.messages.last.isUser, isFalse);
    },
  );
  test('chat history saves newest question first and clears it', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = ChatHistoryRepository();
    await repository.addQuestion('First question', DateTime(2026, 1, 1, 8));
    await repository.addQuestion('Second question', DateTime(2026, 1, 1, 9));

    final saved = await repository.load();
    expect(saved.map((entry) => entry.title), [
      'Second question',
      'First question',
    ]);

    await repository.clear();
    expect(await repository.load(), isEmpty);
  });

  test(
    'chat history ignores empty questions and truncates long titles',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = ChatHistoryRepository();
      await repository.addQuestion('   ', DateTime.now());
      await repository.addQuestion('x' * 100, DateTime.now());

      final saved = await repository.load();
      expect(saved, hasLength(1));
      expect(saved.single.title, hasLength(80));
      expect(saved.single.title.endsWith('...'), isTrue);
    },
  );
}
