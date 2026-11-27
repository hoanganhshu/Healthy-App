import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../features/settings/presentation/cubit/theme_cubit.dart';
import '../../features/settings/presentation/cubit/language_cubit.dart';
import '../../features/settings/presentation/cubit/appearance_settings_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/profile/data/local_account_repository.dart';
import '../settings/language_screen.dart';

class AppearanceDataScreen extends StatefulWidget {
  final ui.Image? preloadedPreview;
  const AppearanceDataScreen({super.key, this.preloadedPreview});

  @override
  State<AppearanceDataScreen> createState() => _AppearanceDataScreenState();
}

class _AppearanceDataScreenState extends State<AppearanceDataScreen> {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeMode = context.watch<ThemeCubit>().state;
    final language = _languageLabel(context.watch<LanguageCubit>().state);
    final appearance = context.watch<AppearanceSettingsCubit>().state;
    final units = context.watch<ProfileCubit>().state.units;
    final isImperial = units == 'Imperial';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2220) : const Color(0xFFF4F3F3);
    final whiteCardBg = isDark ? const Color(0xFF1E2220) : Colors.white;
    final segmentedBg = isDark
        ? const Color(0xFF2A2E2C)
        : const Color(0xFFE2E2E2);
    final outlineColor = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFCFC4C5).withValues(alpha: 0.5);
    const accentBlue = Color(0xFF0061A4);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: screenBg,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Preferences saved')),
                      );
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF262A28)
                            : const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: colors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Page Header
                    Text(
                      'Appearance & data',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Make the app feel right for you',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 1: APPEARANCE
                    Text(
                      'APPEARANCE',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Appearance Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Theme',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Theme Segmented Control
                          Container(
                            height: 40,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: segmentedBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: [
                                _buildSegmentItem(
                                  'Light',
                                  ThemeMode.light,
                                  colors,
                                ),
                                _buildSegmentItem(
                                  'Dark',
                                  ThemeMode.dark,
                                  colors,
                                ),
                                _buildSegmentItem(
                                  'System',
                                  ThemeMode.system,
                                  colors,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Wireframe Preview Image
                          Center(
                            child: SizedBox(
                              height: 190,
                              child: widget.preloadedPreview != null
                                  ? RawImage(
                                      image: widget.preloadedPreview!,
                                      height: 190,
                                      fit: BoxFit.contain,
                                    )
                                  : Image.asset(
                                      'assets/images/img_theme_preview.webp',
                                      height: 190,
                                      fit: BoxFit.contain,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) => const SizedBox(height: 190),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Follow device appearance row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Follow device appearance',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    context.read<ThemeCubit>().setThemeMode(
                                      themeMode == ThemeMode.system
                                          ? ThemeMode.light
                                          : ThemeMode.system,
                                    ),
                                child: Icon(
                                  themeMode == ThemeMode.system
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  size: 26,
                                  color: themeMode == ThemeMode.system
                                      ? accentBlue
                                      : colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Divider(height: 1, thickness: 1, color: outlineColor),
                          const SizedBox(height: 14),

                          // Dropdowns Row (Language | Week starts)
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const LanguageScreen(),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Language',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 13,
                                            color: colors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            language,
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 13,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          Icon(
                                            Icons.expand_more,
                                            size: 18,
                                            color: accentBlue,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 22,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                color: outlineColor,
                              ),
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _selectWeekStarts(context),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Week starts',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 13,
                                            color: colors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            appearance.weekStarts,
                                            style: TextStyle(
                                              fontFamily:
                                                  AppTypography.fontFamily,
                                              fontSize: 13,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          Icon(
                                            Icons.expand_more,
                                            size: 18,
                                            color: accentBlue,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 2: UNITS
                    Text(
                      'Units',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: whiteCardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          // Col 1: Weight
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Weight',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF2E3330)
                                        : const Color(0xFFE5E2E1),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isImperial ? 'lb' : 'kg',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 36, color: outlineColor),
                          // Col 2: Height
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Height',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF283B2E)
                                        : const Color(0xFFD1E8D1),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isImperial ? 'ft/in' : 'cm',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 36, color: outlineColor),
                          // Col 3: Energy
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Energy',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF3D3520)
                                        : const Color(0xFFFFECA7),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'kcal',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isImperial ? 'Imperial system' : 'Metric system',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 3: YOUR DATA
                    Text(
                      'Your data',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Portable, private and under your control',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: whiteCardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          // Item 1: Export a copy
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.upload,
                                  size: 26,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Export a copy',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Download all nutrition and health records',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 12,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _exportData(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF262A28)
                                          : const Color(0xFFE8E8E8),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Export',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, thickness: 1, color: outlineColor),

                          // Item 2: Import data
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _importData(context),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.download,
                                    size: 26,
                                    color: colors.textPrimary,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Import data',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Restore from a file',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 12,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 22,
                                    color: colors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Divider(height: 1, thickness: 1, color: outlineColor),

                          // Item 3: Clear history
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _clearHistory(context),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    size: 26,
                                    color: colors.textPrimary,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Clear history',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Remove local records',
                                          style: TextStyle(
                                            fontFamily:
                                                AppTypography.fontFamily,
                                            fontSize: 12,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 22,
                                    color: colors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 4: PRIVACY
                    Text(
                      'PRIVACY',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 26,
                            color: colors.textPrimary,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Analytics sharing',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Help improve the app anonymously',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context
                                .read<AppearanceSettingsCubit>()
                                .setAnalyticsSharing(
                                  !appearance.analyticsSharing,
                                ),
                            child: Container(
                              width: 50,
                              height: 30,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: appearance.analyticsSharing
                                    ? colors.textPrimary
                                    : outlineColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: appearance.analyticsSharing
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: appearance.analyticsSharing
                                    ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Color(0xFF0061A4),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save changes button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.textPrimary,
                          foregroundColor: isDark
                              ? const Color(0xFF141715)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Preferences saved')),
                          );
                          Navigator.maybePop(context);
                        },
                        child: Text(
                          'Save changes',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData(BuildContext context) async {
    try {
      final file = await LocalAccountRepository().exportLocalData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Data exported to ${file.path}')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export local data.')),
      );
    }
  }

  Future<void> _importData(BuildContext context) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      final path = result.singleOrNull?.path;
      if (path == null || !context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Restore local data?'),
          content: const Text(
            'This replaces all current data on this device with the selected export file.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final count = await LocalAccountRepository().importLocalData(File(path));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored $count settings. Restart the app to load restored data.',
          ),
        ),
      );
    } on FormatException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That file is not a valid app export.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not import data.')));
    }
  }

  Future<void> _clearHistory(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear local history?'),
        content: const Text(
          'This permanently removes meals, water, sleep and exercise records. Your profile and settings stay unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<HomeCubit>().clearHistory();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Local history cleared.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not clear local history.')),
      );
    }
  }

  Future<void> _selectWeekStarts(BuildContext context) async {
    final selection = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Week starts on'),
        children: ['Monday', 'Sunday']
            .map(
              (value) => SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, value),
                child: Text(value),
              ),
            )
            .toList(),
      ),
    );
    if (selection != null && context.mounted) {
      await context.read<AppearanceSettingsCubit>().setWeekStarts(selection);
    }
  }

  String _languageLabel(String code) => switch (code) {
    'vi' => 'Tiếng Việt',
    'ar' => 'Arabic',
    'de' => 'Deutsch',
    'es' => 'Español',
    'fr' => 'Français',
    'hi' => 'Hindi',
    'id' => 'Bahasa Indonesia',
    'it' => 'Italiano',
    'ja' => 'Japanese',
    'ko' => 'Korean',
    'pt' => 'Portuguese',
    'ru' => 'Russian',
    'th' => 'Thai',
    'tr' => 'Turkish',
    'zh' => 'Chinese',
    _ => 'English',
  };

  Widget _buildSegmentItem(String title, ThemeMode mode, dynamic colors) {
    final isSelected = context.watch<ThemeCubit>().state == mode;

    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<ThemeCubit>().setThemeMode(mode),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? colors.textPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
