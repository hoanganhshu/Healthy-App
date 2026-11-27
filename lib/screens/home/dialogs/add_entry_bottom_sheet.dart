import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_icon.dart';
import 'add_food_manually_bottom_sheet.dart';
import 'add_burned_bottom_sheet.dart';

class AddEntryBottomSheet extends StatelessWidget {
  final VoidCallback? onScanFood;
  final VoidCallback? onScanBarcode;
  final VoidCallback? onAddManual;
  final VoidCallback? onAddActivity;

  const AddEntryBottomSheet({
    super.key,
    this.onScanFood,
    this.onScanBarcode,
    this.onAddManual,
    this.onAddActivity,
  });

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onScanFood,
    VoidCallback? onScanBarcode,
    VoidCallback? onAddManual,
    VoidCallback? onAddActivity,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AddEntryBottomSheet(
        onScanFood: onScanFood,
        onScanBarcode: onScanBarcode,
        onAddManual: onAddManual,
        onAddActivity: onAddActivity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineWarm,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Row 1: Scan food & Scan barcode
          Row(
            children: [
              Expanded(
                child: _EntryCard(
                  iconName: 'ic_entry_scan_food',
                  title: 'Scan food',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (onScanFood != null) {
                      onScanFood!();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Camera Food Scanner is ready!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EntryCard(
                  iconName: 'ic_entry_scan_barcode',
                  title: 'Scan barcode',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (onScanBarcode != null) {
                      onScanBarcode!();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Barcode Scanner is ready!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Add food manually & Add activity
          Row(
            children: [
              Expanded(
                child: _EntryCard(
                  iconName: 'ic_entry_add_manual',
                  title: 'Add food manually',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (onAddManual != null) {
                      onAddManual!();
                    } else {
                      AddFoodManuallyBottomSheet.show(context);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EntryCard(
                  iconName: 'ic_entry_add_activity',
                  title: 'Add activity',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (onAddActivity != null) {
                      onAddActivity!();
                    } else {
                      AddBurnedBottomSheet.show(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final String iconName;
  final String title;
  final VoidCallback onTap;

  const _EntryCard({
    required this.iconName,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 128,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF262626) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.outlineWarm),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF333333)
                        : const Color(0xFFF3F3F3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(
                      iconName,
                      size: 22,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                AppIcon(
                  'ic_arrow_north_east_thin',
                  size: 20,
                  color: colors.textSecondary,
                ),
              ],
            ),
            Text(
              title,
              style: AppTypography.bodyBold.copyWith(
                color: colors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
