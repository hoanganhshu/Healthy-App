import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_assets.dart';
import '../models/daily_log.dart';
import '../models/meal_item.dart';

/// Day-scoped, offline data. The Android original uses Room; this Flutter port
/// persists the same daily-log shape locally so date selection is meaningful.
class HomeProvider extends ChangeNotifier {
  static const _storageKey = 'daily_logs_v1';
  DateTime _selectedDate = _day(DateTime.now());
  final Map<String, DailyLog> _logs = {};
  bool _loaded = false;

  HomeProvider() {
    _logs[_key(_selectedDate)] = _sample(_selectedDate);
    _restore();
  }

  DateTime get selectedDate => _selectedDate;
  bool get isLoaded => _loaded;
  DailyLog get currentLog => _forDay(_selectedDate);
  DailyLog logFor(DateTime date) => _forDay(_day(date));
  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
  static String _key(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DailyLog _forDay(DateTime date) => _logs.putIfAbsent(
    _key(date),
    () => DailyLog(
      date: date,
      goalCalories: 1881,
      goalWaterMl: 2000,
      goalSleepMinutes: 480,
    ),
  );

  static DailyLog _sample(DateTime date) => DailyLog(
    date: date,
    goalCalories: 1881,
    burnedCalories: 1374,
    goalWaterMl: 2000,
    currentSleepMinutes: 450,
    goalSleepMinutes: 480,
    streakDays: 2,
    meals: const [
      MealItem(
        id: '1',
        name: 'Bún bò',
        calories: 139,
        protein: 12,
        carbs: 50,
        fats: 50,
        time: '5:12 PM',
        type: MealType.dinner,
        imageAsset: AppAssets.mealChicken,
      ),
      MealItem(
        id: '2',
        name: 'Phở',
        calories: 150,
        protein: 45,
        carbs: 20,
        fats: 34,
        time: '4:37 PM',
        type: MealType.lunch,
        imageAsset: AppAssets.mealChicken,
      ),
    ],
  );

  Future<void> _restore() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(
        _storageKey,
      );
      if (raw != null) {
        final source = jsonDecode(raw) as Map<String, dynamic>;
        _logs
          ..clear()
          ..addEntries(
            source.entries.map(
              (entry) => MapEntry(
                entry.key,
                _decode(entry.value as Map<String, dynamic>),
              ),
            ),
          );
      }
    } catch (_) {
      // An in-memory fallback keeps tests and restricted platforms functional.
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _storageKey,
        jsonEncode(_logs.map((key, log) => MapEntry(key, _encode(log)))),
      );
    } catch (_) {}
  }

  Map<String, dynamic> _encode(DailyLog log) => {
    'date': log.date.toIso8601String(),
    'goalCalories': log.goalCalories,
    'burnedCalories': log.burnedCalories,
    'goalWaterMl': log.goalWaterMl,
    'currentWaterMl': log.currentWaterMl,
    'goalSleepMinutes': log.goalSleepMinutes,
    'currentSleepMinutes': log.currentSleepMinutes,
    'streakDays': log.streakDays,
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
          },
        )
        .toList(),
  };

  DailyLog _decode(Map<String, dynamic> source) => DailyLog(
    date: DateTime.parse(source['date'] as String),
    goalCalories: source['goalCalories'] as int,
    burnedCalories: source['burnedCalories'] as int? ?? 0,
    goalWaterMl: source['goalWaterMl'] as int,
    currentWaterMl: source['currentWaterMl'] as int? ?? 0,
    goalSleepMinutes: source['goalSleepMinutes'] as int,
    currentSleepMinutes: source['currentSleepMinutes'] as int? ?? 0,
    streakDays: source['streakDays'] as int? ?? 0,
    meals: (source['meals'] as List<dynamic>? ?? const []).map((raw) {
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
      );
    }).toList(),
  );

  void selectDate(DateTime date) {
    _selectedDate = _day(date);
    _forDay(_selectedDate);
    notifyListeners();
  }

  void addMeal(MealItem meal) {
    final log = currentLog;
    _logs[_key(_selectedDate)] = log.copyWith(meals: [meal, ...log.meals]);
    notifyListeners();
    _persist();
  }

  void removeMeal(String id) {
    final log = currentLog;
    _logs[_key(_selectedDate)] = log.copyWith(
      meals: log.meals.where((meal) => meal.id != id).toList(),
    );
    notifyListeners();
    _persist();
  }

  void addWater(int ml) =>
      setWater((currentLog.currentWaterMl + ml).clamp(0, 10000));
  void setWater(int ml) {
    _logs[_key(_selectedDate)] = currentLog.copyWith(
      currentWaterMl: ml.clamp(0, 10000),
    );
    notifyListeners();
    _persist();
  }

  void setSleep(int minutes) {
    _logs[_key(_selectedDate)] = currentLog.copyWith(
      currentSleepMinutes: minutes.clamp(0, 1440),
    );
    notifyListeners();
    _persist();
  }

  void addBurnedCalories(int calories) {
    _logs[_key(_selectedDate)] = currentLog.copyWith(
      burnedCalories: (currentLog.burnedCalories + calories).clamp(0, 100000),
    );
    notifyListeners();
    _persist();
  }
}
