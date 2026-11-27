import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../features/profile/domain/weight_entry.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../coach/chat_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _selectedSegment = 1; // 0: 7 days, 1: 30 days, 2: 90 days

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    final now = DateTime.now();
    final dayCount = const [7, 30, 90][_selectedSegment];
    final rangeStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: dayCount - 1));
    final entries =
        profile.weightEntries
            .where(
              (entry) =>
                  !entry.time.isBefore(rangeStart) && !entry.time.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));
    final displayKg = entries.isEmpty ? profile.weightKg : entries.last.kg;
    final unit = profile.units == 'Imperial' ? 'lb' : 'kg';
    final displayWeight = profile.units == 'Imperial'
        ? displayKg * 2.2046226218
        : displayKg;
    final first = entries.isEmpty ? null : entries.first;
    final last = entries.isEmpty ? null : entries.last;
    final difference = first == null || last == null
        ? null
        : last.kg - first.kg;
    final home = context.watch<HomeCubit>().state;
    final logs = home.logs.values
        .where(
          (log) => !log.date.isBefore(rangeStart) && !log.date.isAfter(now),
        )
        .toList();
    final mealLogs = logs.where((log) => log.meals.isNotEmpty).toList();
    final mealDays = mealLogs.length;
    final calorieAverage = mealDays == 0
        ? 0
        : (mealLogs.fold<int>(0, (sum, log) => sum + log.consumedCalories) /
                  mealDays)
              .round();
    final proteinAverage = mealDays == 0
        ? 0
        : (mealLogs.fold<int>(0, (sum, log) => sum + log.consumedProtein) /
                  mealDays)
              .round();
    final plan = profile.planAt(now);
    final calorieGoal = profile.calorieGoalAt(now);
    final proteinGoal = profile.proteinOverride ?? plan.protein;
    final waterAverage =
        logs.fold<int>(0, (sum, log) => sum + log.currentWaterMl) / dayCount;
    final waterGoal = logs.isEmpty ? 0 : logs.first.goalWaterMl;
    final activeCalories = logs.fold<int>(
      0,
      (sum, log) => sum + log.burnedCalories,
    );
    final activeDays = logs.where((log) => log.burnedCalories > 0).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9F9F9);
    final textPrimary = isDark ? Colors.white : const Color(0xFF17201D);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF6B7280);
    final dividerColor = isDark
        ? const Color(0xFF2E2E2E)
        : const Color(0xFFE5E7EB);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Top Navigation Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${DateFormat.MMMd().format(rangeStart)}–${DateFormat.MMMd().format(now)}',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Header Section
              Text(
                'Your progress',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Small changes, consistent results',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 18),

              // Timeframe Selector
              Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    _buildTimeframeBtn(0, '7 days', isDark, textSecondary),
                    _buildTimeframeBtn(1, '30 days', isDark, textSecondary),
                    _buildTimeframeBtn(2, '90 days', isDark, textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Weight Trend Card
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'WEIGHT TREND',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _showLogWeight(context, profile.units),
                          child: const Text('Log weight'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          displayWeight.toStringAsFixed(1),
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          unit,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      difference == null
                          ? 'Log weight to see your trend'
                          : '${difference >= 0 ? '+' : '−'}${(profile.units == 'Imperial' ? difference.abs() * 2.2046226218 : difference.abs()).toStringAsFixed(1)} $unit in the last $dayCount days',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Line Chart
                    SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _WeightTrendPainter(
                          lineColor: isDark
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                          dotColor: isDark ? Colors.white : Colors.black,
                          entries: entries,
                          rangeStart: rangeStart,
                          rangeEnd: now,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: dividerColor.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            first == null
                                ? 'No entries yet'
                                : '${_weightText(first.kg, profile.units)}  •  ${DateFormat.MMMd().format(first.time)}',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: textSecondary,
                            ),
                          ),
                          Text(
                            last == null
                                ? 'Add your first weight'
                                : '${_weightText(last.kg, profile.units)}  •  ${DateFormat.MMMd().format(last.time)}',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Nutrition consistency Section
              Text(
                'Nutrition consistency',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    _buildConsistencyRow(
                      iconName: 'ic_stitch_flame',
                      label: 'Calories',
                      ratioText: '$calorieAverage / $calorieGoal kcal',
                      percentText: '${_percent(calorieAverage, calorieGoal)}%',
                      fillPercent: _ratio(calorieAverage, calorieGoal),
                      fillColor: const Color(0xFFBBF7D0),
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 18),
                    _buildConsistencyRow(
                      iconName: 'ic_meat_drumstick',
                      label: 'Protein',
                      ratioText: '$proteinAverage / $proteinGoal g',
                      percentText: '${_percent(proteinAverage, proteinGoal)}%',
                      fillPercent: _ratio(proteinAverage, proteinGoal),
                      fillColor: const Color(0xFFBBF7D0),
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 18),
                    _buildConsistencyRow(
                      iconName: 'ic_water_cup_stitch',
                      label: 'Water',
                      ratioText:
                          '${(waterAverage / 1000).toStringAsFixed(1)} / ${(waterGoal / 1000).toStringAsFixed(1)} L',
                      percentText: '${_percent(waterAverage, waterGoal)}%',
                      fillPercent: _ratio(waterAverage, waterGoal),
                      fillColor: const Color(0xFF99F6E4),
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Activity Section
              Text(
                'Activity',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildActivityCard(
                      title: 'Active calories',
                      value: '${(activeCalories / dayCount).round()}',
                      subGoal: 'kcal / day',
                      percent: 'No goal',
                      progress: 0,
                      fillColor: const Color(0xFFFFEDD5),
                      caption: 'Health Connect',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildActivityCard(
                      title: 'Active days',
                      value: '$activeDays',
                      subGoal: '/ $dayCount',
                      percent: '${(activeDays * 100 / dayCount).round()}%',
                      progress: activeDays / dayCount,
                      fillColor: const Color(0xFFDBEAFE),
                      caption: 'Logged activity',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStepsCard(
                      title: 'Average steps',
                      value: '7,840',
                      caption: 'Health Connect',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Coach Insight Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppIcon(
                      'ic_stitch_sparkles',
                      size: 24,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'COACH INSIGHT',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _insight(
                              calorieAverage,
                              calorieGoal,
                              proteinAverage,
                              proteinGoal,
                              activeDays,
                              dayCount,
                            ),
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 12.5,
                              height: 1.35,
                              fontWeight: FontWeight.w400,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            showBackButton: true,
                            initialPrompt:
                                'Review my progress for the last $dayCount days and tell me what to improve.',
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2A2A2A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF3E3E3E)
                                : const Color(0xFFD1D5DB),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Ask AI Coach',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Milestones Section
              Text(
                'Milestones',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildMilestoneCard(
                      iconName: 'ic_stitch_calendar_check',
                      title: '7-day logging\nstreak',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    _buildMilestoneCard(
                      iconName: 'ic_balance_scales',
                      title: 'First 2 kg\nlost',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    _buildMilestoneCard(
                      iconName: 'ic_stitch_cloud',
                      title: 'Protein goal\nreached',
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(isDark, textPrimary, textSecondary),
    );
  }

  Widget _buildTimeframeBtn(
    int index,
    String label,
    bool isDark,
    Color textSecondary,
  ) {
    final isSelected = _selectedSegment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSegment = index),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.white : Colors.black)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? (isDark ? Colors.black : Colors.white)
                  : textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  String _weightText(double kg, String units) {
    final value = units == 'Imperial' ? kg * 2.2046226218 : kg;
    return '${value.toStringAsFixed(1)} ${units == 'Imperial' ? 'lb' : 'kg'}';
  }

  double _ratio(num value, num goal) =>
      goal <= 0 ? 0 : (value / goal).clamp(0, 1).toDouble();

  int _percent(num value, num goal) =>
      goal <= 0 ? 0 : (value * 100 / goal).round();

  String _insight(
    int calories,
    int calorieGoal,
    int protein,
    int proteinGoal,
    int activeDays,
    int days,
  ) {
    if (calories == 0 && protein == 0) {
      return 'Log meals consistently to unlock a useful progress insight.';
    }
    if (_percent(protein, proteinGoal) < 80) {
      return 'Your calorie tracking is active, but protein consistency is the next opportunity.';
    }
    if (activeDays < (days / 2).ceil()) {
      return 'You are logging nutrition; add more active days to strengthen the trend.';
    }
    if (_percent(calories, calorieGoal) > 110) {
      return 'Average calories are above your target for this period.';
    }
    return 'Your nutrition and activity are moving consistently toward your goals.';
  }

  Future<void> _showLogWeight(BuildContext context, String units) async {
    final controller = TextEditingController();
    var date = DateTime.now();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Log weight'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Weight (${units == 'Imperial' ? 'lb' : 'kg'})',
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  final chosen = await showDatePicker(
                    context: dialogContext,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (chosen != null) setDialogState(() => date = chosen);
                },
                child: Text(DateFormat.yMMMd().format(date)),
              ),
            ],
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
      ),
    );
    if (saved != true || !context.mounted) return;
    final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
    final kg = value == null
        ? null
        : (units == 'Imperial' ? value / 2.2046226218 : value);
    if (kg == null || kg < 25 || kg > 350) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a weight between 25 and 350 kg.')),
      );
      return;
    }
    await context.read<ProfileCubit>().logWeight(date, kg);
  }

  Widget _buildConsistencyRow({
    required String iconName,
    required String label,
    required String ratioText,
    required String percentText,
    required double fillPercent,
    required Color fillColor,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppIcon(iconName, size: 20, color: textSecondary),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  ratioText,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  percentText,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E5E5),
            borderRadius: BorderRadius.circular(9999),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: fillPercent.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard({
    required String title,
    required String value,
    required String subGoal,
    required String percent,
    required double progress,
    required Color fillColor,
    required String caption,
    required Color cardBg,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                subGoal,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 10,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E5E5),
              borderRadius: BorderRadius.circular(9999),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            percent,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 9.5,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsCard({
    required String title,
    required String value,
    required String caption,
    required Color cardBg,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // 7 mini vertical bars
          SizedBox(
            height: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _miniBar(11, false),
                _miniBar(16, false),
                _miniBar(22, true),
                _miniBar(15, false),
                _miniBar(18, false),
                _miniBar(8, true),
                _miniBar(11, false),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 9.5,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniBar(double height, bool isDarker) {
    return Container(
      width: 5,
      height: height,
      decoration: BoxDecoration(
        color: isDarker ? const Color(0xFFBBF7D0) : const Color(0xFFDCFCE7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
      ),
    );
  }

  Widget _buildMilestoneCard({
    required String iconName,
    required String title,
    required Color cardBg,
    required Color textPrimary,
    required bool isDark,
  }) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark
                    ? const Color(0xFF3E3E3E)
                    : const Color(0xFFD1D5DB),
                width: 1,
              ),
            ),
            child: Center(
              child: AppIcon(
                iconName,
                size: 22,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.25,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(bool isDark, Color textPrimary, Color textSecondary) {
    final navBg = isDark ? const Color(0xFF161616) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF262626)
        : const Color(0xFFF3F4F6);
    final unselectedColor = isDark
        ? const Color(0xFF757575)
        : const Color(0xFF9CA3AF);

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: navBg,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _navItem(
            Icons.home_outlined,
            'Home',
            false,
            textPrimary,
            unselectedColor,
          ),
          _navItem(
            Icons.menu_book_outlined,
            'Diary',
            false,
            textPrimary,
            unselectedColor,
          ),
          _navItem(
            Icons.bar_chart,
            'Progress',
            true,
            textPrimary,
            unselectedColor,
          ),
          _navItem(
            Icons.person_outline,
            'Profile',
            false,
            textPrimary,
            unselectedColor,
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool isActive,
    Color activeColor,
    Color inactiveColor,
  ) {
    return SizedBox(
      width: 56,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (isActive)
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isActive ? activeColor : inactiveColor,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  final Color lineColor;
  final Color dotColor;
  final List<WeightEntry> entries;
  final DateTime rangeStart;
  final DateTime rangeEnd;

  _WeightTrendPainter({
    required this.lineColor,
    required this.dotColor,
    required this.entries,
    required this.rangeStart,
    required this.rangeEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    if (entries.isEmpty) return;
    final values = entries.map((entry) => entry.kg).toList();
    var min = values.reduce((a, b) => a < b ? a : b);
    var max = values.reduce((a, b) => a > b ? a : b);
    final padding = max == min ? 1.0 : (max - min) * .15;
    min -= padding;
    max += padding;
    final span = rangeEnd
        .difference(rangeStart)
        .inMilliseconds
        .clamp(1, 1 << 62);
    final points = entries.map((entry) {
      final x =
          entry.time.difference(rangeStart).inMilliseconds.clamp(0, span) /
          span;
      final y = 1 - ((entry.kg - min) / (max - min));
      return Offset(x * size.width, y * size.height);
    }).toList();
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    canvas.drawPath(path, linePaint);

    for (final p in points) {
      canvas.drawCircle(p, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.dotColor != dotColor ||
      oldDelegate.entries != entries ||
      oldDelegate.rangeStart != rangeStart ||
      oldDelegate.rangeEnd != rangeEnd;
}
