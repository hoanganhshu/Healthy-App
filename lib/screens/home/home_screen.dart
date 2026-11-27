import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/presentation/cubit/home_state.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/domain/daily_goal_resolver.dart';
import 'widgets/today_progress_card.dart';
import 'widgets/weekly_date_strip.dart';
import 'widgets/recent_meals_card.dart';
import 'dialogs/streak_dialog.dart';
import 'dialogs/add_water_dialog.dart';
import 'dialogs/add_sleep_dialog.dart';
import 'dialogs/add_food_manually_bottom_sheet.dart';
import 'today_meals_screen.dart';
import 'exercise_log_screen.dart';
import 'full_calendar_screen.dart';
import 'saved_meals_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) {
        final profile = context.watch<ProfileCubit>().state;
        final log = homeState.currentLog.copyWith(
          goalCalories: DailyGoalResolver.resolve(
            profile,
            homeState.logs,
            DateTime.now(),
          ),
        );

        // Dynamic greeting based on current local hour (matching HomeFragment.kt)
        final hour = DateTime.now().hour;
        final greeting = (hour >= 5 && hour < 12)
            ? 'Good morning'
            : (hour >= 12 && hour < 18)
            ? 'Good afternoon'
            : (hour >= 18 && hour < 23)
            ? 'Good evening'
            : 'Good night';

        return Scaffold(
          backgroundColor: colors.bgHome,
          body: Container(
            decoration: AppColors.homeBackground(isDark),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Greeting & Streak Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.watch<ProfileCubit>().state.name.isEmpty
                                    ? greeting
                                    : '$greeting, ${context.watch<ProfileCubit>().state.name}',
                                style: AppTypography.titleLarge.copyWith(
                                  color: colors.textPrimary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Ready to nourish your day?',
                                style: AppTypography.body.copyWith(
                                  color: colors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Streak Capsule Button (Fire + number + "days")
                        GestureDetector(
                          onTap: () => StreakDialog.show(
                            context,
                            currentStreak: log.streakDays,
                            longestStreak: 1,
                          ),
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF242424)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF383838)
                                    : const Color(0xFFDADFD7),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.3 : 0.04,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/steak.webp',
                                  width: 14,
                                  height: 14,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${log.streakDays}',
                                  style: AppTypography.bodyBold.copyWith(
                                    color: colors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  log.streakDays == 1 ? 'day' : 'days',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Weekly Calendar Strip (Full width, matching native)
                    WeeklyDateStrip(
                      selectedDate: homeState.selectedDate,
                      onDateSelected: context.read<HomeCubit>().selectDate,
                      onCalendarTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FullCalendarScreen(
                            initialDate: homeState.selectedDate,
                            onSelected: context.read<HomeCubit>().selectDate,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Section 1: Today's Progress Title
                    Text(
                      "Today's progress",
                      style: AppTypography.sectionHeader.copyWith(
                        color: colors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pager: Today Progress Card (Page 1) + Nutrition Card (Page 2)
                    TodayProgressCard(
                      log: log,
                      onMealsTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TodayMealsScreen(),
                        ),
                      ),
                      onMovementTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ExerciseLogScreen(),
                        ),
                      ),
                      onWaterTap: () => AddWaterDialog.show(
                        context,
                        onSave: context.read<HomeCubit>().addWater,
                      ),
                      onSleepTap: () => AddSleepDialog.show(
                        context,
                        initialMinutes: log.currentSleepMinutes,
                        onSessionSaved: context
                            .read<HomeCubit>()
                            .saveSleepSession,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Section 2: Recent Meals Title (NO plus button, matching final_home.png)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recent meals',
                            style: AppTypography.sectionHeader.copyWith(
                              color: colors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SavedMealsScreen(),
                            ),
                          ),
                          child: const Text('Saved meals'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Recent Meals List (Empty state or circular items)
                    RecentMealsList(
                      meals: log.meals,
                      onMealTap: (_) => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TodayMealsScreen(),
                        ),
                      ),
                      onEmptyTap: () => AddFoodManuallyBottomSheet.show(
                        context,
                        onMealAdded: context.read<HomeCubit>().addMeal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
