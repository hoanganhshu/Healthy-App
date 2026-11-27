import 'package:ai_food_calo_flutter/features/home/domain/repositories/daily_log_repository.dart';
import 'package:ai_food_calo_flutter/features/home/presentation/cubit/home_cubit.dart';
import 'package:ai_food_calo_flutter/models/daily_log.dart';
import 'package:ai_food_calo_flutter/models/meal_item.dart';
import 'package:ai_food_calo_flutter/models/sleep_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_food_calo_flutter/features/home/data/repositories/shared_preferences_daily_log_repository.dart';

void main() {
  test('exercise records its details on today and survives reload', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesDailyLogRepository();
    final cubit = HomeCubit(repository);
    await cubit.load();
    cubit.selectDate(DateTime(2020, 1, 1));
    cubit.addBurnedCalories(300, activity: 'Running', durationMinutes: 30);
    await cubit.close();
    final log = (await repository
        .loadAll())[repository.keyFor(DateTime.now())]!;
    expect(log.burnedCalories, 300);
    expect(log.exerciseEntries.single.activity, 'Running');
    expect(log.exerciseEntries.single.durationMinutes, 30);
  });
  test(
    'water entries record the current day independently of selected date',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPreferencesDailyLogRepository();
      final cubit = HomeCubit(repository);
      await cubit.load();
      cubit.selectDate(DateTime(2020, 1, 1));
      cubit.addWater(10000);
      cubit.addWater(250);
      await cubit.close();
      final saved = await repository.loadAll();
      final today = saved[repository.keyFor(DateTime.now())]!;
      expect(today.currentWaterMl, 10250);
      expect(today.waterEntries.map((entry) => entry.millilitres), [
        10000,
        250,
      ]);
      expect(
        saved[repository.keyFor(DateTime(2020, 1, 1))]?.currentWaterMl ?? 0,
        0,
      );
    },
  );
  test('sleep sessions accumulate and overlapping sessions are replaced across days', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesDailyLogRepository();
    final cubit = HomeCubit(repository);
    await cubit.load();
    cubit.saveSleepSession(
      SleepSession(
        start: DateTime(2024, 2, 2, 23),
        end: DateTime(2024, 2, 3, 7),
        type: 'night',
      ),
    );
    cubit.saveSleepSession(
      SleepSession(
        start: DateTime(2024, 2, 3, 13),
        end: DateTime(2024, 2, 3, 14),
        type: 'nap',
      ),
    );
    cubit.saveSleepSession(
      SleepSession(
        start: DateTime(2024, 2, 3, 6),
        end: DateTime(2024, 2, 4, 6),
        type: 'other',
      ),
    );
    await cubit.close();
    final saved = await repository.loadAll();
    expect(
      saved[repository.keyFor(DateTime(2024, 2, 3))]!.currentSleepMinutes,
      0,
    );
    final log = saved[repository.keyFor(DateTime(2024, 2, 4))]!;
    expect(log.currentSleepMinutes, 1440);
    expect(log.sleepSessions.single.type, 'other');
  });
  test('dated meal is stored on its own day and survives reload', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesDailyLogRepository();
    final cubit = HomeCubit(repository);
    await cubit.load();
    final date = DateTime(2024, 2, 3, 12, 30);
    cubit.addMeal(
      MealItem(
        id: 'dated',
        name: 'Lunch',
        calories: 400,
        protein: 10,
        carbs: 20,
        fats: 5,
        time: '12:30 PM',
        type: MealType.lunch,
        timestamp: date,
        portion: '2 servings',
      ),
    );
    await cubit.close();
    final saved = await repository.loadAll();
    final meal = saved[repository.keyFor(date)]!.meals.single;
    expect(meal.timestamp, date);
    expect(meal.portion, '2 servings');
  });
  test(
    'updates only the selected daily log and persists each mutation',
    () async {
      final repository = _MemoryDailyLogRepository();
      final cubit = HomeCubit(repository);
      await cubit.load();
      final initialMeals = cubit.state.currentLog.meals.length;

      cubit.addWater(250);
      cubit.setSleep(420);
      cubit.addMeal(
        const MealItem(
          id: 'lunch',
          name: 'Lunch',
          calories: 500,
          protein: 30,
          carbs: 40,
          fats: 12,
          time: 'Now',
          type: MealType.lunch,
        ),
      );

      expect(cubit.state.currentLog.currentWaterMl, 250);
      expect(cubit.state.currentLog.currentSleepMinutes, 420);
      expect(cubit.state.currentLog.meals, hasLength(initialMeals + 1));
      await cubit.close();
      expect(repository.saveCount, greaterThanOrEqualTo(3));
    },
  );

  test(
    'clearing history removes journal data but keeps a usable selected day',
    () async {
      final repository = _MemoryDailyLogRepository();
      final cubit = HomeCubit(repository);
      await cubit.load();
      cubit.addWater(500);
      cubit.addBurnedCalories(200);

      await cubit.clearHistory();

      expect(repository._logs, isEmpty);
      expect(cubit.state.logs, hasLength(1));
      expect(cubit.state.currentLog.currentWaterMl, 0);
      expect(cubit.state.currentLog.burnedCalories, 0);
      await cubit.close();
    },
  );
}

class _MemoryDailyLogRepository implements DailyLogRepository {
  final Map<String, DailyLog> _logs = {};
  int saveCount = 0;

  @override
  DailyLog createEmpty(DateTime date) => DailyLog(
    date: dayOf(date),
    goalCalories: 1881,
    goalWaterMl: 2000,
    goalSleepMinutes: 480,
  );
  @override
  DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);
  @override
  String keyFor(DateTime date) => '${date.year}-${date.month}-${date.day}';
  @override
  Future<Map<String, DailyLog>> loadAll() async => Map.of(_logs);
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
  }) => throw UnimplementedError();
  @override
  Future<void> saveAll(Map<String, DailyLog> logs) async {
    _logs
      ..clear()
      ..addAll(logs);
    saveCount++;
  }
}
