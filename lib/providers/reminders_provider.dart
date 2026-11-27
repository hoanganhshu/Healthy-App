import 'package:flutter/foundation.dart';

class RemindersProvider extends ChangeNotifier {
  bool _waterReminderEnabled = true;
  int _waterIntervalMinutes = 90; // 1.5 hours
  String _activeHours = '08:00 — 21:00';
  int _waterGoalMl = 2000;

  bool get waterReminderEnabled => _waterReminderEnabled;
  int get waterIntervalMinutes => _waterIntervalMinutes;
  String get activeHours => _activeHours;
  int get waterGoalMl => _waterGoalMl;

  int get remindersPerDay {
    // 8am to 9pm is 13 hours = 780 minutes
    if (_waterIntervalMinutes <= 0) return 8;
    return (780 / _waterIntervalMinutes).round().clamp(1, 24);
  }

  int get mlPerReminder {
    final count = remindersPerDay;
    return count > 0 ? (_waterGoalMl / count).round() : 250;
  }

  String get intervalText {
    if (_waterIntervalMinutes < 60) {
      return '$_waterIntervalMinutes min';
    } else if (_waterIntervalMinutes % 60 == 0) {
      final hours = _waterIntervalMinutes ~/ 60;
      return '$hours hour${hours > 1 ? 's' : ''}';
    } else {
      final hours = _waterIntervalMinutes / 60.0;
      return '$hours hours';
    }
  }

  void toggleWaterReminder(bool enabled) {
    _waterReminderEnabled = enabled;
    notifyListeners();
  }

  void setIntervalMinutes(int minutes) {
    _waterIntervalMinutes = minutes;
    notifyListeners();
  }

  void setActiveHours(String hours) {
    _activeHours = hours;
    notifyListeners();
  }

  void setWaterGoalMl(int goal) {
    _waterGoalMl = goal;
    notifyListeners();
  }
}
