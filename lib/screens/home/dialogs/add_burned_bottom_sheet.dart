import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_icon.dart';

class AddBurnedBottomSheet extends StatefulWidget {
  final ValueChanged<int>? onBurnedLogged;
  final void Function(int calories, String activity)? onActivityLogged;

  const AddBurnedBottomSheet({
    super.key,
    this.onBurnedLogged,
    this.onActivityLogged,
  });

  static Future<void> show(
    BuildContext context, {
    ValueChanged<int>? onBurnedLogged,
    void Function(int calories, String activity)? onActivityLogged,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AddBurnedBottomSheet(
        onBurnedLogged: onBurnedLogged,
        onActivityLogged: onActivityLogged,
      ),
    );
  }

  @override
  State<AddBurnedBottomSheet> createState() => _AddBurnedBottomSheetState();
}

class _AddBurnedBottomSheetState extends State<AddBurnedBottomSheet> {
  int _calories = 350;
  String _selectedActivity = 'Running';

  final List<String> _activities = [
    'Running',
    'Cycling',
    'Gym',
    'Yoga',
    'Swimming',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineWarm,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Add Activity & Burned',
                style: AppTypography.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: AppIcon(
                  'ic_close',
                  color: colors.textSecondary,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Calorie Counter Row (- 350 +)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    if (_calories > 50) setState(() => _calories -= 50);
                  },
                  icon: AppIcon(
                    'ic_minus',
                    color: colors.textPrimary,
                    size: 24,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '$_calories',
                      style: AppTypography.display.copyWith(
                        color: colors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'kcal burned',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => setState(
                    () => _calories = (_calories + 50).clamp(1, 10000),
                  ),
                  icon: AppIcon('ic_plus', color: colors.textPrimary, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Activities Chips
          Text(
            'SELECT ACTIVITY',
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _activities.map((act) {
              final isSel = _selectedActivity == act;
              return GestureDetector(
                onTap: () => setState(() => _selectedActivity = act),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.accentGreen : colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    act,
                    style: AppTypography.caption.copyWith(
                      color: isSel ? Colors.white : colors.textPrimary,
                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                widget.onBurnedLogged?.call(_calories);
                widget.onActivityLogged?.call(_calories, _selectedActivity);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logged $_calories kcal for $_selectedActivity!',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Save Activity',
                style: AppTypography.sectionHeader.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
