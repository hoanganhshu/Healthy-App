import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_food_calo_flutter/core/theme/app_theme.dart';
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
import 'package:ai_food_calo_flutter/screens/main_shell_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/home_screen.dart';
import 'package:ai_food_calo_flutter/screens/coach/coach_ai_screen.dart';
import 'package:ai_food_calo_flutter/screens/coach/chat_screen.dart';
import 'package:ai_food_calo_flutter/screens/coach/ask_and_analyze_screen.dart';
import 'package:ai_food_calo_flutter/screens/progress/progress_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/profile_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/tracking_reminders_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/streak_dialog.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/add_water_dialog.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/add_sleep_dialog.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/add_food_manually_bottom_sheet.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/add_entry_bottom_sheet.dart';
import 'package:ai_food_calo_flutter/screens/home/dialogs/add_burned_bottom_sheet.dart';
import 'package:ai_food_calo_flutter/screens/home/today_meals_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/exercise_log_screen.dart';
import 'package:ai_food_calo_flutter/screens/coach/dialogs/voice_input_dialog.dart';
import 'package:ai_food_calo_flutter/screens/coach/widgets/chat_history_sheet.dart';
import 'package:ai_food_calo_flutter/screens/home/full_calendar_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/personal_details_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/goals_nutrition_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/activity_health_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/appearance_data_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/account_settings_screen.dart';
import 'package:ai_food_calo_flutter/screens/profile/edit_profile_screen.dart';
import 'package:ai_food_calo_flutter/screens/auth/login_screen.dart';
import 'package:ai_food_calo_flutter/screens/paywall/paywall_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/saved_meals_screen.dart';
import 'package:ai_food_calo_flutter/screens/progress/progress_review_screen.dart';
import 'package:ai_food_calo_flutter/screens/settings/language_screen.dart';
import 'package:ai_food_calo_flutter/screens/settings/policy_screen.dart';
import 'package:ai_food_calo_flutter/screens/onboarding/onboarding_screen.dart';
import 'package:ai_food_calo_flutter/screens/onboarding/enter_name_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/camera_screen.dart';
import 'package:ai_food_calo_flutter/screens/home/result_screen.dart';

