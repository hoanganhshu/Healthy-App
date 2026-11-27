import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../models/meal_item.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import 'result_screen.dart';

class SavedMealsScreen extends StatefulWidget {
  final ValueChanged<MealItem>? onMealSelected;
  const SavedMealsScreen({super.key, this.onMealSelected});

  @override
  State<SavedMealsScreen> createState() => _SavedMealsScreenState();
}

class _SavedMealsScreenState extends State<SavedMealsScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilter =
      0; // 0: All, 1: Breakfast, 2: Lunch, 3: Dinner, 4: Snack

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filterLabels = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snacks'];
    final logs = context.watch<HomeCubit>().state.logs;
    final allMeals = logs.values.expand((log) => log.meals).toList()
      ..sort(
        (a, b) => (b.timestamp ?? DateTime(1970)).compareTo(
          a.timestamp ?? DateTime(1970),
        ),
      );

    final query = _searchController.text.toLowerCase();
    final filteredMeals = allMeals.where((m) {
      if (query.isNotEmpty && !m.name.toLowerCase().contains(query)) {
        return false;
      }
      if (_selectedFilter == 1 && m.type != MealType.breakfast) return false;
      if (_selectedFilter == 2 && m.type != MealType.lunch) return false;
      if (_selectedFilter == 3 && m.type != MealType.dinner) return false;
      if (_selectedFilter == 4 && m.type != MealType.snack) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: colors.bgHome,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: AppIcon('ic_arrow_back', color: colors.textPrimary),
                  ),
                  Expanded(
                    child: Text(
                      'Saved meals',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // balance back button
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF242725)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF38433E)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon('ic_search', size: 18, color: colors.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: AppTypography.body.copyWith(
                          color: colors.textPrimary,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search your saved meals...',
                          hintStyle: AppTypography.body.copyWith(
                            color: colors.textSecondary.withValues(alpha: 0.7),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter Chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filterLabels.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final isSelected = _selectedFilter == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? Colors.white : AppColors.forest)
                            : (isDark
                                  ? const Color(0xFF242725)
                                  : const Color(0xFFF3F4F6)),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : (isDark
                                    ? const Color(0xFF38433E)
                                    : const Color(0xFFE5E7EB)),
                        ),
                      ),
                      child: Text(
                        filterLabels[index],
                        style: AppTypography.caption.copyWith(
                          color: isSelected
                              ? (isDark ? Colors.black : Colors.white)
                              : colors.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: colors.outlineWarm),

            // Meals List
            Expanded(
              child: filteredMeals.isEmpty
                  ? Center(
                      child: Text(
                        'No saved meals found',
                        style: AppTypography.body.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      itemCount: filteredMeals.length,
                      itemBuilder: (context, index) {
                        final meal = filteredMeals[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colors.outlineWarm),
                          ),
                          child: Row(
                            children: [
                              ClipOval(
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  color: colors.surfaceAlt,
                                  child: meal.imagePath != null
                                      ? Image.file(
                                          File(meal.imagePath!),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              const Icon(Icons.restaurant),
                                        )
                                      : meal.imageAsset != null
                                      ? Image.asset(
                                          meal.imageAsset!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.restaurant,
                                          color: Colors.grey,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.name,
                                      style: AppTypography.bodyBold.copyWith(
                                        color: colors.textPrimary,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${meal.calories} kcal',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.accentGreen,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${meal.protein}g P · ${meal.carbs}g C · ${meal.fats}g F',
                                      style: AppTypography.caption.copyWith(
                                        color: colors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  if (widget.onMealSelected != null) {
                                    widget.onMealSelected!(meal);
                                    Navigator.pop(context);
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ResultScreen(
                                          initialMeal: meal,
                                          imagePath: meal.imagePath,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentGreen.withValues(
                                      alpha: 0.12,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.add,
                                      color: AppColors.accentGreen,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
