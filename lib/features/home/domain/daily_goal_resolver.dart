import '../../../models/daily_log.dart';
import '../../profile/domain/profile.dart';

class DailyGoalResolver {
  static String dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static int resolve(
    UserProfile profile,
    Map<String, DailyLog> logs,
    DateTime date,
  ) {
    final target = profile.calorieOverride ?? profile.planAt(date).calories;
    if (!profile.rolloverEnabled || target <= 0) return target;
    final yesterday = DateTime(date.year, date.month, date.day - 1);
    final previous = logs[dayKey(yesterday)];
    final rollover =
        (target -
                (previous?.consumedCalories ?? 0) +
                (previous?.burnedCalories ?? 0))
            .clamp(0, 1000000);
    return target + rollover;
  }
}
