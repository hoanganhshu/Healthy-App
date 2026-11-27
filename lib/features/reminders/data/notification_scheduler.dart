import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder_settings.dart';

abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> schedule(ReminderSettings settings);
}

class NotificationScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Future<void> _pending = Future.value();

  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(
      tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        true;
  }

  @override
  Future<void> schedule(ReminderSettings settings) {
    final next = _pending
        .catchError((Object _) {})
        .then((_) => _schedule(settings));
    _pending = next;
    return next;
  }

  Future<void> _schedule(ReminderSettings settings) async {
    await initialize();
    for (var id = 100; id < 152; id++) {
      await _plugin.cancel(id: id);
    }
    if (settings.paused) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'nutrition_reminders',
        'Nutrition reminders',
        importance: Importance.high,
      ),
    );
    final now = tz.TZDateTime.now(tz.local);
    Future<void> daily(int id, int minutes, String title) async {
      if (!settings.allowsMinute(minutes)) return;
      var date = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        minutes ~/ 60,
        minutes % 60,
      );
      if (!date.isAfter(now)) {
        date = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          minutes ~/ 60,
          minutes % 60,
        );
      }
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: 'Time to log your progress.',
        scheduledDate: date,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    final keys = ['breakfast', 'lunch', 'dinner', 'sleep'];
    for (var i = 0; i < keys.length; i++) {
      final key = keys[i];
      if (!settings.enabled.contains(key)) continue;
      final parts = settings.times[key]?.split(':');
      if (parts == null || parts.length != 2) continue;
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null || hour > 23 || minute > 59) continue;
      await daily(100 + i, hour * 60 + minute, 'Reminder: $key');
    }
    if (settings.waterEnabled) {
      final plan = settings.waterPlan;
      for (var i = 0; i < plan.count.clamp(1, 48); i++) {
        final offset = i * plan.intervalMinutes;
        if (offset >= plan.windowMinutes) break;
        await daily(
          104 + i,
          (plan.startMinutes + offset) % 1440,
          'Hydration reminder',
        );
      }
    }
  }
}
