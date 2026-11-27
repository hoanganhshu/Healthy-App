import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_food_calo_flutter/main.dart';
import 'package:ai_food_calo_flutter/features/home/data/repositories/shared_preferences_daily_log_repository.dart';
import 'package:ai_food_calo_flutter/features/home/presentation/cubit/home_cubit.dart';
import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/language_cubit.dart';
import 'package:ai_food_calo_flutter/features/settings/data/appearance_preferences_repository.dart';
import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/appearance_settings_cubit.dart';
import 'package:ai_food_calo_flutter/features/profile/data/profile_repository.dart';
import 'package:ai_food_calo_flutter/features/profile/presentation/profile_cubit.dart';
import 'package:ai_food_calo_flutter/features/reminders/data/reminder_settings_repository.dart';
import 'package:ai_food_calo_flutter/features/reminders/presentation/reminder_settings_cubit.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LanguageCubit()),
          BlocProvider(
            create: (_) =>
                AppearanceSettingsCubit(AppearancePreferencesRepository()),
          ),
          BlocProvider(create: (_) => ProfileCubit(ProfileRepository())),
          BlocProvider(
            create: (_) => ReminderSettingsCubit(ReminderSettingsRepository()),
          ),
          BlocProvider(
            create: (_) => HomeCubit(SharedPreferencesDailyLogRepository()),
          ),
        ],
        child: const AiFoodCaloApp(),
      ),
    );
    expect(find.byType(AiFoodCaloApp), findsOneWidget);
  });
}
