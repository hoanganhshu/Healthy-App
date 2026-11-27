import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/reminder_settings.dart';
import '../domain/water_reminder_plan.dart';

class ReminderSettingsRepository {
  static const _key = 'reminder_settings_v1';

  Future<ReminderSettings> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return const ReminderSettings();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return ReminderSettings(
        paused: json['paused'] as bool? ?? false,
        quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? true,
        quietStart: json['quietStart'] as String? ?? '22:00',
        quietEnd: json['quietEnd'] as String? ?? '07:00',
        waterGoalMl: ((json['waterGoalMl'] as num?) ?? 2400)
            .clamp(250, 10000)
            .toInt(),
        waterEnabled: json['waterEnabled'] as bool? ?? true,
        waterPlan: WaterReminderPlan(
          startMinutes:
              (json['waterStartMinutes'] as num?)?.toInt().clamp(0, 1439) ??
              480,
          endMinutes:
              (json['waterEndMinutes'] as num?)?.toInt().clamp(0, 1439) ?? 1260,
          count: (json['waterCount'] as num?)?.toInt().clamp(1, 48) ?? 8,
          intervalMinutes:
              (json['waterIntervalMinutes'] as num?)?.toInt().clamp(1, 1440) ??
              90,
        ),
        enabled:
            ((json['enabled'] as List<dynamic>?) ??
                    const ['breakfast', 'lunch', 'dinner', 'sleep'])
                .cast<String>()
                .toSet(),
        times:
            ((json['times'] as Map<String, dynamic>?) ??
                    const {
                      'breakfast': '08:00',
                      'lunch': '12:30',
                      'dinner': '19:00',
                      'sleep': '22:30',
                    })
                .map((key, value) => MapEntry(key, value.toString())),
      );
    } catch (_) {
      return const ReminderSettings();
    }
  }

  Future<void> save(ReminderSettings settings) async {
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({
        'paused': settings.paused,
        'quietHoursEnabled': settings.quietHoursEnabled,
        'quietStart': settings.quietStart,
        'quietEnd': settings.quietEnd,
        'waterGoalMl': settings.waterGoalMl,
        'waterEnabled': settings.waterEnabled,
        'waterStartMinutes': settings.waterPlan.startMinutes,
        'waterEndMinutes': settings.waterPlan.endMinutes,
        'waterCount': settings.waterPlan.count,
        'waterIntervalMinutes': settings.waterPlan.intervalMinutes,
        'enabled': settings.enabled.toList(),
        'times': settings.times,
      }),
    );
  }
}
