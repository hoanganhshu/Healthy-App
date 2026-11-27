/// Calculates the next water reminder using the same window/count rules as Android.
class WaterReminderPlan {
  const WaterReminderPlan({
    this.startMinutes = 480,
    this.endMinutes = 1260,
    this.count = 8,
    this.intervalMinutes = 90,
  });

  final int startMinutes, endMinutes, count, intervalMinutes;

  int get windowMinutes {
    final span = (endMinutes - startMinutes + 1440) % 1440;
    return span == 0 ? 1440 : span;
  }

  WaterReminderPlan withCount(int requested) {
    final limit = windowMinutes < 48 ? windowMinutes : 48;
    final value = requested.clamp(1, limit);
    return WaterReminderPlan(
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      count: value,
      intervalMinutes: windowMinutes ~/ value,
    );
  }

  WaterReminderPlan withInterval(int requested) {
    final value = requested.clamp(1, 1440);
    final newCount = ((windowMinutes + value - 1) ~/ value).clamp(1, 48);
    return WaterReminderPlan(
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      count: newCount,
      intervalMinutes: value,
    );
  }

  DateTime? nextTrigger(
    DateTime now, {
    bool enabled = true,
    bool paused = false,
  }) {
    if (!enabled || paused) return null;
    DateTime? next;
    for (var offset = -1; offset <= 2; offset++) {
      final from = DateTime(
        now.year,
        now.month,
        now.day + offset,
        startMinutes ~/ 60,
        startMinutes % 60,
      );
      final to = from.add(Duration(minutes: windowMinutes));
      for (var index = 0; index < count.clamp(1, 48); index++) {
        final candidate = from.add(
          Duration(minutes: index * intervalMinutes.clamp(1, 1440)),
        );
        if (candidate.isAfter(now) &&
            candidate.isBefore(to) &&
            (next == null || candidate.isBefore(next))) {
          next = candidate;
        }
      }
    }
    return next;
  }
}
