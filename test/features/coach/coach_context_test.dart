import 'package:ai_food_calo_flutter/features/coach/domain/coach_context.dart';
import 'package:ai_food_calo_flutter/features/profile/domain/profile.dart';
import 'package:ai_food_calo_flutter/models/daily_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('distinguishes unavailable journal from a day without entries', () {
    final date = DateTime(2026, 1, 1);
    expect(
      CoachContext(
        profile: const UserProfile(),
        date: date,
        journalAvailable: false,
      ).describe(),
      contains('Today journal unavailable'),
    );
    expect(
      CoachContext(profile: const UserProfile(), date: date).describe(),
      contains('No local journal entries for today'),
    );
  });

  test('includes recorded local values and marks health data unavailable', () {
    final date = DateTime(2026, 1, 1);
    final log = DailyLog(
      date: date,
      goalCalories: 2000,
      goalWaterMl: 2000,
      goalSleepMinutes: 480,
      currentWaterMl: 500,
    );
    final context = CoachContext(
      profile: const UserProfile(),
      date: date,
      log: log,
    ).describe();
    expect(context, contains('water 500 ml'));
    expect(context, contains('Health Connect data is unavailable'));
  });
}
