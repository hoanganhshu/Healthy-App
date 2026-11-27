import 'meal_item.dart';
import 'sleep_session.dart';
import 'water_entry.dart';
import 'exercise_entry.dart';

class DailyLog {
  final DateTime date;
  final int goalCalories;
  final int? historicalGoalCalories;
  final int burnedCalories;
  final int goalWaterMl;
  final int currentWaterMl;
  final int goalSleepMinutes;
  final int currentSleepMinutes;
  final int streakDays;
  final List<MealItem> meals;
  final List<SleepSession> sleepSessions;
  final List<WaterEntry> waterEntries;
  final List<ExerciseEntry> exerciseEntries;

  const DailyLog({
    required this.date,
    required this.goalCalories,
    this.historicalGoalCalories,
    this.burnedCalories = 0,
    required this.goalWaterMl,
    this.currentWaterMl = 0,
    required this.goalSleepMinutes,
    this.currentSleepMinutes = 0,
    this.streakDays = 0,
    this.meals = const [],
    this.sleepSessions = const [],
    this.waterEntries = const [],
    this.exerciseEntries = const [],
  });

  int get consumedCalories => meals.fold(0, (sum, m) => sum + m.calories);
  int get consumedProtein => meals.fold(0, (sum, m) => sum + m.protein);
  int get consumedCarbs => meals.fold(0, (sum, m) => sum + m.carbs);
  int get consumedFats => meals.fold(0, (sum, m) => sum + m.fats);

  int get totalProtein => consumedProtein;
  int get totalCarbs => consumedCarbs;
  int get totalFats => consumedFats;

  String get sleepDurationText {
    final h = currentSleepMinutes ~/ 60;
    final m = currentSleepMinutes % 60;
    return '${h}h ${m}m';
  }

  int get remainingCalories =>
      (goalCalories - consumedCalories).clamp(0, goalCalories);

  double get progressRatio => goalCalories > 0
      ? (consumedCalories / goalCalories).clamp(0.0, 1.0)
      : 0.0;

  DailyLog copyWith({
    DateTime? date,
    int? goalCalories,
    int? historicalGoalCalories,
    int? burnedCalories,
    int? goalWaterMl,
    int? currentWaterMl,
    int? goalSleepMinutes,
    int? currentSleepMinutes,
    int? streakDays,
    List<MealItem>? meals,
    List<SleepSession>? sleepSessions,
    List<WaterEntry>? waterEntries,
    List<ExerciseEntry>? exerciseEntries,
  }) {
    return DailyLog(
      date: date ?? this.date,
      goalCalories: goalCalories ?? this.goalCalories,
      historicalGoalCalories:
          historicalGoalCalories ?? this.historicalGoalCalories,
      burnedCalories: burnedCalories ?? this.burnedCalories,
      goalWaterMl: goalWaterMl ?? this.goalWaterMl,
      currentWaterMl: currentWaterMl ?? this.currentWaterMl,
      goalSleepMinutes: goalSleepMinutes ?? this.goalSleepMinutes,
      currentSleepMinutes: currentSleepMinutes ?? this.currentSleepMinutes,
      streakDays: streakDays ?? this.streakDays,
      meals: meals ?? this.meals,
      sleepSessions: sleepSessions ?? this.sleepSessions,
      waterEntries: waterEntries ?? this.waterEntries,
      exerciseEntries: exerciseEntries ?? this.exerciseEntries,
    );
  }
}
