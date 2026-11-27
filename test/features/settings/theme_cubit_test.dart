import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('theme selection persists across cubit reload', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ThemeCubit();
    await first.ready;
    await first.setThemeMode(ThemeMode.dark);
    await first.close();
    final restored = ThemeCubit();
    await restored.ready;
    expect(restored.state, ThemeMode.dark);
    await restored.close();
  });
}
