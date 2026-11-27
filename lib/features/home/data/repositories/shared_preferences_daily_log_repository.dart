import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../models/daily_log.dart';
import '../../../../models/meal_item.dart';
import '../../../../models/sleep_session.dart';
import '../../../../models/water_entry.dart';
import '../../../../models/exercise_entry.dart';
import '../../domain/repositories/daily_log_repository.dart';

class SharedPreferencesDailyLogRepository implements DailyLogRepository {
  static const _storageKey = 'daily_logs_v1';

  @override
  DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

  @override
  String keyFor(DateTime date) {
    final day = dayOf(date);
    return '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
  }

  @override
  DailyLog createEmpty(DateTime date) => DailyLog(
    date: dayOf(date),
    goalCalories: 1881,
    goalWaterMl: 2000,
    goalSleepMinutes: 480,
  );

  @override
  MealItem newMeal({
    required String name,
    required int calories,
    required int protein,
    required int carbs,
    required int fats,
    required String time,
    required MealType type,
    String? imageAsset,
  }) => MealItem(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    name: name,
    calories: calories,
    protein: protein,
    carbs: carbs,
    fats: fats,
    time: time,
    type: type,
    imageAsset: imageAsset,
  );

  @override
  Future<Map<String, DailyLog>> loadAll() async {
    final raw = (await SharedPreferences.getInstance()).getString(_storageKey);
    if (raw == null) return {};
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return data.map(
      (key, value) => MapEntry(key, _decode(value as Map<String, dynamic>)),
    );
  }

  @override
  Future<void> saveAll(Map<String, DailyLog> logs) async {
    await (await SharedPreferences.getInstance()).setString(
      _storageKey,
      jsonEncode(logs.map((key, value) => MapEntry(key, _encode(value)))),
    );
  }

  Map<String, dynamic> _encode(DailyLog log) => {
    'date': log.date.toIso8601String(),
    'goalCalories': log.goalCalories,
    'historicalGoalCalories': log.historicalGoalCalories,
    'burnedCalories': log.burnedCalories,
    'goalWaterMl': log.goalWaterMl,
    'currentWaterMl': log.currentWaterMl,
    'goalSleepMinutes': log.goalSleepMinutes,
    'currentSleepMinutes': log.currentSleepMinutes,
    'streakDays': log.streakDays,
    'exerciseEntries': log.exerciseEntries
        .map(
          (e) => {
            'id': e.id,
            'time': e.time.toIso8601String(),
            'activity': e.activity,
            'calories': e.calories,
            'duration': e.durationMinutes,
            'source': e.source,
            'kind': e.kind,
            'level': e.level,
          },
        )
        .toList(),
    'waterEntries': log.waterEntries
        .map(
          (entry) => {
            'time': entry.time.toIso8601String(),
            'ml': entry.millilitres,
          },
        )
        .toList(),
    'sleepSessions': log.sleepSessions
        .map(
          (session) => {
            'start': session.start.toIso8601String(),
            'end': session.end.toIso8601String(),
            'type': session.type,
          },
        )
        .toList(),
    'meals': log.meals
        .map(
          (meal) => {
            'id': meal.id,
            'name': meal.name,
            'calories': meal.calories,
            'protein': meal.protein,
            'carbs': meal.carbs,
            'fats': meal.fats,
            'time': meal.time,
            'type': meal.type.name,
            'imageAsset': meal.imageAsset,
            'timestamp': meal.timestamp?.toIso8601String(),
            'portion': meal.portion,
            'imagePath': meal.imagePath,
          },
        )
        .toList(),
  };

  DailyLog _decode(Map<String, dynamic> data) => DailyLog(
    date: DateTime.parse(data['date'] as String),
    goalCalories: data['goalCalories'] as int,
    historicalGoalCalories: data['historicalGoalCalories'] as int?,
    burnedCalories: data['burnedCalories'] as int? ?? 0,
    goalWaterMl: data['goalWaterMl'] as int,
    currentWaterMl: data['currentWaterMl'] as int? ?? 0,
    goalSleepMinutes: data['goalSleepMinutes'] as int,
    currentSleepMinutes: data['currentSleepMinutes'] as int? ?? 0,
    streakDays: data['streakDays'] as int? ?? 0,
    exerciseEntries: (data['exerciseEntries'] as List<dynamic>? ?? const [])
        .map((raw) {
          final e = raw as Map<String, dynamic>;
          return ExerciseEntry(
            id: e['id'] as String,
            time: DateTime.parse(e['time'] as String),
            activity: e['activity'] as String,
            calories: e['calories'] as int,
            durationMinutes: e['duration'] as int? ?? 0,
            source: e['source'] as String? ?? 'manual',
            kind: e['kind'] as String? ?? '',
            level: e['level'] as int? ?? -1,
          );
        })
        .toList(),
    waterEntries: (data['waterEntries'] as List<dynamic>? ?? const []).map((
      raw,
    ) {
      final entry = raw as Map<String, dynamic>;
      return WaterEntry(
        time: DateTime.parse(entry['time'] as String),
        millilitres: entry['ml'] as int,
      );
    }).toList(),
    sleepSessions: (data['sleepSessions'] as List<dynamic>? ?? const []).map((
      raw,
    ) {
      final session = raw as Map<String, dynamic>;
      return SleepSession(
        start: DateTime.parse(session['start'] as String),
        end: DateTime.parse(session['end'] as String),
        type: session['type'] as String,
      );
    }).toList(),
    meals: (data['meals'] as List<dynamic>? ?? const []).map((raw) {
      final meal = raw as Map<String, dynamic>;
      return MealItem(
        id: meal['id'] as String,
        name: meal['name'] as String,
        calories: meal['calories'] as int,
        protein: meal['protein'] as int,
        carbs: meal['carbs'] as int,
        fats: meal['fats'] as int,
        time: meal['time'] as String,
        type: MealType.values.byName(meal['type'] as String),
        imageAsset: meal['imageAsset'] as String?,
        timestamp: DateTime.tryParse(meal['timestamp'] as String? ?? ''),
        portion: meal['portion'] as String?,
        imagePath: meal['imagePath'] as String?,
      );
    }).toList(),
  );
}
