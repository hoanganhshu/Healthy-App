import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/reminder_settings_repository.dart';
import '../domain/reminder_settings.dart';
import '../domain/water_reminder_plan.dart';
import '../data/notification_scheduler.dart';

class ReminderSettingsCubit extends Cubit<ReminderSettings> {
  ReminderSettingsCubit(this._repository, {this.scheduler})
    : super(const ReminderSettings()) {
    ready = _load();
  }
  final ReminderSettingsRepository _repository;
  final ReminderScheduler? scheduler;
  late final Future<void> ready;

  Future<void> _load() async {
    final settings = await _repository.load();
    if (!isClosed) emit(settings);
    await _scheduleSafely(settings);
  }

  Future<void> resetInMemory() async {
    await ready;
    const reset = ReminderSettings(paused: true);
    await _scheduleSafely(reset);
    if (!isClosed) emit(const ReminderSettings());
  }

  Future<void> save(ReminderSettings settings) async {
    await ready;
    await _repository.save(settings);
    if (!isClosed) emit(settings);
    await _scheduleSafely(settings);
  }

  Future<void> _scheduleSafely(ReminderSettings settings) async {
    try {
      await scheduler?.schedule(settings);
    } catch (_) {
      // Scheduling failures must not prevent access to locally saved settings.
    }
  }

  Future<bool> _permissionGranted() async {
    try {
      return await scheduler?.requestPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> setPaused(bool value) => save(state.copyWith(paused: value));
  Future<void> setQuietHours(bool value) =>
      save(state.copyWith(quietHoursEnabled: value));
  Future<void> setQuietWindow(int start, int end) {
    if (start < 0 || start >= 1440 || end < 0 || end >= 1440) {
      return Future.value();
    }
    String format(int value) =>
        '${(value ~/ 60).toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';
    return save(
      state.copyWith(quietStart: format(start), quietEnd: format(end)),
    );
  }

  Future<void> setWaterGoal(int value) =>
      save(state.copyWith(waterGoalMl: value.clamp(250, 10000)));
  Future<bool> setWaterEnabled(bool value) async {
    if (value && !await _permissionGranted()) {
      return false;
    }
    await save(state.copyWith(waterEnabled: value));
    return true;
  }

  Future<void> setWaterCount(int count) =>
      save(state.copyWith(waterPlan: state.waterPlan.withCount(count)));
  Future<void> setWaterInterval(int minutes) =>
      save(state.copyWith(waterPlan: state.waterPlan.withInterval(minutes)));
  Future<void> setWaterWindow(int start, int end) {
    if (start < 0 || start >= 1440 || end < 0 || end >= 1440) {
      return Future.value();
    }
    final plan = WaterReminderPlan(
      startMinutes: start,
      endMinutes: end,
    ).withInterval(state.waterPlan.intervalMinutes);
    return save(state.copyWith(waterPlan: plan));
  }

  Future<bool> setEnabled(String key, bool value) async {
    if (value && !await _permissionGranted()) {
      return false;
    }
    final enabled = {...state.enabled};
    if (value) {
      enabled.add(key);
    } else {
      enabled.remove(key);
    }
    await save(state.copyWith(enabled: enabled));
    return true;
  }

  Future<void> setTime(String key, String value) {
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value)) {
      return Future.value();
    }
    return save(state.copyWith(times: {...state.times, key: value}));
  }
}
