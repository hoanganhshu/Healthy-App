import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../features/reminders/presentation/reminder_settings_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';

class TrackingRemindersScreen extends StatefulWidget {
  const TrackingRemindersScreen({super.key});

  @override
  State<TrackingRemindersScreen> createState() =>
      _TrackingRemindersScreenState();
}

class _TrackingRemindersScreenState extends State<TrackingRemindersScreen> {
  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<ReminderSettingsCubit>().state;
    final now = DateTime.now();
    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final consumedWater =
        context.watch<HomeCubit>().state.logs[todayKey]?.currentWaterMl ?? 0;
    final cubit = context.read<ReminderSettingsCubit>();
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF222624) : const Color(0xFFF4F3F3);
    final iconCircleBg = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFE8E8E8);
    final outlineColor = isDark
        ? const Color(0xFF333835)
        : const Color(0xFFE2E2E2);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: outlineColor, width: 1),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: colors.textPrimary,
                      size: 24,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const Spacer(),
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: colors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reminders saved')),
                      );
                      Navigator.maybePop(context);
                    },
                    child: Text(
                      'SAVE',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Text(
                      'Tracking & reminders',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stay consistent with gentle daily prompts',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Row: 5 reminders active today + Pause all button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: colors.textPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${reminders.activeCount} reminders active today',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => cubit.setPaused(!reminders.paused),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.textPrimary,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              reminders.paused ? 'Resume all' : 'Pause all',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // SECTION 1: TODAY TIMELINE
                    Text(
                      'TODAY',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Stack(
                        children: [
                          // Vertical timeline line running through the dots (centered at x = 20)
                          Positioned(
                            left: 4,
                            top: 15,
                            bottom: 15,
                            child: Container(width: 1.5, color: outlineColor),
                          ),
                          Column(
                            children: [
                              _buildTimelineRow(
                                keyName: 'breakfast',
                                time: reminders.times['breakfast'] ?? '08:00',
                                title: 'Breakfast',
                                icon: Icons.breakfast_dining,
                                iconColor: const Color(0xFFE0A890),
                                iconBg: iconCircleBg,
                                colors: colors,
                              ),
                              const SizedBox(height: 20),
                              _buildTimelineRow(
                                keyName: 'lunch',
                                time: reminders.times['lunch'] ?? '12:30',
                                title: 'Lunch',
                                icon: Icons.lunch_dining,
                                iconColor: const Color(0xFF90B888),
                                iconBg: iconCircleBg,
                                colors: colors,
                              ),
                              const SizedBox(height: 20),
                              _buildTimelineRow(
                                keyName: 'dinner',
                                time: reminders.times['dinner'] ?? '19:00',
                                title: 'Dinner',
                                icon: Icons.dinner_dining,
                                iconColor: const Color(0xFFA69ECA),
                                iconBg: iconCircleBg,
                                colors: colors,
                              ),
                              const SizedBox(height: 20),
                              _buildTimelineRow(
                                keyName: 'sleep',
                                time: reminders.times['sleep'] ?? '22:30',
                                title: 'Sleep',
                                icon: Icons.bedtime,
                                iconColor: const Color(0xFF7C99B4),
                                iconBg: iconCircleBg,
                                colors: colors,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 2: TRACKING PREFERENCES
                    Text(
                      'Tracking preferences',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          // Col 1: Photo reminders
                          Expanded(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.photo_camera_outlined,
                                  size: 30,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Photo reminders',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: colors.textPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Col 2: Unfinished meals
                          Expanded(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.no_meals_outlined,
                                  size: 30,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Unfinished meals',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colors.textPrimary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Col 3: Daily summary
                          Expanded(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.bar_chart,
                                  size: 30,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Daily summary',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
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
                    const SizedBox(height: 24),

                    // SECTION 3: DAILY WATER CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DAILY WATER',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${reminders.waterGoalMl}',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ml',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 14,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => _editWaterGoal(
                                  context,
                                  reminders.waterGoalMl,
                                ),
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 4,
                              width: double.infinity,
                              color: isDark
                                  ? const Color(0xFF383838)
                                  : const Color(0xFFE8E8E8),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor:
                                    (consumedWater / reminders.waterGoalMl)
                                        .clamp(0.0, 1.0),
                                child: Container(color: colors.textPrimary),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$consumedWater ml consumed today',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Water reminders'),
                              value: reminders.waterEnabled,
                              onChanged: (value) async {
                                final allowed = await cubit.setWaterEnabled(
                                  value,
                                );
                                if (!allowed && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Notification permission is required for reminders.',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Reminder interval'),
                              subtitle: Text(
                                'Every ${reminders.waterPlan.intervalMinutes} minutes',
                              ),
                              trailing: const Icon(Icons.edit_outlined),
                              onTap: () => _editWaterInterval(
                                context,
                                reminders.waterPlan.intervalMinutes,
                              ),
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Active hours'),
                              subtitle: Text(
                                '${_formatMinutes(reminders.waterPlan.startMinutes)} — ${_formatMinutes(reminders.waterPlan.endMinutes)}',
                              ),
                              trailing: const Icon(Icons.edit_outlined),
                              onTap: () => _editWindow(
                                context,
                                reminders.waterPlan.startMinutes,
                                reminders.waterPlan.endMinutes,
                                water: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // SECTION 4: QUIET HOURS CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QUIET HOURS',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _editWindow(
                              context,
                              _parseMinutes(reminders.quietStart),
                              _parseMinutes(reminders.quietEnd),
                              water: false,
                            ),
                            child: Text(
                              '${reminders.quietStart}—${reminders.quietEnd}',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => cubit.setQuietHours(
                              !reminders.quietHoursEnabled,
                            ),
                            child: Container(
                              width: 52,
                              height: 30,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: colors.textPrimary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: reminders.quietHoursEnabled
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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
                            borderRadius: BorderRadius.circular(16),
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
                  ],
                ),
              ),
            ),

            // Bottom Navigation Bar
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: screenBg,
                border: Border(top: BorderSide(color: outlineColor, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.event_note, 'Today', false, colors),
                  _buildNavItem(Icons.bar_chart, 'Stats', false, colors),
                  _buildNavItem(Icons.search, 'Explore', false, colors),
                  _buildNavItem(Icons.person, 'Profile', true, colors),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineRow({
    required String keyName,
    required String time,
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required dynamic colors,
  }) {
    final isChecked = context
        .watch<ReminderSettingsCubit>()
        .state
        .enabled
        .contains(keyName);

    return Row(
      children: [
        // Dot on the vertical line
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: colors.textPrimary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 14),

        // Time
        GestureDetector(
          onTap: () => _editReminderTime(context, keyName, time),
          child: SizedBox(
            width: 52,
            child: Text(
              time,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Colored Icon inside circle
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
          alignment: Alignment.center,
          child: Icon(icon, size: 24, color: iconColor),
        ),
        const SizedBox(width: 14),

        // Title
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),

        // Black circle button with white check
        GestureDetector(
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            final allowed = await context
                .read<ReminderSettingsCubit>()
                .setEnabled(keyName, !isChecked);
            if (!allowed && messenger.mounted) {
              messenger.showSnackBar(
                const SnackBar(
                  content: Text(
                    'Notification permission is required for reminders.',
                  ),
                ),
              );
            }
          },
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked ? colors.textPrimary : Colors.transparent,
              border: isChecked
                  ? null
                  : Border.all(color: colors.textSecondary, width: 1.5),
            ),
            alignment: Alignment.center,
            child: isChecked
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
      ],
    );
  }

  Future<void> _editWaterGoal(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Daily water goal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'ml'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true || !context.mounted) return;
    final value = int.tryParse(controller.text.trim());
    if (value == null || value < 250 || value > 10000) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter 250–10,000 ml.')));
      return;
    }
    await context.read<ReminderSettingsCubit>().setWaterGoal(value);
  }

  String _formatMinutes(int value) =>
      '${(value ~/ 60).toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';

  int _parseMinutes(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  Future<void> _editWindow(
    BuildContext context,
    int start,
    int end, {
    required bool water,
  }) async {
    final from = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      helpText: 'Start time',
    );
    if (from == null || !context.mounted) return;
    final to = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: end ~/ 60, minute: end % 60),
      helpText: 'End time',
    );
    if (to == null || !context.mounted) return;
    final cubit = context.read<ReminderSettingsCubit>();
    final startMinutes = from.hour * 60 + from.minute;
    final endMinutes = to.hour * 60 + to.minute;
    if (water) {
      await cubit.setWaterWindow(startMinutes, endMinutes);
    } else {
      await cubit.setQuietWindow(startMinutes, endMinutes);
    }
  }

  Future<void> _editWaterInterval(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reminder interval (minutes)'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final minutes = int.tryParse(controller.text);
    controller.dispose();
    if (!context.mounted || saved != true) return;
    if (minutes == null || minutes < 1 || minutes > 1440) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter 1–1440 minutes.')));
      return;
    }
    await context.read<ReminderSettingsCubit>().setWaterInterval(minutes);
  }

  Future<void> _editReminderTime(
    BuildContext context,
    String key,
    String current,
  ) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (selected == null || !context.mounted) return;
    final value =
        '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    await context.read<ReminderSettingsCubit>().setTime(key, value);
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive,
    dynamic colors,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
            decoration: BoxDecoration(
              color: colors.textPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 22, color: colors.textPrimary),
          )
        else
          Icon(icon, size: 22, color: colors.textSecondary),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
