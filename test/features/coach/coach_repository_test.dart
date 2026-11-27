import 'dart:convert';

import 'package:ai_food_calo_flutter/features/coach/data/coach_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:ai_food_calo_flutter/features/coach/domain/chat_history_entry.dart';

class _Client extends http.BaseClient {
  Map<String, dynamic>? body;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    body = jsonDecode((request as http.Request).body) as Map<String, dynamic>;
    return http.StreamedResponse(
      Stream.value(
        utf8.encode(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'Try Greek yogurt.'},
                  ],
                },
              },
            ],
          }),
        ),
      ),
      200,
    );
  }
}

void main() {
  test('coach extracts Gemini text response', () async {
    final repository = CoachRepository(client: _Client(), apiKey: 'test');
    expect(await repository.reply('What should I eat?'), 'Try Greek yogurt.');
  });
  test('coach sends previous turns as conversation context', () async {
    final client = _Client();
    final repository = CoachRepository(client: client, apiKey: 'test');
    await repository.reply(
      'Follow-up',
      history: const [
        ChatHistoryMessage(text: 'Hello', isUser: true),
        ChatHistoryMessage(text: 'Hi', isUser: false),
      ],
    );
    final contents = client.body!['contents'] as List;
    expect(contents.map((item) => item['role']), ['user', 'model', 'user']);
    expect(contents.last['parts'][0]['text'], 'Follow-up');
  });
}
