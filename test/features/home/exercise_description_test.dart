import 'dart:convert';

import 'package:ai_food_calo_flutter/features/home/data/exercise_description_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'description parser accepts only supported categories and ranges',
    () async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'activity': 'running',
                        'minutes': 30,
                        'level': 2,
                        'clarification': '',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        ),
      );
      final result = await ExerciseDescriptionRepository(
        client: client,
        apiKey: 'test',
      ).analyze('I ran for 30 minutes');
      expect(result.kind, 'running');
      expect(result.minutes, 30);
      expect(result.level, 2);
    },
  );
}
