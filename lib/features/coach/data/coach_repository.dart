import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/chat_history_entry.dart';

class CoachRepository {
  CoachRepository({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');
  final http.Client _client;
  final String _apiKey;

  Future<String> reply(
    String question, {
    List<ChatHistoryMessage> history = const [],
    String? context,
  }) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_API_KEY') {
      throw StateError('AI Coach is not configured');
    }
    final response = await _client
        .post(
          Uri.https(
            'generativelanguage.googleapis.com',
            '/v1beta/models/gemini-2.5-flash:generateContent',
          ),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {
                  'text':
                      'You are a concise nutrition coach. Give practical, non-medical guidance. Do not invent diary values. ${context ?? ''}',
                },
              ],
            },
            'contents': [
              ...history
                  .skip(history.length > 20 ? history.length - 20 : 0)
                  .map(
                    (message) => {
                      'role': message.isUser ? 'user' : 'model',
                      'parts': [
                        {'text': message.text},
                      ],
                    },
                  ),
              {
                'role': 'user',
                'parts': [
                  {'text': question},
                ],
              },
            ],
          }),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw StateError('Coach request failed');
    final root = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = root['candidates'] as List<dynamic>? ?? const [];
    final text = candidates.isEmpty
        ? ''
        : ((((candidates.first as Map)['content'] as Map?)?['parts'] as List?)
                          ?.first
                      as Map?)?['text']
                  as String? ??
              '';
    if (text.trim().isEmpty) throw StateError('Coach returned no answer');
    return text.trim();
  }
}
