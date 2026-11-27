import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/domain/daily_goal_resolver.dart';
import '../../models/meal_item.dart';
import 'camera_screen.dart';

class TodayMealsScreen extends StatelessWidget {
  final ui.Image? oatmealImage;
  final ui.Image? chickenImage;
  final ui.Image? yogurtImage;
  final ui.Image? salmonImage;

  const TodayMealsScreen({
    super.key,
    this.oatmealImage,
    this.chickenImage,
    this.yogurtImage,
    this.salmonImage,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final key = DateFormat('yyyy-MM-dd').format(now);
    final log = context.watch<HomeCubit>().state.logs[key];
    final meals = [...?log?.meals]
      ..sort((a, b) {
        final type = a.type.index.compareTo(b.type.index);
        return type != 0
            ? type
            : (b.timestamp ?? DateTime(1970)).compareTo(
                a.timestamp ?? DateTime(1970),
              );
      });
    final consumed = meals.fold<int>(0, (sum, meal) => sum + meal.calories);
    final goal = DailyGoalResolver.resolve(
      context.watch<ProfileCubit>().state,
      context.watch<HomeCubit>().state.logs,
      now,
    );
    final ratio = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F9),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Content
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TopAppBar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: SvgPicture.asset(
                                'assets/icons/ic_arrow_back.svg',
                                width: 24,
                                height: 24,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF45483E),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Today's Meals",
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1B1C1C),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                DateFormat('EEEE, MMMM d').format(now),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF45483E),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Progress Section Card
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFC5C8BB),
                            width: 1,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'TODAY',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Color(0xFF45483E),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        NumberFormat.decimalPattern().format(
                                          consumed,
                                        ),
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 34,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1B1C1C),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'kcal',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF45483E),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'of ${NumberFormat.decimalPattern().format(goal)}',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF45483E),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      color: Color(0xFF45483E),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '${(ratio * 100).round()}% ',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF516139),
                                        ),
                                      ),
                                      const TextSpan(text: 'of goal'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Progress Bar (12px height)
                          Container(
                            height: 12,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9E8E7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: ratio,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF516139),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                color: Color(0xFF45483E),
                              ),
                              children: [
                                TextSpan(
                                  text: '${(goal - consumed).clamp(0, goal)} ',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1B1C1C),
                                  ),
                                ),
                                const TextSpan(text: 'kcal remaining'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Meals Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: Column(
                        children: [
                          // Header: Meals | 4 entries
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Meals',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1B1C1C),
                                ),
                              ),
                              Text(
                                '${meals.length} ${meals.length == 1 ? 'entry' : 'entries'}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  color: Color(0xFF45483E),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          if (meals.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text('No meals logged today'),
                            )
                          else
                            for (final meal in meals) ...[
                              _buildMealItem(
                                context: context,
                                meal: meal,
                                date: now,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1),
                              ),
                            ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Bottom Button
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xFFFBF9F9),
                      const Color(0xFFFBF9F9).withValues(alpha: 0.9),
                      const Color(0xFFFBF9F9).withValues(alpha: 0.0),
                    ],
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CameraScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF303031),
                      foregroundColor: const Color(0xFFF2F0F0),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.photo_camera_outlined,
                          color: Color(0xFFF2F0F0),
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Scan another meal',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFF2F0F0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOptions(
    BuildContext context,
    MealItem meal,
    DateTime date,
  ) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(meal.name),
        content: Text('${meal.calories} kcal · ${meal.portion ?? '1 serving'}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (delete != true || !context.mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete meal?'),
        content: Text(
          "This will permanently remove ${meal.name} from today's log.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<HomeCubit>().removeMealForDate(date, meal.id);
    }
  }

  Widget _buildMealItem({
    required BuildContext context,
    required MealItem meal,
    required DateTime date,
  }) {
    Widget imageWidget;
    if (meal.imagePath != null) {
      imageWidget = Image.file(
        File(meal.imagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.restaurant),
      );
    } else {
      imageWidget = Image.asset(
        meal.imageAsset ?? '',
        fit: BoxFit.cover,
        width: 64,
        height: 64,
        errorBuilder: (ctx, err, stack) => Container(
          width: 64,
          height: 64,
          color: const Color(0xFFE9E8E7),
          child: const Icon(Icons.restaurant, color: Color(0xFF75786D)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          meal.type.name.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Color(0xFF45483E),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFC5C8BB).withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: imageWidget,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B1C1C),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${meal.time} · ${meal.portion ?? '1 serving'}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF45483E),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: Color(0xFF1B1C1C),
                    ),
                    children: [
                      TextSpan(
                        text: '${meal.calories} ',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(
                        text: 'kcal',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF45483E),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () => _showOptions(context, meal, date),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.more_vert,
                    color: Color(0xFF45483E),
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
