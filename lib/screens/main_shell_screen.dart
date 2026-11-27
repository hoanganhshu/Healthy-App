import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/app_icon.dart';
import 'home/home_screen.dart';
import 'coach/coach_ai_screen.dart';
import 'progress/progress_screen.dart';
import 'profile/profile_screen.dart';
import 'home/dialogs/add_entry_bottom_sheet.dart';
import 'home/dialogs/add_food_manually_bottom_sheet.dart';
import 'home/dialogs/add_burned_bottom_sheet.dart';
import 'home/camera_screen.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/home/presentation/cubit/home_state.dart';
import '../features/home/domain/daily_goal_resolver.dart';
import '../features/profile/presentation/profile_cubit.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  String? _recordedGoal;

  final List<Widget> _screens = const [
    HomeScreen(),
    CoachAiScreen(),
    ProgressScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    final homeState = context.watch<HomeCubit>().state;
    if (homeState.status == HomeStatus.ready) {
      final now = DateTime.now();
      final goal = DailyGoalResolver.resolve(profile, homeState.logs, now);
      final marker = '${DailyGoalResolver.dayKey(now)}:$goal';
      if (_recordedGoal != marker) {
        _recordedGoal = marker;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.read<HomeCubit>().recordDailyGoal(now, goal);
        });
      }
    }
    final journalStatus = context.select(
      (HomeCubit cubit) => cubit.state.status,
    );
    if (journalStatus == HomeStatus.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final barBg = isDark ? const Color(0xFF242424) : const Color(0xFFEFEFEF);
    final activeItemBg = isDark ? const Color(0xFF383838) : Colors.white;

    return Scaffold(
      backgroundColor: colors.bgHome,
      body: Stack(
        children: [
          // Current Tab Page
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_currentIndex),
                child: _screens[_currentIndex],
              ),
            ),
          ),

          // Floating Action Button (above the bottom bar on the right)
          Positioned(
            right: 16,
            bottom: 104,
            child: SizedBox(
              width: 54,
              height: 54,
              child: FloatingActionButton(
                onPressed: () => AddEntryBottomSheet.show(
                  context,
                  onScanFood: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CameraScreen()),
                  ),
                  onScanBarcode: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CameraScreen(barcode: true),
                    ),
                  ),
                  onAddManual: () => AddFoodManuallyBottomSheet.show(
                    context,
                    onMealAdded: context.read<HomeCubit>().addMeal,
                  ),
                  onAddActivity: () => AddBurnedBottomSheet.show(
                    context,
                    onActivityLogged: (calories, activity) => context
                        .read<HomeCubit>()
                        .addBurnedCalories(calories, activity: activity),
                  ),
                ),
                backgroundColor: AppColors.accentGreen,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: const CircleBorder(),
                child: const AppIcon('ic_plus', size: 24, color: Colors.white),
              ),
            ),
          ),

          // Floating Bottom Navigation Bar (58dp height, rounded 99dp capsule)
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: Container(
              height: 58,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: barBg,
                borderRadius: BorderRadius.circular(99),
                border: isDark
                    ? Border.all(color: const Color(0xFF383838), width: 1)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _buildNavItem(0, 'Home', 'ic_nav_home', activeItemBg, colors),
                  _buildNavItem(
                    1,
                    'Coach AI',
                    'ic_nav_chat',
                    activeItemBg,
                    colors,
                  ),
                  _buildNavItem(
                    2,
                    'Progress',
                    'ic_nav_progress',
                    activeItemBg,
                    colors,
                  ),
                  _buildNavItem(
                    3,
                    'Profile',
                    'ic_nav_profile',
                    activeItemBg,
                    colors,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String label,
    String iconName,
    Color activeBg,
    dynamic colors,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: isSelected
              ? BoxDecoration(
                  color: activeBg,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                )
              : null,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                iconName,
                size: 20,
                color: isSelected
                    ? (isDark ? Colors.white : AppColors.textPrimaryLight)
                    : (isDark
                          ? const Color(0xFFA0A0A0)
                          : const Color(0xFF6E7772)),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? Colors.white : AppColors.textPrimaryLight)
                      : (isDark
                            ? const Color(0xFFA0A0A0)
                            : const Color(0xFF6E7772)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
