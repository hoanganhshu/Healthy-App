import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../models/daily_log.dart';
import '../../../../models/meal_item.dart';
import '../../../../models/sleep_session.dart';
import '../../../../models/water_entry.dart';
import '../../../../models/exercise_entry.dart';
import '../../domain/repositories/daily_log_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository)
    : super(
        HomeState(
          selectedDate: _today(),
          logs: {
            _repository.keyFor(_today()): _repository.createEmpty(_today()),
          },
        ),
      ) {
    _initialLoad = load();
  }

  final DailyLogRepository _repository;
  late final Future<void> _initialLoad;
  final Set<String> _dirtyDays = {};
  Future<void> _writes = Future.value();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> load() async {
    try {
      final restored = await _repository.loadAll();
      for (final key in _dirtyDays) {
        restored[key] = state.logs[key]!;
      }
      final selected = _repository.dayOf(state.selectedDate);
      restored.putIfAbsent(
        _repository.keyFor(selected),
        () =>
            state.logs[_repository.keyFor(selected)] ??
            _repository.createEmpty(selected),
      );
      if (isClosed) return;
      emit(
        HomeState(
          selectedDate: selected,
          logs: Map.unmodifiable(restored),
          status: HomeStatus.ready,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: 'Unable to load journal',
          ),
        );
      }
    }
  }

  void selectDate(DateTime date) {
    final selected = _repository.dayOf(date);
    final logs = Map<String, DailyLog>.from(state.logs);
    logs.putIfAbsent(
      _repository.keyFor(selected),
      () => _repository.createEmpty(selected),
    );
    emit(
      state.copyWith(
        selectedDate: selected,
        logs: Map.unmodifiable(logs),
        status: state.status,
      ),
    );
  }

  void addMeal(MealItem meal) {
    final date = meal.timestamp ?? state.selectedDate;
    final key = _repository.keyFor(date);
    final log = state.logs[key] ?? _repository.createEmpty(date);
    _update(log.copyWith(meals: [meal, ...log.meals]));
  }

  void removeMeal(String id) => _update(
    state.currentLog.copyWith(
      meals: state.currentLog.meals.where((meal) => meal.id != id).toList(),
    ),
  );
  void removeMealForDate(DateTime date, String id) {
    final log = state.logs[_repository.keyFor(date)];
    if (log != null) {
      _update(
        log.copyWith(meals: log.meals.where((meal) => meal.id != id).toList()),
      );
    }
  }

  void addWater(int ml) {
    if (ml < 1 || ml > 10000) return;
    final now = DateTime.now();
    final log =
        state.logs[_repository.keyFor(now)] ?? _repository.createEmpty(now);
    _update(
      log.copyWith(
        currentWaterMl: log.currentWaterMl + ml,
        waterEntries: [
          ...log.waterEntries,
          WaterEntry(time: now, millilitres: ml),
        ],
      ),
    );
  }

  void setWater(int ml) =>
      _update(state.currentLog.copyWith(currentWaterMl: ml.clamp(0, 10000)));
  void setSleep(int minutes) => _update(
    state.currentLog.copyWith(currentSleepMinutes: minutes.clamp(0, 1440)),
  );
  void setSleepForDate(DateTime date, int minutes) {
    final log =
        state.logs[_repository.keyFor(date)] ?? _repository.createEmpty(date);
    _update(log.copyWith(currentSleepMinutes: minutes.clamp(0, 1440)));
  }

  void saveSleepSession(SleepSession session) {
    if (session.minutes <= 0 ||
        session.minutes > 1440 ||
        session.end.isAfter(DateTime.now())) {
      return;
    }
    final logs = Map<String, DailyLog>.from(state.logs);
    for (final entry in logs.entries.toList()) {
      final old = entry.value.sleepSessions;
      final retained = old.where((item) => !item.overlaps(session)).toList();
      if (retained.length != old.length) {
        logs[entry.key] = entry.value.copyWith(
          sleepSessions: retained,
          currentSleepMinutes: retained.fold<int>(
            0,
            (sum, item) => sum + item.minutes,
          ),
        );
        _dirtyDays.add(entry.key);
      }
    }
    final key = _repository.keyFor(session.end);
    final log = logs[key] ?? _repository.createEmpty(session.end);
    final sessions = [...log.sleepSessions, session];
    logs[key] = log.copyWith(
      sleepSessions: sessions,
      currentSleepMinutes: sessions.fold<int>(
        0,
        (sum, item) => sum + item.minutes,
      ),
    );
    _dirtyDays.add(key);
    _publish(logs);
  }

  void addBurnedCalories(
    int calories, {
    String activity = 'Manual Entry',
    int durationMinutes = 0,
    String source = 'manual',
    String kind = '',
    int level = -1,
  }) {
    if (calories < 1 ||
        calories > 10000 ||
        durationMinutes < 0 ||
        durationMinutes > 720) {
      return;
    }
    final now = DateTime.now();
    final log =
        state.logs[_repository.keyFor(now)] ?? _repository.createEmpty(now);
    final entry = ExerciseEntry(
      id: now.microsecondsSinceEpoch.toString(),
      time: now,
      activity: activity,
      calories: calories,
      durationMinutes: durationMinutes,
      source: source,
      kind: kind,
      level: level,
    );
    _update(
      log.copyWith(
        burnedCalories: log.burnedCalories + calories,
        exerciseEntries: [...log.exerciseEntries, entry],
      ),
    );
  }

  void recordDailyGoal(DateTime date, int goal) {
    final log =
        state.logs[_repository.keyFor(date)] ?? _repository.createEmpty(date);
    if (log.historicalGoalCalories == goal) return;
    _update(log.copyWith(historicalGoalCalories: goal));
  }

  /// Removes all food, water, sleep and exercise records while retaining
  /// profile and app preferences.
  Future<void> clearHistory() async {
    await _initialLoad;
    await _writes;
    _dirtyDays.clear();
    await _repository.saveAll({});
    final selected = _repository.dayOf(state.selectedDate);
    emit(
      HomeState(
        selectedDate: selected,
        logs: Map.unmodifiable({
          _repository.keyFor(selected): _repository.createEmpty(selected),
        }),
        status: HomeStatus.ready,
      ),
    );
  }

  void _update(DailyLog log) {
    final logs = Map<String, DailyLog>.from(state.logs)
      ..[_repository.keyFor(log.date)] = log;
    _dirtyDays.add(_repository.keyFor(log.date));
    _publish(logs);
  }

  void _publish(Map<String, DailyLog> logs) {
    emit(
      state.copyWith(logs: Map.unmodifiable(logs), status: HomeStatus.ready),
    );
    _writes = _writes.then((_) async {
      await _initialLoad;
      await _save(Map<String, DailyLog>.from(state.logs));
    });
  }

  Future<void> _save(Map<String, DailyLog> logs) async {
    try {
      await _repository.saveAll(logs);
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: 'Unable to save journal',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _initialLoad;
    await _writes;
    await super.close();
  }
}
