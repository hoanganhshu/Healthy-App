import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/daily_log.dart';

class TodayProgressCard extends StatefulWidget {
  final DailyLog log;
  final VoidCallback? onMealsTap;
  final VoidCallback? onMovementTap;
  final VoidCallback? onWaterTap;
  final VoidCallback? onSleepTap;

  const TodayProgressCard({
    super.key,
    required this.log,
    this.onMealsTap,
    this.onMovementTap,
    this.onWaterTap,
    this.onSleepTap,
  });

  @override
  State<TodayProgressCard> createState() => _TodayProgressCardState();
}

class _TodayProgressCardState extends State<TodayProgressCard>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  final PageController _pageController = PageController();
  late AnimationController _animController;
  late Animation<double> _curvedAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _curvedAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _curvedAnimation,
      builder: (context, _) {
        return Column(
          children: [
            SizedBox(
              height: 290,
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  _buildTodayPage(colors, isDark),
                  _buildNutritionPage(colors, isDark),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Dots Indicator (Pill 20x6 when active, circle 6x6 when inactive)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOutCubic,
                  width: _currentPage == 0 ? 20.0 : 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _currentPage == 0
                        ? (isDark
                              ? const Color(0xFF78C98A)
                              : const Color(0xFF3F8A63))
                        : (isDark
                              ? const Color(0xFF383838)
                              : const Color(0xFFDADFD7)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOutCubic,
                  width: _currentPage == 1 ? 20.0 : 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _currentPage == 1
                        ? (isDark
                              ? const Color(0xFF78C98A)
                              : const Color(0xFF3F8A63))
                        : (isDark
                              ? const Color(0xFF383838)
                              : const Color(0xFFDADFD7)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTodayPage(dynamic colors, bool isDark) {
    final log = widget.log;
    final animVal = _curvedAnimation.value;
    final targetPercent = (log.progressRatio * 100).toInt();
    final currentPercent = (targetPercent * animVal).round();
    final animCaloriePercent = (log.progressRatio * animVal).clamp(0.0, 1.0);
    final animActivePercent = ((log.burnedCalories / 300.0) * animVal).clamp(
      0.0,
      1.0,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Calories & Active + Circular Progress
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calories to eat',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${log.consumedCalories} / ${log.goalCalories} kcal',
                      style: AppTypography.bodyBold.copyWith(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearPercentIndicator(
                        padding: EdgeInsets.zero,
                        lineHeight: 9,
                        percent: animCaloriePercent,
                        linearGradient: const LinearGradient(
                          colors: [Color(0xFF2E9B62), Color(0xFF8BD48D)],
                        ),
                        backgroundColor: isDark
                            ? const Color(0xFF2A2A2A)
                            : const Color(0xFFE7EFE9),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Active calories',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.burnedCalories > 0
                          ? '${log.burnedCalories} / 182 kcal'
                          : '00',
                      style: AppTypography.bodyBold.copyWith(
                        color: colors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearPercentIndicator(
                        padding: EdgeInsets.zero,
                        lineHeight: 9,
                        percent: animActivePercent,
                        linearGradient: const LinearGradient(
                          colors: [Color(0xFF7650B8), Color(0xFFB89BE6)],
                        ),
                        backgroundColor: isDark
                            ? const Color(0xFF2A2A2A)
                            : const Color(0xFFEEEAF7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              CircularPercentIndicator(
                radius: 41,
                lineWidth: 6,
                percent: animCaloriePercent,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$currentPercent%',
                      style: AppTypography.sectionHeader.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'Complete',
                      style: AppTypography.caption.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 10.5,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                progressColor: const Color(0xFF3F9B58),
                backgroundColor: isDark
                    ? const Color(0xFF282828)
                    : const Color(0xFFE8EFE9),
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Subheader: "Today at a glance" (matching final_home.png & dark_home.png)
          Text(
            'Today at a glance',
            style: AppTypography.sectionHeader.copyWith(
              color: colors.textPrimary,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),

          // 4 Action Tiles
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  imageAsset: 'assets/images/meals.webp',
                  label: 'Meals',
                  value: log.meals.isNotEmpty
                      ? '${log.meals.length} meals'
                      : '00',
                  onTap: widget.onMealsTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickTile(
                  imageAsset: 'assets/images/van_dong.webp',
                  label: 'Movement',
                  value: log.burnedCalories > 0
                      ? '${log.burnedCalories} kcal'
                      : '00',
                  onTap: widget.onMovementTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickTile(
                  imageAsset: 'assets/images/water.webp',
                  label: 'Water',
                  value: log.currentWaterMl > 0
                      ? '${log.currentWaterMl} ml'
                      : '00',
                  onTap: widget.onWaterTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickTile(
                  imageAsset: 'assets/images/sleeps.webp',
                  label: 'Sleep',
                  value: log.currentSleepMinutes > 0
                      ? log.sleepDurationText
                      : '00',
                  onTap: widget.onSleepTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionPage(dynamic colors, bool isDark) {
    final log = widget.log;
    final animVal = _curvedAnimation.value;
    final remainingCalories = (log.goalCalories - log.consumedCalories).clamp(
      0,
      9999,
    );
    final protein = (log.consumedProtein * animVal).round();
    final carbs = (log.consumedCarbs * animVal).round();
    final fats = (log.consumedFats * animVal).round();

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          // Calories Left Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF26322A) : const Color(0xFFE8F2EC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CALORIES LEFT',
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$remainingCalories kcal',
                        style: AppTypography.titleLarge.copyWith(
                          color: colors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Image.asset(
                  'assets/images/fire.webp',
                  width: 58,
                  height: 58,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3 Macro Cards
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _MacroTile(
                    label: 'Protein goal',
                    value: '${protein}g',
                    imageAsset: 'assets/images/protein.webp',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MacroTile(
                    label: 'Carbs goal',
                    value: '${carbs}g',
                    imageAsset: 'assets/images/carbs.webp',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MacroTile(
                    label: 'Fats goal',
                    value: '${fats}g',
                    imageAsset: 'assets/images/fats.webp',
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

class _QuickTile extends StatelessWidget {
  final String imageAsset;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _QuickTile({
    required this.imageAsset,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
          decoration: isDark
              ? BoxDecoration(
                  color: const Color(0xFF252927),
                  borderRadius: BorderRadius.circular(16),
                )
              : null, // Transparent in Light mode, matching final_home.png!
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                imageAsset,
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: colors.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontSize: 9.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;
  final String imageAsset;

  const _MacroTile({
    required this.label,
    required this.value,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252927) : const Color(0xFFF7F7F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTypography.bodyBold.copyWith(
              color: colors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Image.asset(imageAsset, width: 40, height: 40, fit: BoxFit.contain),
        ],
      ),
    );
  }
}
