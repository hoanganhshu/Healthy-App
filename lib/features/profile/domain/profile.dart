import 'nutrition_plan.dart';
import 'weight_entry.dart';

class UserProfile {
  const UserProfile({
    this.name = '',
    this.avatarPath = '',
    this.country = '',
    this.gender = '',
    this.birthDate,
    this.note = '',
    this.heightCm = 170,
    this.weightKg = 70,
    this.activity = '',
    this.goal = 'Maintain weight',
    this.speed = 50,
    this.calorieOverride,
    this.rollover = 0,
    this.rolloverEnabled = false,
    this.onboardingComplete = false,
    this.targetWeightKg = 62,
    this.diet = '',
    this.source = '',
    this.otherApp = '',
    this.accomplishments = const [],
    this.obstacles = const [],
    this.timezoneId = '',
    this.units = 'Metric',
    this.proteinOverride,
    this.carbsOverride,
    this.fatsOverride,
    this.activeCaloriesGoal = 600,
    this.weightEntries = const [],
    this.healthDataAccess = const {},
  });
  final String name, avatarPath, country, gender, note, activity, goal;
  final DateTime? birthDate;
  final double heightCm, weightKg;
  final int speed, rollover;
  final int? calorieOverride;
  final int? proteinOverride, carbsOverride, fatsOverride;
  final int activeCaloriesGoal;
  final bool rolloverEnabled;
  final bool onboardingComplete;
  final double targetWeightKg;
  final String diet, source, otherApp, timezoneId;
  final String units;
  final List<String> accomplishments, obstacles;
  final List<WeightEntry> weightEntries;
  final Map<String, bool> healthDataAccess;
  NutritionPlan planAt(DateTime now) {
    final birth = birthDate;
    final age = birth == null
        ? now.year - 1990
        : now.year -
              birth.year -
              ((now.month < birth.month ||
                      (now.month == birth.month && now.day < birth.day))
                  ? 1
                  : 0);
    return NutritionPlan.calculate(
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      gender: gender,
      activity: activity,
      goal: goal,
      speed: speed,
    );
  }

  int calorieGoalAt(DateTime now) =>
      ((calorieOverride ?? planAt(now).calories) +
              (rolloverEnabled ? rollover.clamp(0, 100000) : 0))
          .clamp(0, 100000);
  UserProfile copyWith({
    String? name,
    String? avatarPath,
    String? country,
    String? gender,
    DateTime? birthDate,
    String? note,
    double? heightCm,
    double? weightKg,
    String? activity,
    String? goal,
    int? speed,
    bool? onboardingComplete,
    double? targetWeightKg,
    String? diet,
    String? source,
    String? otherApp,
    String? timezoneId,
    String? units,
    List<String>? accomplishments,
    List<String>? obstacles,
    int? calorieOverride,
    int? proteinOverride,
    int? carbsOverride,
    int? fatsOverride,
    int? activeCaloriesGoal,
    bool clearOverrides = false,
    bool? rolloverEnabled,
    List<WeightEntry>? weightEntries,
    Map<String, bool>? healthDataAccess,
  }) => UserProfile(
    name: name ?? this.name,
    avatarPath: avatarPath ?? this.avatarPath,
    country: country ?? this.country,
    gender: gender ?? this.gender,
    birthDate: birthDate ?? this.birthDate,
    note: note ?? this.note,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activity: activity ?? this.activity,
    goal: goal ?? this.goal,
    speed: speed ?? this.speed,
    calorieOverride: clearOverrides
        ? null
        : calorieOverride ?? this.calorieOverride,
    proteinOverride: clearOverrides
        ? null
        : proteinOverride ?? this.proteinOverride,
    carbsOverride: clearOverrides ? null : carbsOverride ?? this.carbsOverride,
    fatsOverride: clearOverrides ? null : fatsOverride ?? this.fatsOverride,
    activeCaloriesGoal: activeCaloriesGoal ?? this.activeCaloriesGoal,
    rollover: rollover,
    rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    diet: diet ?? this.diet,
    source: source ?? this.source,
    otherApp: otherApp ?? this.otherApp,
    timezoneId: timezoneId ?? this.timezoneId,
    units: units ?? this.units,
    accomplishments: accomplishments ?? this.accomplishments,
    obstacles: obstacles ?? this.obstacles,
    weightEntries: weightEntries ?? this.weightEntries,
    healthDataAccess: healthDataAccess ?? this.healthDataAccess,
  );
}
