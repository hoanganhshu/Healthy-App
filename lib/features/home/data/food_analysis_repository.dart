import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../services/barcode_product_repository.dart';

/// Gemini contract matching FoodAnalysisContract in the Android application.
class FoodAnalysisRepository {
  FoodAnalysisRepository({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _client;
  final String _apiKey;

  Future<BarcodeProduct> analyze(
    String path, {
    String country = 'unspecified',
  }) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_API_KEY') {
      throw StateError('AI is not configured');
    }
    final bytes = await File(path).readAsBytes();
    final mime = bytes.length >= 8 && bytes[0] == 0x89 && bytes[1] == 0x50
        ? 'image/png'
        : bytes.length >= 12 &&
              ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF'
        ? 'image/webp'
        : 'image/jpeg';
    final prompt =
        'Analyze the visible food. Estimate nutrition for the entire pictured dish, with servingLabel set to the pictured amount. Use regional food knowledge for $country. Return raw JSON with recognized (Boolean), title (String), calories, protein, carbs, fats (non-negative Ints), basis (per_serving, per_100g, per_100ml, or whole_dish), servingLabel (String). All nutrition must use the SAME basis. Zero calories is valid for water or zero-energy products. Return recognized=false if no food/readable label is present or the basis is unclear. Do not invent unreadable label values.';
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
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                  {
                    'inline_data': {
                      'mime_type': mime,
                      'data': base64Encode(bytes),
                    },
                  },
                ],
              },
            ],
          }),
        )
        .timeout(const Duration(seconds: 28));
    if (response.statusCode != 200) throw StateError('Analysis request failed');
    final root = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = root['candidates'] as List;
    final content = (candidates.first as Map)['content'] as Map;
    final text = ((content['parts'] as List).first as Map)['text'] as String;
    final json = jsonDecode(
      text
          .trim()
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), ''),
    ) as Map<String, dynamic>;
    if (json['recognized'] != true ||
        (json['title'] as String? ?? '').trim().isEmpty) {
      throw FormatException('Unrecognized meal');
    }
    int nutrient(String key) {
      final value = json[key];
      if (value is! num ||
          value < 0 ||
          value > 100000 ||
          value != value.roundToDouble()) {
        throw FormatException('Invalid nutrient');
      }
      return value.toInt();
    }

    final label = (json['servingLabel'] as String? ?? '').trim();
    return BarcodeProduct(
      barcode: '',
      name: (json['title'] as String).trim(),
      servingLabel: label.isEmpty ? 'pictured dish' : label,
      calories: nutrient('calories'),
      protein: nutrient('protein'),
      carbs: nutrient('carbs'),
      fats: nutrient('fats'),
    );
  }
}
