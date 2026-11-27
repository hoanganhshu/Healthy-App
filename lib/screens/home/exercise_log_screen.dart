import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/domain/exercise_energy.dart';
import '../../features/home/data/exercise_description_repository.dart';
import '../../features/profile/presentation/profile_cubit.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';

class ExerciseLogScreen extends StatelessWidget {
  const ExerciseLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.bgHome,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Navigation Bar
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: AppIcon(
                          'ic_arrow_back',
                          color: colors.textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                    Text(
                      'Exercise',
                      style: AppTypography.sectionHeader.copyWith(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Header Titles
              Text(
                'Log exercise',
                style: AppTypography.display.copyWith(
                  color: colors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose your activity type to estimate active calories.',
                style: AppTypography.body.copyWith(
                  color: colors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              // Exercise Options List
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _ExerciseOptionCard(
                      iconName: 'ic_exercise_run',
                      iconBgColor: isDark
                          ? const Color(0xFF332018)
                          : const Color(0xFFFFECE5),
                      iconColor: AppColors.accentOrange,
                      title: 'Run',
                      subtitle: 'Running, jogging, sprinting, etc.',
                      onTap: () => _reviewExercise(context, 0),
                    ),
                    const SizedBox(height: 12),
                    _ExerciseOptionCard(
                      iconName: 'ic_exercise_lift',
                      iconBgColor: isDark
                          ? const Color(0xFF1E2833)
                          : const Color(0xFFE5F0FF),
                      iconColor: AppColors.accentBlue,
                      title: 'Lift',
                      subtitle: 'Weightlifting, bodybuilding, etc.',
                      onTap: () => _reviewExercise(context, 4),
                    ),
                    const SizedBox(height: 12),
                    _ExerciseOptionCard(
                      iconName: 'ic_exercise_describe',
                      iconBgColor: isDark
                          ? const Color(0xFF281E33)
                          : const Color(0xFFF3E8FF),
                      iconColor: const Color(0xFFA78BFA),
                      title: 'Describe',
                      subtitle: 'Explain what you did and estimate calories',
                      onTap: () => _describeExercise(context),
                    ),
                    const SizedBox(height: 12),
                    _ExerciseOptionCard(
                      iconName: 'ic_exercise_manual',
                      iconBgColor: isDark
                          ? const Color(0xFF1B2E22)
                          : const Color(0xFFE8F5E9),
                      iconColor: AppColors.accentGreen,
                      title: 'Manual entry',
                      subtitle: 'Directly enter calories burned',
                      onTap: () => _manualEntry(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _describeExercise(BuildContext context) async {
    final controller = TextEditingController();
    var busy = false;
    var status = 'Describe activity, duration and effort.';
    int? selectedMinutes;
    var dialogOpen = true;
    final result = await showDialog<ExerciseDescription>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Describe exercise'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                enabled: !busy,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'What did you do?',
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final minutes in [15, 30, 45, 60])
                    ChoiceChip(
                      label: Text('$minutes min'),
                      selected: selectedMinutes == minutes,
                      onSelected: busy
                          ? null
                          : (_) => update(() => selectedMinutes = minutes),
                    ),
                ],
              ),
              Text(status),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(ctx, const ExerciseDescription()),
              child: const Text('Choose manually'),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (controller.text.trim().isEmpty) {
                        update(() => status = 'Describe your activity first.');
                        return;
                      }
                      update(() {
                        busy = true;
                        status = 'Reading description…';
                      });
                      try {
                        final parsed = await ExerciseDescriptionRepository()
                            .analyze(
                              controller.text.trim(),
                              selectedMinutes: selectedMinutes,
                            );
                        if (!dialogOpen || !ctx.mounted) return;
                        final minutes = selectedMinutes ?? parsed.minutes;
                        if (parsed.kind == null ||
                            minutes == null ||
                            parsed.level == null) {
                          update(() {
                            busy = false;
                            status = parsed.clarification.isEmpty
                                ? 'Please specify activity, duration and effort.'
                                : parsed.clarification;
                          });
                        } else {
                          Navigator.pop(
                            ctx,
                            ExerciseDescription(
                              kind: parsed.kind,
                              minutes: minutes,
                              level: parsed.level,
                            ),
                          );
                        }
                      } catch (_) {
                        if (dialogOpen && ctx.mounted) {
                          update(() {
                            busy = false;
                            status = 'Could not analyze. Retry or choose activity manually.';
                          });
                        }
                      }
                    },
              child: const Text('Analyze'),
            ),
          ],
        ),
      ),
    );
    dialogOpen = false;
    controller.dispose();
    if (result == null || !context.mounted) return;
    final index = ExerciseEnergy.kinds.indexWhere(
      (kind) => kind.id == result.kind,
    );
    await _reviewExercise(
      context,
      index < 0 ? 0 : index,
      initialMinutes: result.minutes ?? 30,
      initialLevel: result.level ?? 1,
      source: index < 0 ? 'manual_estimate' : 'ai_description',
    );
  }

  Future<void> _reviewExercise(
    BuildContext context,
    int initialKind, {
    int initialMinutes = 30,
    int initialLevel = 1,
    String source = 'manual_estimate',
  }) async {
    final weight = context.read<ProfileCubit>().state.weightKg;
    var kindIndex = initialKind;
    var level = initialLevel;
    var edited = false;
    final duration = TextEditingController(text: '$initialMinutes');
    final calories = TextEditingController();
    void recalculate() {
      final minutes = int.tryParse(duration.text) ?? 0;
      try {
        calories.text =
            '${ExerciseEnergy.activeCalories(ExerciseEnergy.kinds[kindIndex], level, weight, minutes)}';
      } catch (_) {
        calories.clear();
      }
      edited = false;
    }

    recalculate();
    final result = await showDialog<(ExerciseKind, int, int, int, bool)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Review exercise'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButton<int>(
                  isExpanded: true,
                  value: kindIndex,
                  items: [
                    for (var i = 0; i < ExerciseEnergy.kinds.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(ExerciseEnergy.kinds[i].label),
                      ),
                  ],
                  onChanged: (value) => update(() {
                    kindIndex = value!;
                    level = 1;
                    recalculate();
                  }),
                ),
                DropdownButton<int>(
                  isExpanded: true,
                  value: level,
                  items: [
                    for (var i = 0; i < 3; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(ExerciseEnergy.kinds[kindIndex].levels[i]),
                      ),
                  ],
                  onChanged: (value) => update(() {
                    level = value!;
                    recalculate();
                  }),
                ),
                TextField(
                  controller: duration,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (1–720 minutes)',
                  ),
                  onChanged: (_) => update(recalculate),
                ),
                TextField(
                  controller: calories,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Active calories (1–10000)',
                  ),
                  onChanged: (_) => edited = true,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estimate based on adult MET values; resting energy is excluded.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final mins = int.tryParse(duration.text),
                    kcal = int.tryParse(calories.text);
                if (mins != null &&
                    mins >= 1 &&
                    mins <= 720 &&
                    kcal != null &&
                    kcal >= 1 &&
                    kcal <= 10000) {
                  Navigator.pop(ctx, (
                    ExerciseEnergy.kinds[kindIndex],
                    level,
                    mins,
                    kcal,
                    edited,
                  ));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    duration.dispose();
    calories.dispose();
    if (result != null && context.mounted) {
      context.read<HomeCubit>().addBurnedCalories(
        result.$4,
        activity: result.$1.label,
        durationMinutes: result.$3,
        source: result.$5 ? 'manual' : source,
        kind: result.$1.id,
        level: result.$2,
      );
      Navigator.maybePop(context);
    }
  }

  Future<void> _manualEntry(BuildContext context) async {
    final name = TextEditingController();
    final calories = TextEditingController(text: '250');
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Manual exercise'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Workout name'),
            ),
            TextField(
              controller: calories,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Active calories (1–10000)',
              ),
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
              final kcal = int.tryParse(calories.text);
              if (kcal != null && kcal >= 1 && kcal <= 10000) {
                Navigator.pop(ctx, (
                  name.text.trim().isEmpty ? 'Manual Entry' : name.text.trim(),
                  kcal,
                ));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    name.dispose();
    calories.dispose();
    if (result != null && context.mounted) {
      context.read<HomeCubit>().addBurnedCalories(
        result.$2,
        activity: result.$1,
      );
      Navigator.maybePop(context);
    }
  }
}

class _ExerciseOptionCard extends StatelessWidget {
  final String iconName;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExerciseOptionCard({
    required this.iconName,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: AppIcon(iconName, color: iconColor, size: 26),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.sectionHeader.copyWith(
                          color: colors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                AppIcon(
                  'ic_chevron_right',
                  color: colors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
