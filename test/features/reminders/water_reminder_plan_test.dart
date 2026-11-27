import 'package:ai_food_calo_flutter/features/reminders/domain/water_reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates next reminder across a midnight window', () {
    const plan = WaterReminderPlan(
      startMinutes: 22 * 60,
      endMinutes: 2 * 60,
      count: 4,
      intervalMinutes: 60,
    );
    expect(
      plan.nextTrigger(DateTime(2026, 1, 2, 0, 30)),
      DateTime(2026, 1, 2, 1),
    );
    expect(plan.nextTrigger(DateTime(2026, 1, 2, 0, 30), paused: true), isNull);
  });

  test('count and interval conversion matches Kotlin rounding', () {
    const plan = WaterReminderPlan();
    expect(plan.withCount(8).intervalMinutes, 97);
    expect(plan.withInterval(90).count, 9);
  });
}
