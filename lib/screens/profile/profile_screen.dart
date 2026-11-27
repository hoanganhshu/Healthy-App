import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import 'account_settings_screen.dart';
import 'activity_health_screen.dart';
import 'appearance_data_screen.dart';
import 'edit_profile_screen.dart';
import 'goals_nutrition_screen.dart';
import 'personal_details_screen.dart';
import 'tracking_reminders_screen.dart';

class ProfileScreen extends StatelessWidget {
  final ui.Image? preloadedAvatar;
  const ProfileScreen({super.key, this.preloadedAvatar});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFFAFAF8);
    final cardBg = isDark ? const Color(0xFF222624) : const Color(0xFFF4F3F1);
    final profile = context.watch<ProfileCubit>().state;
    final currentLog = context.watch<HomeCubit>().state.currentLog;

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Screen Title
                    Text(
                      'Profile',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // User Profile Row (Avatar 72dp, Title, Subtitle, Edit pill)
                    Row(
                      children: [
                        ClipOval(
                          child: preloadedAvatar != null
                              ? RawImage(
                                  image: preloadedAvatar!,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : profile.avatarPath.isNotEmpty &&
                                    File(profile.avatarPath).existsSync()
                              ? Image.file(
                                  File(profile.avatarPath),
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : File('assets/images/alex_avatar.png')
                                    .existsSync()
                              ? Image.file(
                                  File('assets/images/alex_avatar.png'),
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 72,
                                  height: 72,
                                  color: isDark
                                      ? const Color(0xFF2E3230)
                                      : const Color(0xFFE5E5E5),
                                  child: const Icon(
                                    Icons.person,
                                    size: 42,
                                    color: Color(0xFF999999),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name.isEmpty
                                    ? 'Your profile'
                                    : profile.name,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Stay consistent, feel better',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 13,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Edit Pill Button
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const EditProfileScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.textPrimary,
                                width: 1.2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit,
                                  size: 15,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // SECTION: TODAY
                    Text(
                      'Today',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // SECTION: HEALTH METRICS (3 Tiles: Weight, Daily Cal, Active Cal)
                    Text(
                      'Health metrics',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildHealthTile(
                            icon: Icons.monitor_weight_outlined,
                            value: profile.units == 'Imperial'
                                ? (profile.weightKg * 2.20462).toStringAsFixed(
                                    1,
                                  )
                                : profile.weightKg.toStringAsFixed(1),
                            unit: profile.units == 'Imperial' ? 'lb' : 'kg',
                            label: 'Current weight',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const GoalsNutritionScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildHealthTile(
                            icon: Icons.local_fire_department_outlined,
                            value: profile
                                .calorieGoalAt(DateTime.now())
                                .toString(),
                            unit: 'kcal',
                            label: 'Daily calories',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const GoalsNutritionScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildHealthTile(
                            icon: Icons.directions_run_outlined,
                            value: '${currentLog.burnedCalories}',
                            unit: 'kcal',
                            label: 'Active calories',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ActivityHealthScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // SECTION: PROFILE & SETTINGS (6 Cards: 3 rows of 2)
                    Text(
                      'Profile & settings',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Row 1: Personal details | Goals & nutrition
                    Row(
                      children: [
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.person_outline,
                            title: 'Personal details',
                            subtitle: 'Body & preferences',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PersonalDetailsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.my_location,
                            title: 'Goals & nutrition',
                            subtitle: 'Targets & macros',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const GoalsNutritionScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Row 2: Activity & health | Tracking & reminders
                    Row(
                      children: [
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.favorite_outline,
                            title: 'Activity & health',
                            subtitle: 'Movement data',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ActivityHealthScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.notifications_none,
                            title: 'Tracking & reminders',
                            subtitle: 'Daily routines',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const TrackingRemindersScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Row 3: Appearance & data | Account
                    Row(
                      children: [
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.pie_chart_outline,
                            title: 'Appearance & data',
                            subtitle: 'Display & export',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AppearanceDataScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSettingsTile(
                            icon: Icons.verified_user_outlined,
                            title: 'Account',
                            subtitle: 'Security & plan',
                            cardBg: cardBg,
                            colors: colors,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AccountSettingsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Nav Bar (matching stitch design)
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: screenBg,
                border: Border(
                  top: BorderSide(color: colors.outlineWarm, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.home_outlined,
                      size: 26,
                      color: colors.textSecondary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.show_chart,
                      size: 26,
                      color: colors.textSecondary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.fitness_center,
                      size: 26,
                      color: colors.textSecondary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.person,
                      size: 28,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTile({
    required IconData icon,
    required String value,
    required String unit,
    required String label,
    required Color cardBg,
    required dynamic colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 112,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 24, color: colors.textPrimary),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        unit,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 11,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color cardBg,
    required dynamic colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 104,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 24, color: colors.textPrimary),
                Icon(Icons.north_east, size: 18, color: colors.textSecondary),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
