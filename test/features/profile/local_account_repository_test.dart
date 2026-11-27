import 'dart:convert';
import 'dart:io';

import 'package:ai_food_calo_flutter/features/profile/data/local_account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('deleting local account data clears stored app state', () async {
    SharedPreferences.setMockInitialValues({
      'user_profile_v1': 'profile',
      'daily_logs_v1': 'logs',
    });
    await LocalAccountRepository().deleteAllLocalData();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  test(
    'imports supported preferences only after validating the export',
    () async {
      SharedPreferences.setMockInitialValues({'old': 'will be replaced'});
      final directory = await Directory.systemTemp.createTemp(
        'ai_food_calo_test_',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}export.json',
      );
      await file.writeAsString(
        jsonEncode({
          'user_profile_v1': '{"name":"Ada"}',
          'notifications': true,
          'daily_target': 1800,
          'water_target': 2.5,
          'recent_foods': ['Apple', 'Rice'],
        }),
      );

      try {
        final imported = await LocalAccountRepository().importLocalData(file);
        final prefs = await SharedPreferences.getInstance();
        expect(imported, 5);
        expect(prefs.containsKey('old'), isFalse);
        expect(prefs.getString('user_profile_v1'), '{"name":"Ada"}');
        expect(prefs.getBool('notifications'), isTrue);
        expect(prefs.getInt('daily_target'), 1800);
        expect(prefs.getDouble('water_target'), 2.5);
        expect(prefs.getStringList('recent_foods'), ['Apple', 'Rice']);
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test('does not overwrite preferences for an invalid export', () async {
    SharedPreferences.setMockInitialValues({'keep': 'existing'});
    final directory = await Directory.systemTemp.createTemp(
      'ai_food_calo_test_',
    );
    final file = File('${directory.path}${Platform.pathSeparator}invalid.json');
    await file.writeAsString(
      jsonEncode({
        'unsupported': {'nested': true},
      }),
    );

    try {
      await expectLater(
        LocalAccountRepository().importLocalData(file),
        throwsA(isA<FormatException>()),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('keep'), 'existing');
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
