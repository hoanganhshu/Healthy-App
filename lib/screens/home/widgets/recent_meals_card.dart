import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/meal_item.dart';

class RecentMealsList extends StatelessWidget {
  final List<MealItem> meals;
  final ValueChanged<MealItem>? onMealTap;
  final VoidCallback? onEmptyTap;

  const RecentMealsList({
    super.key,
    required this.meals,
    this.onMealTap,
    this.onEmptyTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (meals.isEmpty) {
      return GestureDetector(
        onTap: onEmptyTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/img_addmeal.webp',
                height: 72,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 6),
              Text(
                'No meals logged yet\nTap + to add your first meal',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: meals.map((meal) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onMealTap?.call(meal),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Circular Meal Photo (matching item_recent_meal.xml ShapeAppearance.App.Circle)
                    ClipOval(
                      child: Container(
                        width: 68,
                        height: 68,
                        color: colors.surfaceAlt,
                        child: meal.imagePath != null
                            ? Image.file(
                                File(meal.imagePath!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) =>
                                    const Icon(Icons.restaurant),
                              )
                            : meal.imageAsset != null
                            ? Image.asset(
                                meal.imageAsset!,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => const Center(
                                  child: AppIcon(
                                    'ic_home_meals',
                                    color: AppColors.accentGreen,
                                    size: 26,
                                  ),
                                ),
                              )
                            : const Center(
                                child: AppIcon(
                                  'ic_home_meals',
                                  color: AppColors.accentGreen,
                                  size: 26,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  meal.name,
                                  style: AppTypography.sectionHeader.copyWith(
                                    color: colors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceAlt,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  meal.time,
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${meal.calories} kcal',
                            style: AppTypography.bodyBold.copyWith(
                              color: AppColors.accentGreen,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${meal.protein}g P  ·  ${meal.carbs}g C  ·  ${meal.fats}g F',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
