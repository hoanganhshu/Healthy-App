import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/profile/presentation/profile_cubit.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

class GoalsNutritionScreen extends StatefulWidget {
  const GoalsNutritionScreen({super.key});

  @override
  State<GoalsNutritionScreen> createState() => _GoalsNutritionScreenState();
}

class _GoalsNutritionScreenState extends State<GoalsNutritionScreen> {
  int _selectedGoalIndex = 0; // 0: Lose, 1: Maintain, 2: Gain
  bool _rolloverEnabled = false;
  bool _initialized = false;
  late double _targetWeight;
  int? _protein, _carbs, _fats;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<ProfileCubit>().state;
      _selectedGoalIndex = p.goal.toLowerCase().contains('lose')
          ? 0
          : p.goal.toLowerCase().contains('gain')
          ? 2
          : 1;
      _rolloverEnabled = p.rolloverEnabled;
      _targetWeight = p.targetWeightKg;
      _protein = p.proteinOverride;
      _carbs = p.carbsOverride;
      _fats = p.fatsOverride;
      _initialized = true;
    }
  }

  Future<void> _save() async {
    final cubit = context.read<ProfileCubit>();
    final macrosChanged = _protein != null && _carbs != null && _fats != null;
    try {
      await cubit.save(
        cubit.state.copyWith(
          goal: [
            'Lose weight',
            'Maintain weight',
            'Gain weight',
          ][_selectedGoalIndex],
          targetWeightKg: _targetWeight,
          rolloverEnabled: _rolloverEnabled,
          proteinOverride: _protein,
          carbsOverride: _carbs,
          fatsOverride: _fats,
          calorieOverride: macrosChanged
              ? _protein! * 4 + _carbs! * 4 + _fats! * 9
              : null,
        ),
      );
      if (mounted) Navigator.maybePop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to save goals')));
      }
    }
  }

  Future<void> _editWeight() async {
    final controller = TextEditingController(
      text: _targetWeight.toStringAsFixed(1),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Target weight (kg)'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final n = double.tryParse(controller.text);
              if (n != null && n >= 30 && n <= 200) Navigator.pop(ctx, n);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && mounted) setState(() => _targetWeight = value);
  }

  Future<void> _editMacros(int protein, int carbs, int fats) async {
    final p = TextEditingController(text: '$protein'),
        c = TextEditingController(text: '$carbs'),
        f = TextEditingController(text: '$fats');
    final value = await showDialog<List<int>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Macro targets (g)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final pair in [(p, 'Protein'), (c, 'Carbs'), (f, 'Fat')])
              TextField(
                controller: pair.$1,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: pair.$2),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final values = [
                int.tryParse(p.text),
                int.tryParse(c.text),
                int.tryParse(f.text),
              ];
              if (values.every((v) => v != null && v >= 0) &&
                  values[0]! <= 250 &&
                  values[1]! <= 400 &&
                  values[2]! <= 150) {
                Navigator.pop(ctx, values.cast<int>());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    p.dispose();
    c.dispose();
    f.dispose();
    if (value != null && mounted) {
      setState(() {
        _protein = value[0];
        _carbs = value[1];
        _fats = value[2];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = context.watch<ProfileCubit>().state;
    final plan = profile
        .copyWith(
          goal: [
            'Lose weight',
            'Maintain weight',
            'Gain weight',
          ][_selectedGoalIndex],
        )
        .planAt(DateTime.now());
    final protein = _protein ?? plan.protein,
        carbs = _carbs ?? plan.carbs,
        fats = _fats ?? plan.fats;
    final calories = _protein != null
        ? protein * 4 + carbs * 4 + fats * 9
        : (profile.calorieOverride ?? plan.calories);
    final macroCalories = protein * 4 + carbs * 4 + fats * 9;
    String percent(int calories) => macroCalories == 0
        ? '0%'
        : '${(calories * 100 / macroCalories).round()}%';

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF222624) : const Color(0xFFF4F3F3);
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
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _save,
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
                      'Goals & nutrition',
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
                      'Personalize your daily targets',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 1: YOUR GOAL
                    Text(
                      'YOUR GOAL',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          _buildGoalSegment(0, 'Lose', isDark),
                          _buildGoalSegment(1, 'Maintain', isDark),
                          _buildGoalSegment(2, 'Gain', isDark),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedGoalIndex == 0
                          ? 'A gentle deficit toward 68 kg'
                          : (_selectedGoalIndex == 1
                                ? 'Maintain current healthy weight'
                                : 'Healthy surplus for muscle gain'),
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 2: 2 CARDS (Daily Target & Target Weight)
                    Row(
                      children: [
                        // Left Card: Daily Target
                        Expanded(
                          child: Container(
                            height: 180,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: outlineColor, width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'DAILY TARGET',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.2,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '$calories',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 34,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -1.0,
                                        height: 1.0,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'kcal',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 14,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        const progress = 0.70;
                                        final dotLeft =
                                            constraints.maxWidth * progress - 5;
                                        return Stack(
                                          clipBehavior: Clip.none,
                                          alignment: Alignment.centerLeft,
                                          children: [
                                            Container(
                                              height: 4,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? const Color(0xFF383838)
                                                    : const Color(0xFFE2E2E2),
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                            ),
                                            FractionallySizedBox(
                                              widthFactor: progress,
                                              child: Container(
                                                height: 4,
                                                decoration: BoxDecoration(
                                                  color: colors.textPrimary,
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              left: dotLeft,
                                              child: Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: colors.textPrimary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Calculated from your profile',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 10,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Right Card: Target Weight
                        Expanded(
                          child: InkWell(
                            onTap: _editWeight,
                            child: Container(
                              height: 180,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF26231C)
                                    : const Color(0xFFFFFCF4),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF4A3F2A)
                                      : const Color(0xFFFEF3C7),
                                  width: 1,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'TARGET WEIGHT',
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 1.2,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            _targetWeight.toStringAsFixed(1),
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 34,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -1.0,
                                              height: 1.0,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'kg',
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 14,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? const Color(0xFF3D3420)
                                                  : const Color(0xFFFFFBEB),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isDark
                                                    ? const Color(0xFF5A4D30)
                                                    : const Color(0xFFFEF3C7),
                                                width: 1,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              Icons.monitor_weight_outlined,
                                              size: 20,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${(profile.weightKg - _targetWeight).abs().toStringAsFixed(1)} kg to go',
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // SECTION 3: MACRO BALANCE
                    Container(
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
                                'Macro balance',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              InkWell(
                                onTap: () => _editMacros(protein, carbs, fats),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: colors.textPrimary,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    'Edit',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Multi-Color Segmented Macro Bar (Blue 30%, Green 41%, Amber 29%)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              height: 14,
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 30,
                                    child: Container(
                                      color: const Color(
                                        0xFFBFDBFE,
                                      ), // blue-200
                                      margin: const EdgeInsets.only(right: 2),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 41,
                                    child: Container(
                                      color: const Color(
                                        0xFFBBF7D0,
                                      ), // green-200
                                      margin: const EdgeInsets.only(right: 2),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 29,
                                    child: Container(
                                      color: const Color(
                                        0xFFFDE68A,
                                      ), // amber-200
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 3 Macro Columns
                          Row(
                            children: [
                              Expanded(
                                child: _buildMacroColumn(
                                  icon: Icons.fitness_center,
                                  iconColor: const Color(
                                    0xFF2563EB,
                                  ), // blue-600
                                  circleBg: isDark
                                      ? const Color(0xFF1E2A3B)
                                      : const Color(0xFFEFF6FF), // blue-50
                                  name: 'Protein',
                                  grams: '$protein g',
                                  percent: percent(protein * 4),
                                  colors: colors,
                                ),
                              ),
                              Expanded(
                                child: _buildMacroColumn(
                                  icon: Icons.eco,
                                  iconColor: const Color(
                                    0xFF16A34A,
                                  ), // green-600
                                  circleBg: isDark
                                      ? const Color(0xFF1E3326)
                                      : const Color(0xFFF0FDF4), // green-50
                                  name: 'Carbs',
                                  grams: '$carbs g',
                                  percent: percent(carbs * 4),
                                  colors: colors,
                                ),
                              ),
                              Expanded(
                                child: _buildMacroColumn(
                                  icon: Icons.egg_outlined,
                                  iconColor: const Color(
                                    0xFFD97706,
                                  ), // amber-600
                                  circleBg: isDark
                                      ? const Color(0xFF3B321E)
                                      : const Color(0xFFFFFBEB), // amber-50
                                  name: 'Fat',
                                  grams: '$fats g',
                                  percent: percent(fats * 9),
                                  colors: colors,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SECTION 4: ROLLOVER CALORIES
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: outlineColor, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? const Color(0xFF262A28)
                                  : Colors.white,
                              border: Border.all(color: outlineColor, width: 1),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.refresh,
                              size: 22,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rollover calories',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Carry unused calories forward',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 13,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Custom ON toggle switch matching Material 3 / Stitch design
                          GestureDetector(
                            onTap: () => setState(
                              () => _rolloverEnabled = !_rolloverEnabled,
                            ),
                            child: Container(
                              width: 48,
                              height: 28,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: colors.textPrimary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.centerRight,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0061D4),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Footer Action: Save changes button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: outlineColor, width: 1)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.textPrimary,
                    foregroundColor: isDark
                        ? const Color(0xFF141715)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _save,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalSegment(int index, String title, bool isDark) {
    final isSelected = _selectedGoalIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGoalIndex = index),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF383838) : const Color(0xFFE2E2E2))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: isSelected
                  ? context.colors.textPrimary
                  : context.colors.textPrimary.withValues(alpha: 0.7),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMacroColumn({
    required IconData icon,
    required Color iconColor,
    required Color circleBg,
    required String name,
    required String grams,
    required String percent,
    required dynamic colors,
  }) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: circleBg),
          alignment: Alignment.center,
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          grams,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          percent,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 13,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
