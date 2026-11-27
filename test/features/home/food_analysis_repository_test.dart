import 'dart:convert';
import 'dart:io';

import 'package:ai_food_calo_flutter/features/home/data/food_analysis_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('parses Gemini result and preserves zero calorie foods', () async {
    final dir = await Directory.systemTemp.createTemp('food_test_');
    final file = File('${dir.path}/photo.jpg');
    await file.writeAsBytes([0xff, 0xd8, 0xff]);
    final client = MockClient((request) async {
      expect(request.headers['x-goog-api-key'], 'test');
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'text': jsonEncode({
                      'recognized': true,
                      'title': 'Water',
                      'calories': 0,
                      'protein': 0,
                      'carbs': 0,
                      'fats': 0,
                      'servingLabel': '1 glass',
                    }),
                  },
                ],
              },
            },
          ],
        }),
        200,
      );
    });
    try {
      final result = await FoodAnalysisRepository(
        client: client,
        apiKey: 'test',
      ).analyze(file.path);
      expect(result.name, 'Water');
      expect(result.calories, 0);
      expect(result.servingLabel, '1 glass');
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
