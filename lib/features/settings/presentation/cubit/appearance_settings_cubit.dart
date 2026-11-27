import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/appearance_preferences_repository.dart';
import '../../domain/appearance_preferences.dart';

class AppearanceSettingsCubit extends Cubit<AppearancePreferences> {
  AppearanceSettingsCubit(this._repository)
    : super(const AppearancePreferences()) {
    ready = _load();
  }

  final AppearancePreferencesRepository _repository;
  late final Future<void> ready;

  Future<void> _load() async {
    final preferences = await _repository.load();
    if (!isClosed) emit(preferences);
  }

  Future<void> resetInMemory() async {
    await ready;
    if (!isClosed) emit(const AppearancePreferences());
  }

  Future<void> setWeekStarts(String value) =>
      _save(state.copyWith(weekStarts: value));
  Future<void> setAnalyticsSharing(bool value) =>
      _save(state.copyWith(analyticsSharing: value));

  Future<void> _save(AppearancePreferences value) async {
    await ready;
    await _repository.save(value);
    if (!isClosed) emit(value);
  }
}
