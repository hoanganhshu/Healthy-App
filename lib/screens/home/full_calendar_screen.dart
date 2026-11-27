import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_typography.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/domain/daily_goal_resolver.dart';

class FullCalendarScreen extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onSelected;

  const FullCalendarScreen({
    super.key,
    required this.initialDate,
    required this.onSelected,
  });

  @override
  State<FullCalendarScreen> createState() => _FullCalendarScreenState();
}

class _FullCalendarScreenState extends State<FullCalendarScreen> {
  late DateTime _selected;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _month = DateTime(_selected.year, _selected.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      final now = DateTime.now();
      _selected = DateTime(
        _month.year,
        _month.month,
        _month.year == now.year && _month.month == now.month ? now.day : 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logs = context.watch<HomeCubit>().state.logs;
    final log = logs[DateFormat('yyyy-MM-dd').format(_selected)];
    final profile = context.watch<ProfileCubit>().state;
    final plan = profile.planAt(DateTime.now());
    final now = DateTime.now();
    final isToday =
        DailyGoalResolver.dayKey(_selected) == DailyGoalResolver.dayKey(now);
    final goal = isToday
        ? DailyGoalResolver.resolve(profile, logs, now)
        : (log?.historicalGoalCalories ?? profile.planAt(now).calories);
    final consumed = log?.consumedCalories ?? 0;
    final progress = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    final firstOffset = _month.weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final weeks = ((firstOffset + daysInMonth + 6) ~/ 7);

    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2220) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1C1C);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF4C4546);
    final outlineColor = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFCFC4C5);
    final trackColor = isDark
        ? const Color(0xFF2A2E2C)
        : const Color(0xFFE8E8E8);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: bgColor,
                border: Border(
                  bottom: BorderSide(color: outlineColor, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back, size: 24, color: textPrimary),
                  ),
                  Text(
                    'Lịch Dinh Dưỡng',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month Navigation Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tháng ${_month.month}, ${_month.year}',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            _buildNavCircleBtn(
                              icon: Icons.chevron_left,
                              onTap: () => _changeMonth(-1),
                              outlineColor: outlineColor,
                              textPrimary: textPrimary,
                            ),
                            const SizedBox(width: 8),
                            _buildNavCircleBtn(
                              icon: Icons.chevron_right,
                              onTap: () => _changeMonth(1),
                              outlineColor: outlineColor,
                              textPrimary: textPrimary,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Calendar Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: outlineColor),
                      ),
                      child: Column(
                        children: [
                          // Days of Week Header
                          Row(
                            children:
                                const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']
                                    .map(
                                      (day) => Expanded(
                                        child: Center(
                                          child: Text(
                                            day,
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                          const SizedBox(height: 14),

                          /* Week 1 (Previous month days + 1st)
                          Row(
                            children: [
                              _buildDayCell('26', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('27', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('28', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('29', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('30', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('31', isFaded: true, textSecondary: textSecondary),
                              _buildDayCell('1', dots: 1, textPrimary: textPrimary, textSecondary: textSecondary),
                            ],
                          ), */
                          for (var week = 0; week < weeks; week++) ...[
                            Row(
                              children: List.generate(7, (column) {
                                final day = week * 7 + column - firstOffset + 1;
                                if (day < 1 || day > daysInMonth) {
                                  return const Expanded(
                                    child: SizedBox(height: 40),
                                  );
                                }
                                final date = DateTime(
                                  _month.year,
                                  _month.month,
                                  day,
                                );
                                final dayLog =
                                    logs[DateFormat('yyyy-MM-dd').format(date)];
                                final dots =
                                    (dayLog?.meals.isNotEmpty == true ? 1 : 0) +
                                    ((dayLog?.burnedCalories ?? 0) > 0 ? 1 : 0);
                                return _buildDayCell(
                                  '$day',
                                  dots: dots,
                                  isSelected:
                                      _selected.year == date.year &&
                                      _selected.month == date.month &&
                                      _selected.day == day,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                  isDark: isDark,
                                  onTap: () => setState(() => _selected = date),
                                );
                              }),
                            ),
                            if (week < weeks - 1) const SizedBox(height: 12),
                          ],
                          /* Week 2
                          Row(
                            children: [
                              _buildDayCell(
                                '2',
                                dots: 2,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '3',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '4',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '5',
                                dots: 2,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '6',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '7',
                                dots: 0,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '8',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Week 3
                          Row(
                            children: [
                              _buildDayCell(
                                '9',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '10',
                                dots: 2,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '11',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '12',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '13',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '14',
                                dots: 0,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '15',
                                dots: 2,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Week 4
                          Row(
                            children: [
                              _buildDayCell(
                                '16',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '17',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '18',
                                dots: 2,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '19',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '20',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '21',
                                dots: 1,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                              _buildDayCell(
                                '22',
                                dots: 0,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Week 5 (Active Highlighted Week)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: activeWeekBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                _buildDayCell(
                                  '23',
                                  dots: 2,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                                _buildDayCell(
                                  '24',
                                  dots: 2,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                                _buildDayCell(
                                  '25',
                                  dots: 1,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                                _buildDayCell(
                                  '26',
                                  dots: 2,
                                  isSelected: true,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                  isDark: isDark,
                                ),
                                _buildDayCell(
                                  '27',
                                  dots: 1,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                                _buildDayCell(
                                  '28',
                                  dots: 1,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                                _buildDayCell(
                                  '29',
                                  dots: 1,
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                ),
                              ],
                            ),
                          ), */
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Main Calories Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: outlineColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CALORIES',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                  color: textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    NumberFormat.decimalPattern().format(
                                      consumed,
                                    ),
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 42,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'kcal',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Còn lại ${(goal - consumed).clamp(0, goal)} kcal',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w400,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                          // Progress Ring
                          SizedBox(
                            width: 86,
                            height: 86,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(86, 86),
                                  painter: _CalendarRingPainter(
                                    progress: progress,
                                    trackColor: trackColor,
                                    fillColor: isDark
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                                Text(
                                  '${(progress * 100).toInt()}%',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Metrics Grid (2x2)
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            icon: Icons.science_outlined,
                            label: 'Protein',
                            value: '${log?.consumedProtein ?? 0}',
                            unit: 'g',
                            progress: plan.protein > 0
                                ? (log?.consumedProtein ?? 0) / plan.protein
                                : 0,
                            progressColor: isDark ? Colors.white : Colors.black,
                            cardBg: cardBg,
                            outlineColor: outlineColor,
                            trackColor: trackColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildMetricCard(
                            icon: Icons.directions_run,
                            label: 'Hoạt động',
                            value: '${log?.burnedCalories ?? 0}',
                            unit: 'kcal',
                            progress: (log?.burnedCalories ?? 0) / 400,
                            progressColor: textSecondary,
                            cardBg: cardBg,
                            outlineColor: outlineColor,
                            trackColor: trackColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            icon: Icons.water_drop_outlined,
                            label: 'Nước',
                            value: ((log?.currentWaterMl ?? 0) / 1000)
                                .toStringAsFixed(1),
                            unit: 'L',
                            progress:
                                (log?.currentWaterMl ?? 0) /
                                (log?.goalWaterMl ?? 2000),
                            progressColor: const Color(0xFF7E7576),
                            cardBg: cardBg,
                            outlineColor: outlineColor,
                            trackColor: trackColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Container(
                            height: 122,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: outlineColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.bedtime_outlined,
                                      size: 18,
                                      color: textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Giấc ngủ',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  (log?.currentSleepMinutes ?? 0) > 0
                                      ? '${((log?.currentSleepMinutes ?? 0) / 60).toStringAsFixed(1)} h'
                                      : 'Không có dữ liệu',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('EEEE, MMM d').format(_selected),
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          '${log?.meals.length ?? 0} ${(log?.meals.length ?? 0) == 1 ? 'entry' : 'entries'}',
                          style: TextStyle(color: textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (log == null || log.meals.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No meals logged on this date',
                          style: TextStyle(color: textSecondary),
                        ),
                      )
                    else
                      for (final meal
                          in [...log.meals]..sort(
                            (a, b) => (a.timestamp ?? DateTime(1970)).compareTo(
                              b.timestamp ?? DateTime(1970),
                            ),
                          ))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            meal.name,
                            style: TextStyle(color: textPrimary),
                          ),
                          subtitle: Text(
                            '${meal.type.name} · ${meal.portion ?? '1 serving'}',
                            style: TextStyle(color: textSecondary),
                          ),
                          trailing: Text(
                            '${meal.calories} kcal',
                            style: TextStyle(color: textPrimary),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required Color outlineColor,
    required Color textPrimary,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: outlineColor),
        ),
        child: Icon(icon, size: 20, color: textPrimary),
      ),
    );
  }

  Widget _buildDayCell(
    String day, {
    int dots = 0,
    bool isFaded = false,
    bool isSelected = false,
    Color textPrimary = Colors.black,
    Color textSecondary = Colors.grey,
    bool isDark = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? Colors.white : Colors.black,
                ),
                alignment: Alignment.center,
                child: Text(
                  day,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
              )
            else
              Container(
                height: 32,
                alignment: Alignment.center,
                child: Text(
                  day,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: isFaded
                        ? textSecondary.withValues(alpha: 0.4)
                        : textPrimary,
                  ),
                ),
              ),
            const SizedBox(height: 3),
            if (dots > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  if (dots > 1) ...[
                    const SizedBox(width: 2.5),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ],
              )
            else
              const SizedBox(height: 5),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required double progress,
    required Color progressColor,
    required Color cardBg,
    required Color outlineColor,
    required Color trackColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Container(
      height: 122,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: outlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: textPrimary),
              const SizedBox(width: 6),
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
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;

  _CalendarRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 8) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = fillColor
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CalendarRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.fillColor != fillColor;
}
