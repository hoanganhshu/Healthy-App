import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'features/home/data/repositories/shared_preferences_daily_log_repository.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';
import 'features/settings/presentation/cubit/language_cubit.dart';
import 'features/settings/data/appearance_preferences_repository.dart';
import 'features/settings/presentation/cubit/appearance_settings_cubit.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/data/profile_remote_sync.dart';
import 'features/profile/presentation/profile_cubit.dart';
import 'features/reminders/data/reminder_settings_repository.dart';
import 'features/reminders/data/notification_scheduler.dart';
import 'features/reminders/presentation/reminder_settings_cubit.dart';
import 'screens/main_shell_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LanguageCubit()),
        BlocProvider(
          create: (_) =>
              AppearanceSettingsCubit(AppearancePreferencesRepository()),
        ),
        BlocProvider(
          create: (_) => ProfileCubit(
            ProfileRepository(remoteSync: FirebaseProfileRemoteSync()),
          ),
        ),
        BlocProvider(
          create: (_) => ReminderSettingsCubit(
            ReminderSettingsRepository(),
            scheduler: NotificationScheduler(),
          ),
        ),
        BlocProvider(
          create: (_) => HomeCubit(SharedPreferencesDailyLogRepository()),
        ),
      ],
      child: const AiFoodCaloApp(),
    ),
  );
}

class AiFoodCaloApp extends StatelessWidget {
  const AiFoodCaloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) => MaterialApp(
        title: 'NutriAI Calorie Counter',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const _StartupGate(),
      ),
    );
  }
}

class _StartupGate extends StatelessWidget {
  const _StartupGate();
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    return FutureBuilder<void>(
      future: cubit.ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to load profile')),
          );
        }
        return cubit.state.onboardingComplete
            ? const MainShellScreen()
            : const OnboardingScreen();
      },
    );
  }
}
