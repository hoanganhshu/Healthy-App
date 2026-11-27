import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    ready = _load();
  }
  static const _key = 'theme_mode_v1';
  late final Future<void> ready;

  Future<void> _load() async {
    final stored = (await SharedPreferences.getInstance()).getString(_key);
    final mode = switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (!isClosed) emit(mode);
  }

  Future<void> toggleTheme() =>
      setThemeMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  Future<void> resetInMemory() async {
    await ready;
    if (!isClosed) emit(ThemeMode.system);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await ready;
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
    if (!isClosed) emit(mode);
  }
}
