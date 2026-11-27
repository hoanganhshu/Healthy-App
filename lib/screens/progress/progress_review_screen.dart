import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../coach/chat_screen.dart';

class ProgressReviewScreen extends StatefulWidget {
  const ProgressReviewScreen({super.key});

  @override
  State<ProgressReviewScreen> createState() => _ProgressReviewScreenState();
}

class _ProgressReviewScreenState extends State<ProgressReviewScreen> {
  int _selectedPeriod = 0; // 0: 7 days, 1: 30 days, 2: 90 days

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF141515) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2020) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1C1C);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF4C4546);
    final borderColor = isDark
        ? const Color(0xFF2C2E2E)
        : const Color(0xFFE2E2E2);
    final days = const [7, 30, 90][_selectedPeriod];
    final profile = context.watch<ProfileCubit>().state;
    final logs = context
        .watch<HomeCubit>()
        .state
        .logs
        .values
        .where(
          (log) => !log.date.isBefore(
            DateTime.now().subtract(Duration(days: days - 1)),
          ),
        )
        .toList();
    final divisor = logs.isEmpty ? 1 : logs.length;
    final plan = profile.planAt(DateTime.now());
    final calorieGoal = profile.calorieGoalAt(DateTime.now());
    final proteinGoal = profile.proteinOverride ?? plan.protein;
    final averageCalories =
        logs.fold<int>(0, (sum, log) => sum + log.consumedCalories) ~/ divisor;
    final averageProtein =
        logs.fold<int>(0, (sum, log) => sum + log.consumedProtein) / divisor;
    final averageActive =
        logs.fold<int>(0, (sum, log) => sum + log.burnedCalories) ~/ divisor;
    final averageWaterMl =
        logs.fold<int>(0, (sum, log) => sum + log.currentWaterMl) ~/ divisor;
    final averageSleepMinutes =
        logs.fold<int>(0, (sum, log) => sum + log.currentSleepMinutes) ~/
        divisor;
    final activityDays = logs.where((log) => log.burnedCalories > 0).length;
    final weights =
        profile.weightEntries
            .where(
              (entry) => !entry.time.isBefore(
                DateTime.now().subtract(Duration(days: days - 1)),
              ),
            )
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));
    final currentWeight = weights.isEmpty ? profile.weightKg : weights.last.kg;
    final weightChange = weights.length < 2
        ? 0.0
        : currentWeight - weights.first.kg;
    final calorieProgress = calorieGoal == 0
        ? 0.0
        : (averageCalories / calorieGoal).clamp(0.0, 1.0);
    final proteinProgress = proteinGoal == 0
        ? 0.0
        : (averageProtein / proteinGoal).clamp(0.0, 1.0);
    final activeProgress = profile.activeCaloriesGoal == 0
        ? 0.0
        : (averageActive / profile.activeCaloriesGoal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top App Bar
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: Icon(
                        Icons.arrow_back,
                        color: textPrimary,
                        size: 24,
                      ),
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                    Text(
                      'Progress Review',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: Icon(Icons.ios_share, color: textPrimary, size: 24),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // Body Content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Text(
                      'Your progress',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'A simple review of your recent habits',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Period Selector
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF222424)
                            : const Color(0xFFEEEEEE),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          _buildPeriodPill(0, '7 days', isDark),
                          _buildPeriodPill(1, '30 days', isDark),
                          _buildPeriodPill(2, '90 days', isDark),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Coach Summary Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E2020)
                            : const Color(0xFFF4F3F3),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1A1C1C),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'COACH SUMMARY',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.2,
                                        color: textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          height: 1.45,
                                          color: textPrimary,
                                        ),
                                        children: const [
                                          TextSpan(
                                            text: 'Your calorie consistency improved this week. ',
                                          ),
                                          TextSpan(
                                            text: 'Protein',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' is still slightly below target, while ',
                                          ),
                                          TextSpan(
                                            text: 'activity',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' is trending upward.',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ChatScreen(
                                  showBackButton: true,
                                  initialPrompt: 'Review my recent progress and explain the best next action.',
                                ),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textPrimary,
                              side: BorderSide(color: textPrimary, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                            child: const Text(
                              'Ask about this',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Nutrition & Movement Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Nutrition & movement',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Last $days days',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Nutrition & Movement Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Weight Trend Header
                          Text(
                            'Weight trend',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                currentWeight.toStringAsFixed(1),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                  letterSpacing: -1.0,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'kg',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${weightChange >= 0 ? '+' : ''}${weightChange.toStringAsFixed(1)} kg',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Chart Area
                          SizedBox(
                            height: 110,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _WeightChartPainter(
                                textSecondary: textSecondary,
                                isDark: isDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // X Axis Labels
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                .map(
                                  (day) => Expanded(
                                    child: Center(
                                      child: Text(
                                        day,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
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
                          const SizedBox(height: 18),
                          Divider(color: borderColor, height: 1),
                          const SizedBox(height: 16),

                          // Metrics Grid (3 columns)
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'Average calories',
                                  value: '$averageCalories',
                                  unit: 'kcal',
                                  progress: calorieProgress,
                                  barColor: const Color(0xFF22C55E),
                                  footnote:
                                      '${(calorieProgress * 100).round()}% of goal',
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                  isDark: isDark,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 64,
                                color: borderColor,
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'Protein completion',
                                  value: '${(proteinProgress * 100).round()}',
                                  unit: '%',
                                  progress: proteinProgress,
                                  barColor: const Color(0xFF3B82F6),
                                  footnote:
                                      '${(proteinProgress * 100).round()}% of goal',
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                  isDark: isDark,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 64,
                                color: borderColor,
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'Active calories',
                                  value: '$averageActive',
                                  unit: 'kcal/d',
                                  progress: activeProgress,
                                  barColor: const Color(0xFFF97316),
                                  footnote:
                                      '${(activeProgress * 100).round()}% of goal',
                                  textPrimary: textPrimary,
                                  textSecondary: textSecondary,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Wellness Section
                    Text(
                      'Wellness',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildWellnessCol(
                              icon: Icons.water_drop,
                              value: (averageWaterMl / 1000).toStringAsFixed(1),
                              unit: 'L',
                              label: 'Water / day',
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                          Container(width: 1, height: 70, color: borderColor),
                          Expanded(
                            child: _buildWellnessCol(
                              icon: Icons.bedtime,
                              value:
                                  '${averageSleepMinutes ~/ 60}h ${averageSleepMinutes % 60}m',
                              unit: '',
                              label: 'Sleep average',
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                          Container(width: 1, height: 70, color: borderColor),
                          Expanded(
                            child: _buildWellnessCol(
                              icon: Icons.directions_walk,
                              value: '$activityDays',
                              unit: '/ $days',
                              label: 'Activity days',
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Next Focus Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF222424) : Colors.black,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NEXT FOCUS',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Add one protein-focused meal on training days.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ChatScreen(
                                  showBackButton: true,
                                  initialPrompt: 'Give me practical nutrition recommendations for my progress.',
                                ),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                            child: const Text(
                              'See recommendations',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodPill(int index, String label, bool isDark) {
    final isSelected = _selectedPeriod == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.white : Colors.black)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(9999),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? (isDark ? Colors.black : Colors.white)
                  : (isDark
                        ? const Color(0xFFAAAAAA)
                        : const Color(0xFF6E7772)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required String unit,
    required double progress,
    required Color barColor,
    required String footnote,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Container(
              height: 5,
              width: double.infinity,
              color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFEEEEEE),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(color: barColor),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            footnote,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessCol({
    required IconData icon,
    required String value,
    required String unit,
    required String label,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Column(
      children: [
        Icon(icon, size: 28, color: textPrimary),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
      ],
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final Color textSecondary;
  final bool isDark;

  _WeightChartPainter({required this.textSecondary, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // 3 dashed grid lines with labels 73.0, 72.5, 72.0
    final linePaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.15)
          : const Color(0xFFDADFD7)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final labels = ['73.0', '72.5', '72.0'];
    final yRatios = [0.15, 0.50, 0.85];

    for (int i = 0; i < 3; i++) {
      final y = size.height * yRatios[i];
      // Dashed line from x=32 to size.width
      double startX = 32;
      while (startX < size.width) {
        canvas.drawLine(Offset(startX, y), Offset(startX + 4, y), linePaint);
        startX += 8;
      }

      // Label text
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            color: textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(0, y - textPainter.height / 2));
    }

    // Polyline points in viewBox (0,0, 100, 100)
    // Points: 10,20 25,25 40,30 55,35 70,40 85,42 100,45
    final chartLeft = 32.0;
    final chartWidth = size.width - chartLeft;
    final svgPoints = [
      const Offset(0.05, 0.20),
      const Offset(0.20, 0.25),
      const Offset(0.36, 0.30),
      const Offset(0.52, 0.35),
      const Offset(0.68, 0.40),
      const Offset(0.84, 0.42),
      const Offset(1.00, 0.45),
    ];

    final screenPoints = svgPoints.map((pt) {
      return Offset(chartLeft + pt.dx * chartWidth, pt.dy * size.height);
    }).toList();

    const lineColor = Color(0xFF3B82F6);

    final pathPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(screenPoints.first.dx, screenPoints.first.dy);
    for (int i = 1; i < screenPoints.length; i++) {
      path.lineTo(screenPoints[i].dx, screenPoints[i].dy);
    }
    canvas.drawPath(path, pathPaint);

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (final pt in screenPoints) {
      canvas.drawCircle(pt, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SparkleIcon extends StatelessWidget {
  final double size;
  final Color color;

  const SparkleIcon({super.key, this.size = 20, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _SparkleIconPainter(color: color),
    );
  }
}

class _SparkleIconPainter extends CustomPainter {
  final Color color;
  _SparkleIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Main 4-pointed sparkle
    final cx = size.width * 0.45;
    final cy = size.height * 0.55;
    final r = size.width * 0.40;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r)
      ..close();
    canvas.drawPath(path, paint);

    // Top-right small sparkle
    final s1Cx = size.width * 0.78;
    final s1Cy = size.height * 0.25;
    final s1R = size.width * 0.20;

    final path1 = Path()
      ..moveTo(s1Cx, s1Cy - s1R)
      ..quadraticBezierTo(s1Cx, s1Cy, s1Cx + s1R, s1Cy)
      ..quadraticBezierTo(s1Cx, s1Cy, s1Cx, s1Cy + s1R)
      ..quadraticBezierTo(s1Cx, s1Cy, s1Cx - s1R, s1Cy)
      ..quadraticBezierTo(s1Cx, s1Cy, s1Cx, s1Cy - s1R)
      ..close();
    canvas.drawPath(path1, paint);

    // Bottom-left tiny sparkle
    final s2Cx = size.width * 0.20;
    final s2Cy = size.height * 0.85;
    final s2R = size.width * 0.12;

    final path2 = Path()
      ..moveTo(s2Cx, s2Cy - s2R)
      ..quadraticBezierTo(s2Cx, s2Cy, s2Cx + s2R, s2Cy)
      ..quadraticBezierTo(s2Cx, s2Cy, s2Cx, s2Cy + s2R)
      ..quadraticBezierTo(s2Cx, s2Cy, s2Cx - s2R, s2Cy)
      ..quadraticBezierTo(s2Cx, s2Cy, s2Cx, s2Cy - s2R)
      ..close();
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
