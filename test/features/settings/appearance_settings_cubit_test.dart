import 'package:ai_food_calo_flutter/features/settings/data/appearance_preferences_repository.dart';
import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/appearance_settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('appearance settings persist week start and analytics choice', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = AppearancePreferencesRepository();
    final cubit = AppearanceSettingsCubit(repository);
    await cubit.ready;

    await cubit.setWeekStarts('Sunday');
    await cubit.setAnalyticsSharing(false);
    await cubit.close();

    final restored = await repository.load();
    expect(restored.weekStarts, 'Sunday');
    expect(restored.analyticsSharing, isFalse);
  });

  test('repository rejects unsupported first day of week', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = AppearanceSettingsCubit(AppearancePreferencesRepository());
    await cubit.ready;

    await expectLater(cubit.setWeekStarts('Friday'), throwsArgumentError);
    expect(cubit.state.weekStarts, 'Monday');
    await cubit.close();
  });
}
