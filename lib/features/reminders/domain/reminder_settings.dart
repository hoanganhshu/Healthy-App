import 'water_reminder_plan.dart';

class ReminderSettings {
  const ReminderSettings({
    this.paused = false,
    this.quietHoursEnabled = true,
    this.quietStart = '22:00',
    this.quietEnd = '07:00',
    this.waterGoalMl = 2400,
    this.waterEnabled = true,
    this.waterPlan = const WaterReminderPlan(),
    this.enabled = const {'breakfast', 'lunch', 'dinner', 'sleep'},
    this.times = const {
      'breakfast': '08:00',
      'lunch': '12:30',
      'dinner': '19:00',
      'sleep': '22:30',
    },
  });

  final bool paused, quietHoursEnabled, waterEnabled;
  final String quietStart, quietEnd;
  final int waterGoalMl;
  final WaterReminderPlan waterPlan;
  final Set<String> enabled;
  final Map<String, String> times;

  ReminderSettings copyWith({
    bool? paused,
    bool? quietHoursEnabled,
    bool? waterEnabled,
    String? quietStart,
    String? quietEnd,
    int? waterGoalMl,
    WaterReminderPlan? waterPlan,
    Set<String>? enabled,
    Map<String, String>? times,
  }) => ReminderSettings(
    paused: paused ?? this.paused,
    quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    waterEnabled: waterEnabled ?? this.waterEnabled,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    waterGoalMl: waterGoalMl ?? this.waterGoalMl,
    waterPlan: waterPlan ?? this.waterPlan,
    enabled: enabled ?? this.enabled,
    times: times ?? this.times,
  );

  int get activeCount => paused ? 0 : enabled.length + (waterEnabled ? 1 : 0);

  bool allowsMinute(int minute) {
    if (!quietHoursEnabled) return true;
    int? parse(String time) {
      final parts = time.split(':');
      if (parts.length != 2) return null;
      final hour = int.tryParse(parts[0]);
      final min = int.tryParse(parts[1]);
      if (hour == null ||
          min == null ||
          hour < 0 ||
          hour > 23 ||
          min < 0 ||
          min > 59) {
        return null;
      }
      return hour * 60 + min;
    }

    final start = parse(quietStart);
    final end = parse(quietEnd);
    if (start == null || end == null) return true;
    return start <= end
        ? !(minute >= start && minute < end)
        : minute >= end && minute < start;
  }
}