Future<void> loadFonts() async {
  final fontLoader = FontLoader('Inter');
  for (final file in [
    'assets/fonts/inter_regular.ttf',
    'assets/fonts/inter_medium.ttf',
    'assets/fonts/inter_semibold.ttf',
    'assets/fonts/inter_bold.ttf',
  ]) {
    final bytes = File(file).readAsBytesSync();
    fontLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await fontLoader.load();

  final iconFile = File(
    r'C:\src\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
  );
  if (iconFile.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons');
    final iconBytes = iconFile.readAsBytesSync();
    iconLoader.addFont(Future.value(ByteData.view(iconBytes.buffer)));
    await iconLoader.load();
  }

  final playfairFile = File('assets/fonts/playfair_display.ttf');
  if (playfairFile.existsSync()) {
    final playfairLoader = FontLoader('Playfair Display');
    final pBytes = playfairFile.readAsBytesSync();
    playfairLoader.addFont(Future.value(ByteData.view(pBytes.buffer)));
    await playfairLoader.load();
  }
}

Future<void> loadOnboardingImages() async {
  final imagePaths = [
    'assets/images/ic_gender_female.webp',
    'assets/images/ic_gender_male.webp',
    'assets/images/ic_gender_other.webp',
    'assets/images/turtle.webp',
    'assets/images/rabbit.webp',
    'assets/images/jaguar.webp',
    'assets/images/dislike.webp',
    'assets/images/like.png',
    'assets/images/fire.webp',
    'assets/images/protein.webp',
    'assets/images/carbs.webp',
    'assets/images/fats.webp',
    'assets/images/appstore.png',
    'assets/images/instagram.png',
    'assets/images/fb.png',
    'assets/images/tiktok.png',
    'assets/images/google.png',
    'assets/images/youtube.png',
  ];
  for (final p in imagePaths) {
    final file = File(p);
    if (file.existsSync()) {
      final bytes = file.readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      OnboardingScreen.preloadedImages[p] = frame.image;
    }
  }
}

Future<void> renderWidget(
  WidgetTester tester, {
  required Widget child,
  required String fileName,
  bool isDark = false,
  bool isDialog = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = Size(size.width * 2, size.height * 2);
  tester.view.devicePixelRatio = 2.0;

  final repaintKey = GlobalKey();

  final scaffoldBg = isDialog
      ? (isDark ? const Color(0xFF101010) : const Color(0xFF707070))
      : (isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF));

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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        home: Scaffold(
          backgroundColor: scaffoldBg,
          body: RepaintBoundary(
            key: repaintKey,
            child: Container(
              width: size.width,
              height: size.height,
              color: isDialog
                  ? (isDark ? const Color(0xFF0D1210) : const Color(0xFF3B403D))
                  : (isDark
                        ? const Color(0xFF121212)
                        : const Color(0xFFFFFFFF)),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 3100));

  await tester.runAsync(() async {
    final boundary =
        repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;

    final outDir = Directory('renders');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }
    final file = File('renders/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());

    final brainDir = Directory(
      r'C:\Users\ACER\.gemini\antigravity\brain\032a4103-3a9a-4237-b1c5-2f9c763162f6',
    );
    if (brainDir.existsSync()) {
      File('${brainDir.path}/$fileName')
          .writeAsBytesSync(byteData.buffer.asUint8List());
    }
    // ignore: avoid_print
    print('SUCCESS: Saved renders/$fileName');
  });

  // Cleanly tear down widget tree
  await tester.pumpWidget(const SizedBox());
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadFonts();
    await loadOnboardingImages();
  });

  testWidgets('Render Shell Light', (tester) async {
    await renderWidget(
      tester,
      child: const MainShellScreen(),
      fileName: 'flutter_shell_light.png',
    );
  });

  testWidgets('Render Shell Dark', (tester) async {
    await renderWidget(
      tester,
      child: const MainShellScreen(),
      fileName: 'flutter_shell_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Home Light', (tester) async {
    await renderWidget(
      tester,
      child: const HomeScreen(),
      fileName: 'flutter_home_light.png',
    );
  });

  testWidgets('Render Home Dark', (tester) async {
    await renderWidget(
      tester,
      child: const HomeScreen(),
      fileName: 'flutter_home_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Coach Tab Light', (tester) async {
    ui.Image? illustration;
    await tester.runAsync(() async {
      final file = File('assets/images/coach_meal_illustration.png');
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        illustration = frame.image;
      }
    });
    await renderWidget(
      tester,
      child: CoachTabScreen(preloadedIllustration: illustration),
      fileName: 'flutter_coach_tab_light.png',
      size: const Size(390, 1343),
    );
  });

  testWidgets('Render Coach Tab Dark', (tester) async {
    await renderWidget(
      tester,
      child: const CoachTabScreen(),
      fileName: 'flutter_coach_tab_dark.png',
      isDark: true,
      size: const Size(390, 1343),
    );
  });

  testWidgets('Render Ask And Analyze Light', (tester) async {
    await renderWidget(
      tester,
      child: const AskAndAnalyzeScreen(),
      fileName: 'flutter_ask_and_analyze_light.png',
      size: const Size(390, 1045),
    );
  });

  testWidgets('Render Ask And Analyze Dark', (tester) async {
    await renderWidget(
      tester,
      child: const AskAndAnalyzeScreen(),
      fileName: 'flutter_ask_and_analyze_dark.png',
      isDark: true,
      size: const Size(390, 1045),
    );
  });

  testWidgets('Render Coach Chat Light', (tester) async {
    ui.Image? chicken;
    ui.Image? yogurt;
    await tester.runAsync(() async {
      final file1 = File('assets/images/img_chicken_quinoa_bowl.jpg');
      if (file1.existsSync()) {
        final bytes = file1.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        chicken = (await codec.getNextFrame()).image;
      }
      final file2 = File('assets/images/img_greek_yogurt_berries.jpg');
      if (file2.existsSync()) {
        final bytes = file2.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        yogurt = (await codec.getNextFrame()).image;
      }
    });
    await renderWidget(
      tester,
      child: CoachScreen(
        showBackButton: true,
        preloadedChicken: chicken,
        preloadedYogurt: yogurt,
      ),
      fileName: 'flutter_coach_chat_light.png',
      size: const Size(390, 1062),
    );
  });

  testWidgets('Render Coach Chat Dark', (tester) async {
    await renderWidget(
      tester,
      child: const CoachScreen(showBackButton: true),
      fileName: 'flutter_coach_chat_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Tracking Reminders Light', (tester) async {
    await renderWidget(
      tester,
      child: const TrackingRemindersScreen(),
      fileName: 'flutter_tracking_reminders_light.png',
      size: const Size(390, 1314),
    );
  });

  testWidgets('Render Tracking Reminders Dark', (tester) async {
    await renderWidget(
      tester,
      child: const TrackingRemindersScreen(),
      fileName: 'flutter_tracking_reminders_dark.png',
      isDark: true,
      size: const Size(390, 1100),
    );
  });

  testWidgets('Render Progress Light', (tester) async {
    await renderWidget(
      tester,
      child: const ProgressScreen(),
      fileName: 'flutter_progress_light.png',
      size: const Size(390, 1280),
    );
  });

  testWidgets('Render Progress Dark', (tester) async {
    await renderWidget(
      tester,
      child: const ProgressScreen(),
      fileName: 'flutter_progress_dark.png',
      size: const Size(390, 1280),
      isDark: true,
    );
  });

  testWidgets('Render Profile Light', (tester) async {
    ui.Image? image;
    await tester.runAsync(() async {
      final file = File('assets/images/alex_avatar.png');
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        image = frame.image;
      }
    });
    await renderWidget(
      tester,
      child: ProfileScreen(preloadedAvatar: image),
      fileName: 'flutter_profile_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Profile Dark', (tester) async {
    await renderWidget(
      tester,
      child: const ProfileScreen(),
      fileName: 'flutter_profile_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Streak Dialog Light', (tester) async {
    await renderWidget(
      tester,
      child: Container(
        color: const Color(0xFFF9F9F9),
        alignment: Alignment.center,
        child: const StreakDialog(currentStreak: 10, longestStreak: 30),
      ),
      fileName: 'flutter_dialog_streak_light.png',
      size: const Size(336, 512),
    );
  });

  testWidgets('Render Streak Dialog Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Center(
        child: StreakDialog(currentStreak: 2, longestStreak: 1),
      ),
      fileName: 'flutter_dialog_streak_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Sleep Dialog Light', (tester) async {
    await renderWidget(
      tester,
      child: Container(
        color: const Color(0xFFF3F4F6),
        alignment: Alignment.center,
        child: const AddSleepDialog(),
      ),
      fileName: 'flutter_dialog_sleep_light.png',
      size: const Size(390, 884),
    );
  });

  testWidgets('Render Sleep Dialog Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Center(child: AddSleepDialog()),
      fileName: 'flutter_dialog_sleep_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Water Dialog Light', (tester) async {
    await renderWidget(
      tester,
      child: Container(
        color: const Color(0xFFF3F4F6),
        alignment: Alignment.center,
        child: const AddWaterDialog(),
      ),
      fileName: 'flutter_dialog_water_light.png',
      size: const Size(390, 884),
    );
  });

  testWidgets('Render Water Dialog Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Center(child: AddWaterDialog()),
      fileName: 'flutter_dialog_water_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Voice Dialog Light', (tester) async {
    await renderWidget(
      tester,
      child: const Center(child: VoiceInputDialog()),
      fileName: 'flutter_dialog_voice_input_light.png',
      isDialog: true,
    );
  });

  testWidgets('Render Voice Dialog Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Center(child: VoiceInputDialog()),
      fileName: 'flutter_dialog_voice_input_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Add Food Sheet Light', (tester) async {
    await renderWidget(
      tester,
      child: Container(
        color: const Color(0xFF333333),
        alignment: Alignment.bottomCenter,
        child: const AddFoodBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_food_light.png',
      size: const Size(390, 884),
    );
  });

  testWidgets('Render Add Food Sheet Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: AddFoodBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_food_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Chat History Sheet Light', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: ChatHistorySheet(),
      ),
      fileName: 'flutter_sheet_chat_history_light.png',
      isDialog: true,
    );
  });

  testWidgets('Render Chat History Sheet Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: ChatHistorySheet(),
      ),
      fileName: 'flutter_sheet_chat_history_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Add Entry Sheet Light', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: AddEntryBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_entry_light.png',
      isDialog: true,
    );
  });

  testWidgets('Render Add Entry Sheet Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: AddEntryBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_entry_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Add Burned Sheet Light', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: AddBurnedBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_burned_light.png',
      isDialog: true,
    );
  });

  testWidgets('Render Add Burned Sheet Dark', (tester) async {
    await renderWidget(
      tester,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: AddBurnedBottomSheet(),
      ),
      fileName: 'flutter_sheet_add_burned_dark.png',
      isDark: true,
      isDialog: true,
    );
  });

  testWidgets('Render Today Meals Light', (tester) async {
    ui.Image? oatmealImage;
    ui.Image? chickenImage;
    ui.Image? yogurtImage;
    ui.Image? salmonImage;

    await tester.runAsync(() async {
      Future<ui.Image?> decodeImage(String path) async {
        final f = File(path);
        if (!f.existsSync()) return null;
        final bytes = f.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        return frame.image;
      }

      oatmealImage = await decodeImage('assets/images/meal_oatmeal.jpg');
      chickenImage = await decodeImage('assets/images/meal_chicken.jpg');
      yogurtImage = await decodeImage('assets/images/meal_yogurt.jpg');
      salmonImage = await decodeImage('assets/images/meal_salmon.jpg');
    });

    await renderWidget(
      tester,
      child: TodayMealsScreen(
        oatmealImage: oatmealImage,
        chickenImage: chickenImage,
        yogurtImage: yogurtImage,
        salmonImage: salmonImage,
      ),
      fileName: 'flutter_today_meals_light.png',
      size: const Size(390, 1014),
    );
  });

  testWidgets('Render Today Meals Dark', (tester) async {
    await renderWidget(
      tester,
      child: const TodayMealsScreen(),
      fileName: 'flutter_today_meals_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Exercise Log Light', (tester) async {
    await renderWidget(
      tester,
      child: const ExerciseLogScreen(),
      fileName: 'flutter_exercise_log_light.png',
    );
  });

  testWidgets('Render Exercise Log Dark', (tester) async {
    await renderWidget(
      tester,
      child: const ExerciseLogScreen(),
      fileName: 'flutter_exercise_log_dark.png',
      isDark: true,
    );
  });

  testWidgets('Render Full Calendar Light', (tester) async {
    await renderWidget(
      tester,
      child: FullCalendarScreen(
        initialDate: DateTime(2026, 8, 26),
        onSelected: (_) {},
      ),
      fileName: 'flutter_full_calendar_light.png',
      size: const Size(390, 1068),
    );
  });

  testWidgets('Render Full Calendar Dark', (tester) async {
    await renderWidget(
      tester,
      child: FullCalendarScreen(
        initialDate: DateTime(2026, 8, 26),
        onSelected: (_) {},
      ),
      fileName: 'flutter_full_calendar_dark.png',
      isDark: true,
      size: const Size(390, 1068),
    );
  });

  testWidgets('Render Personal Details Light', (tester) async {
    ui.Image? image;
    await tester.runAsync(() async {
      final file = File('assets/images/alex_avatar.png');
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        image = frame.image;
      }
    });
    await renderWidget(
      tester,
      child: PersonalDetailsScreen(preloadedAvatar: image),
      fileName: 'flutter_personal_details_light.png',
      size: const Size(390, 1060),
    );
  });

  testWidgets('Render Personal Details Dark', (tester) async {
    await renderWidget(
      tester,
      child: const PersonalDetailsScreen(),
      fileName: 'flutter_personal_details_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Goals Nutrition Light', (tester) async {
    await renderWidget(
      tester,
      child: const GoalsNutritionScreen(),
      fileName: 'flutter_goals_nutrition_light.png',
      size: const Size(390, 1014),
    );
  });

  testWidgets('Render Goals Nutrition Dark', (tester) async {
    await renderWidget(
      tester,
      child: const GoalsNutritionScreen(),
      fileName: 'flutter_goals_nutrition_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Activity Health Light', (tester) async {
    await renderWidget(
      tester,
      child: const ActivityHealthScreen(),
      fileName: 'flutter_activity_health_light.png',
      size: const Size(390, 1200),
    );
  });

  testWidgets('Render Activity Health Dark', (tester) async {
    await renderWidget(
      tester,
      child: const ActivityHealthScreen(),
      fileName: 'flutter_activity_health_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Appearance Data Light', (tester) async {
    ui.Image? image;
    await tester.runAsync(() async {
      final file = File('assets/images/img_theme_preview.webp');
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        image = frame.image;
      }
    });
    await renderWidget(
      tester,
      child: AppearanceDataScreen(preloadedPreview: image),
      fileName: 'flutter_appearance_data_light.png',
      size: const Size(390, 1444),
    );
  });

  testWidgets('Render Appearance Data Dark', (tester) async {
    await renderWidget(
      tester,
      child: const AppearanceDataScreen(),
      fileName: 'flutter_appearance_data_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Account Settings Light', (tester) async {
    await renderWidget(
      tester,
      child: const AccountSettingsScreen(),
      fileName: 'flutter_account_settings_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Account Settings Dark', (tester) async {
    await renderWidget(
      tester,
      child: const AccountSettingsScreen(),
      fileName: 'flutter_account_settings_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  // --- NEW SCREENS AUDIT & EXPANSION ---

  testWidgets('Render Login Sign In Light', (tester) async {
    await renderWidget(
      tester,
      child: const LoginScreen(isSignUp: false),
      fileName: 'flutter_login_signin_light.png',
      size: const Size(390, 1122),
    );
  });

  testWidgets('Render Login Sign In Dark', (tester) async {
    await renderWidget(
      tester,
      child: const LoginScreen(isSignUp: false),
      fileName: 'flutter_login_signin_dark.png',
      isDark: true,
      size: const Size(390, 1122),
    );
  });

  testWidgets('Render Login Sign Up Light', (tester) async {
    await renderWidget(
      tester,
      child: const LoginScreen(isSignUp: true),
      fileName: 'flutter_login_signup_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Login Sign Up Dark', (tester) async {
    await renderWidget(
      tester,
      child: const LoginScreen(isSignUp: true),
      fileName: 'flutter_login_signup_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Paywall Light', (tester) async {
    await renderWidget(
      tester,
      child: const PaywallScreen(),
      fileName: 'flutter_paywall_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Paywall Dark', (tester) async {
    await renderWidget(
      tester,
      child: const PaywallScreen(),
      fileName: 'flutter_paywall_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Edit Profile Light', (tester) async {
    await renderWidget(
      tester,
      child: const EditProfileScreen(),
      fileName: 'flutter_edit_profile_light.png',
      size: const Size(390, 930),
    );
  });

  testWidgets('Render Edit Profile Dark', (tester) async {
    await renderWidget(
      tester,
      child: const EditProfileScreen(),
      fileName: 'flutter_edit_profile_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Saved Meals Light', (tester) async {
    await renderWidget(
      tester,
      child: const SavedMealsScreen(),
      fileName: 'flutter_saved_meals_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Saved Meals Dark', (tester) async {
    await renderWidget(
      tester,
      child: const SavedMealsScreen(),
      fileName: 'flutter_saved_meals_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Progress Review Light', (tester) async {
    await renderWidget(
      tester,
      child: const ProgressReviewScreen(),
      fileName: 'flutter_progress_review_light.png',
      size: const Size(390, 1406),
    );
  });

  testWidgets('Render Progress Review Dark', (tester) async {
    await renderWidget(
      tester,
      child: const ProgressReviewScreen(),
      fileName: 'flutter_progress_review_dark.png',
      isDark: true,
      size: const Size(390, 1406),
    );
  });

  testWidgets('Render Language Light', (tester) async {
    await renderWidget(
      tester,
      child: const LanguageScreen(),
      fileName: 'flutter_language_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Language Dark', (tester) async {
    await renderWidget(
      tester,
      child: const LanguageScreen(),
      fileName: 'flutter_language_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Policy Light', (tester) async {
    await renderWidget(
      tester,
      child: const PolicyScreen(title: 'Privacy Policy', isPrivacy: true),
      fileName: 'flutter_policy_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Policy Dark', (tester) async {
    await renderWidget(
      tester,
      child: const PolicyScreen(title: 'Privacy Policy', isPrivacy: true),
      fileName: 'flutter_policy_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Meal Result Light', (tester) async {
    ui.Image? image;
    await tester.runAsync(() async {
      final file = File('assets/images/hero_meal_result.jpg');
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        image = frame.image;
      }
    });
    await renderWidget(
      tester,
      child: MealResultScreen(preloadedImage: image),
      fileName: 'flutter_meal_result_light.png',
      size: const Size(390, 1400),
    );
  });

  testWidgets('Render Meal Result Dark', (tester) async {
    await renderWidget(
      tester,
      child: const MealResultScreen(),
      fileName: 'flutter_meal_result_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Scan Food Dark', (tester) async {
    ui.Image? bgImage;
    ui.Image? thumbImage;
    await tester.runAsync(() async {
      final bgFile = File('assets/images/camera_food_bg.jpg');
      if (bgFile.existsSync()) {
        final bytes = bgFile.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        bgImage = frame.image;
      }
      final thumbFile = File('assets/images/camera_last_preview.jpg');
      if (thumbFile.existsSync()) {
        final bytes = thumbFile.readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        thumbImage = frame.image;
      }
    });

    await renderWidget(
      tester,
      child: ScanFoodScreen(
        preloadedBgImage: bgImage,
        preloadedThumbImage: thumbImage,
      ),
      fileName: 'flutter_scan_food_dark.png',
      isDark: true,
      size: const Size(390, 891),
    );
  });

  testWidgets('Render Onboarding Goal Light', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 0),
      fileName: 'flutter_onboarding_goal_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Onboarding Goal Dark', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 0),
      fileName: 'flutter_onboarding_goal_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Onboarding Height Light', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 7),
      fileName: 'flutter_onboarding_height_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Onboarding Height Dark', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 7),
      fileName: 'flutter_onboarding_height_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Onboarding Name Light', (tester) async {
    await renderWidget(
      tester,
      child: const EnterNameScreen(),
      fileName: 'flutter_onboarding_name_light.png',
      size: const Size(390, 884),
    );
  });

  testWidgets('Render Onboarding Name Dark', (tester) async {
    await renderWidget(
      tester,
      child: const EnterNameScreen(),
      fileName: 'flutter_onboarding_name_dark.png',
      isDark: true,
      size: const Size(390, 884),
    );
  });

  testWidgets('Render Onboarding Plan Setup Light', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 16),
      fileName: 'flutter_onboarding_plan_setup_light.png',
      size: const Size(390, 844),
    );
  });

  testWidgets('Render Onboarding Plan Setup Dark', (tester) async {
    await renderWidget(
      tester,
      child: const OnboardingScreen(initialStep: 16),
      fileName: 'flutter_onboarding_plan_setup_dark.png',
      isDark: true,
      size: const Size(390, 844),
    );
  });

  const onboardingStepsList = [
    (0, '00_goal'),
    (1, '01_accomplish'),
    (2, '02_obstacle'),
    (3, '03_name'),
    (4, '04_address'),
    (5, '05_gender'),
    (6, '06_birthday'),
    (7, '07_height'),
    (8, '08_current_weight'),
    (9, '09_dream_weight'),
    (10, '10_goal_speed'),
    (11, '11_workout'),
    (12, '12_diet'),
    (13, '13_other_apps'),
    (14, '14_source'),
    (15, '15_calculating'),
    (16, '16_plan_setup'),
    (17, '17_comparison'),
  ];

  for (final item in onboardingStepsList) {
    testWidgets('Render Onboarding Step ${item.$1} ${item.$2}', (tester) async {
      await renderWidget(
        tester,
        child: OnboardingScreen(initialStep: item.$1),
        fileName: 'flutter_onboarding_${item.$2}_light.png',
        size: const Size(390, 844),
      );
    });
  }
}
