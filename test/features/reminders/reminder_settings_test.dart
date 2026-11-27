import 'package:ai_food_calo_flutter/features/reminders/data/reminder_settings_repository.dart';
import 'package:ai_food_calo_flutter/features/reminders/presentation/reminder_settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_food_calo_flutter/features/reminders/domain/reminder_settings.dart';
import 'package:ai_food_calo_flutter/features/reminders/data/notification_scheduler.dart';

void main() {
  test('scheduler failure preserves local settings and denied permission leaves toggle off', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = ReminderSettingsCubit(
      ReminderSettingsRepository(),
      scheduler: _FailingScheduler(),
    );
    await cubit.ready;
    await cubit.setWaterGoal(3000);
    await cubit.setWaterEnabled(false);
    expect(await cubit.setWaterEnabled(true), isFalse);
    expect(cubit.state.waterEnabled, isFalse);
    expect((await ReminderSettingsRepository().load()).waterGoalMl, 3000);
    await cubit.close();
  });
  test('quiet hours cover midnight with an exclusive end', () {
    const settings = ReminderSettings(
      quietHoursEnabled: true,
      quietStart: '22:00',
      quietEnd: '07:00',
    );
    expect(settings.allowsMinute(22 * 60), isFalse);
    expect(settings.allowsMinute(6 * 60 + 59), isFalse);
    expect(settings.allowsMinute(7 * 60), isTrue);
    expect(settings.allowsMinute(12 * 60), isTrue);
  });
  test(
    'reminder settings persist pause, water goal and selected reminders',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = ReminderSettingsCubit(ReminderSettingsRepository());
      await first.ready;
      await first.setPaused(true);
      await first.setWaterGoal(3100);
      await first.setEnabled('sleep', false);
      await first.setTime('lunch', '13:15');
      await first.setWaterWindow(1320, 120);
      await first.setWaterInterval(60);
      await first.setQuietWindow(23 * 60, 6 * 60 + 30);
      await first.close();

      final restored = ReminderSettingsCubit(ReminderSettingsRepository());
      await restored.ready;
      expect(restored.state.paused, isTrue);
      expect(restored.state.waterGoalMl, 3100);
      expect(restored.state.enabled, isNot(contains('sleep')));
      expect(restored.state.times['lunch'], '13:15');
      expect(restored.state.waterPlan.startMinutes, 1320);
      expect(restored.state.waterPlan.endMinutes, 120);
      expect(restored.state.waterPlan.count, 4);
      expect(restored.state.waterPlan.intervalMinutes, 60);
      expect(restored.state.quietStart, '23:00');
      expect(restored.state.quietEnd, '06:30');
      await restored.close();
    },
  );
}

class _FailingScheduler implements ReminderScheduler {
  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> schedule(ReminderSettings settings) async =>
      throw StateError('unavailable');
}
