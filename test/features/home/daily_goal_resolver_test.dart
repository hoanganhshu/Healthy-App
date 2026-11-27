import 'package:ai_food_calo_flutter/features/home/domain/daily_goal_resolver.dart';
import 'package:ai_food_calo_flutter/features/profile/domain/profile.dart';
import 'package:ai_food_calo_flutter/models/daily_log.dart';
import 'package:ai_food_calo_flutter/models/meal_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rollover uses yesterday intake and activity without carrying previous rollover', () {
    final date = DateTime(2024, 3, 1);
    final yesterday = DateTime(2024, 2, 29);
    final profile = const UserProfile(
      calorieOverride: 2000,
      rolloverEnabled: true,
    );
    final log = DailyLog(
      date: yesterday,
      goalCalories: 2000,
      burnedCalories: 200,
      goalWaterMl: 2000,
      goalSleepMinutes: 480,
      meals: const [
        MealItem(
          id: 'a',
          name: 'meal',
          calories: 1700,
          protein: 0,
          carbs: 0,
          fats: 0,
          time: '',
          type: MealType.lunch,
        ),
      ],
    );
    expect(
      DailyGoalResolver.resolve(profile, {
        DailyGoalResolver.dayKey(yesterday): log,
      }, date),
      2500,
    );
    expect(
      DailyGoalResolver.resolve(
        profile.copyWith(rolloverEnabled: false),
        {},
        date,
      ),
      2000,
    );
  });
}
