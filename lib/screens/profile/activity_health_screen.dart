import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../home/dialogs/add_burned_bottom_sheet.dart';

class ActivityHealthScreen extends StatefulWidget {
  const ActivityHealthScreen({super.key});

  @override
  State<ActivityHealthScreen> createState() => _ActivityHealthScreenState();
}

class _ActivityHealthScreenState extends State<ActivityHealthScreen> {
  @override
  Widget build(BuildContext context) {
    final currentLog = context.watch<HomeCubit>().state.currentLog;
    final profile = context.watch<ProfileCubit>().state;
    final burnedKcal = currentLog.burnedCalories;
    final activityLevel = profile.activity.isEmpty
        ? 'Not set'
        : profile.activity;
    final burnedGoal = profile.activeCaloriesGoal;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2220) : const Color(0xFFF4F3F3);
    final promoCardBg = isDark
        ? const Color(0xFF252927)
        : const Color(0xFFE8E8E8);
    final outlineColor = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFCFC4C5).withValues(alpha: 0.5);

    final progress = burnedGoal > 0
        ? (burnedKcal / burnedGoal).clamp(0.0, 1.0)
        : 0.0;
    final percent = (progress * 100).toInt();

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: outlineColor, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Activity settings saved'),
                        ),
                      );
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Text(
                      'Activity & health',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Move with intention. Keep your health data connected.',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // CARD 1: TODAY'S MOVEMENT
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: outlineColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TODAY'S MOVEMENT",
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '$burnedKcal',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 48,
                                          fontWeight: FontWeight.w300,
                                          letterSpacing: -1,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'kcal',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'of $burnedGoal kcal goal',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      color: colors.textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              // Circular Progress Ring
                              SizedBox(
                                width: 88,
                                height: 88,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 84,
                                      height: 84,
                                      child: CircularProgressIndicator(
                                        value: progress,
                                        strokeWidth: 7,
                                        backgroundColor: isDark
                                            ? const Color(0xFF383838)
                                            : const Color(0xFFE5E2E1),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                              Color(0xFF22C55E),
                                            ),
                                      ),
                                    ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.directions_walk,
                                          size: 26,
                                          color: colors.textPrimary,
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          '$percent%',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Card Footer (Edit goal | On track)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => _editGoal(burnedGoal),
                                child: Text(
                                  'Edit goal',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    color: colors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 14,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                color: outlineColor,
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: colors.textPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                'On track',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  color: colors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SECTION 2: ACTIVITY LEVEL ROW
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: outlineColor, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2A2D2B)
                                  : const Color(0xFFEEEEEE),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.directions_run,
                                size: 24,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ACTIVITY LEVEL',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    color: colors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  activityLevel,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  profile.activity.isEmpty
                                      ? 'Set this in Goals & nutrition'
                                      : 'Your selected activity level',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    color: colors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.textPrimary,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.arrow_forward,
                                size: 18,
                                color: isDark
                                    ? const Color(0xFF141715)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // CARD 3: HEALTH CONNECT
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: promoCardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: outlineColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.monitor_heart_outlined,
                                      size: 38,
                                      color: colors.textPrimary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Health Connect',
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Steps, workouts, sleep, weight and heart rate',
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 13,
                                              color: colors.textSecondary,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.textPrimary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'NOT CONNECTED',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                    color: isDark
                                        ? const Color(0xFF141715)
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          GestureDetector(
                            onTap: () => ScaffoldMessenger.of(context)
                                .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Health Connect is not available in this Flutter build yet.',
                                    ),
                                  ),
                                ),
                            child: Row(
                              children: [
                                Text(
                                  'Manage connection',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 16,
                                  color: colors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // SECTION 4: ADD ACTIVITY MANUALLY
                    GestureDetector(
                      onTap: () => AddBurnedBottomSheet.show(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: outlineColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.add,
                                  size: 22,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Add activity manually',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Log a workout or burned calories',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 13,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward,
                              size: 18,
                              color: colors.textPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SECTION 5: DATA ACCESS
                    Text(
                      'Data access',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose what is shared',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2-Column Data Access Grid
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildPermissionTile(
                                'Steps',
                                Icons.directions_walk,
                                const Color(0xFFF97316),
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildPermissionTile(
                                'Exercise',
                                Icons.fitness_center,
                                const Color(0xFFA855F7),
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildPermissionTile(
                                'Sleep',
                                Icons.bedtime,
                                const Color(0xFF6366F1),
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildPermissionTile(
                                'Weight',
                                Icons.scale,
                                const Color(0xFF14B8A6),
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildPermissionTile(
                                'Heart rate',
                                Icons.favorite_border,
                                const Color(0xFFEF4444),
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildAboutPermissionsTile(
                                cardBg,
                                outlineColor,
                                colors,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Save changes button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.textPrimary,
                          foregroundColor: isDark
                              ? const Color(0xFF141715)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Changes saved')),
                          );
                          Navigator.maybePop(context);
                        },
                        child: Text(
                          'Save changes',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile(
    String title,
    IconData icon,
    Color iconColor,
    Color cardBg,
    Color outlineColor,
    dynamic colors,
  ) {
    final profile = context.watch<ProfileCubit>().state;
    final isEnabled = profile.healthDataAccess[title] ?? false;

    return GestureDetector(
      onTap: () => context.read<ProfileCubit>().save(
        profile.copyWith(
          healthDataAccess: {...profile.healthDataAccess, title: !isEnabled},
        ),
      ),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: outlineColor, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              isEnabled ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: isEnabled
                  ? colors.textPrimary
                  : colors.textSecondary.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutPermissionsTile(
    Color cardBg,
    Color outlineColor,
    dynamic colors,
  ) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: outlineColor, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: colors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'About permissions',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.arrow_forward, size: 14, color: colors.textSecondary),
        ],
      ),
    );
  }

  void _editGoal(int currentGoal) {
    final controller = TextEditingController(text: currentGoal.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Burned Calories Goal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 'kcal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                context.read<ProfileCubit>().save(
                  context.read<ProfileCubit>().state.copyWith(
                    activeCaloriesGoal: val,
                  ),
                );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
