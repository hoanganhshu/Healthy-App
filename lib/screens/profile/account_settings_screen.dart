import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../features/profile/data/local_account_repository.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/reminders/presentation/reminder_settings_cubit.dart';
import '../../features/settings/presentation/cubit/appearance_settings_cubit.dart';
import '../../features/settings/presentation/cubit/language_cubit.dart';
import '../../features/settings/presentation/cubit/theme_cubit.dart';
import '../onboarding/onboarding_screen.dart';
import '../auth/login_screen.dart';
import '../paywall/paywall_screen.dart';
import '../settings/language_screen.dart';
import '../settings/policy_screen.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _syncEnabled = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.bgHome,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar (Fixed Header)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      icon: AppIcon(
                        'ic_arrow_back',
                        color: colors.textPrimary,
                        size: 22,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Spacer(),
                    Text(
                      'PROFILE',
                      style: AppTypography.caption.copyWith(
                        color: colors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Account settings saved'),
                          ),
                        );
                        Navigator.maybePop(context);
                      },
                      child: Text(
                        'Save',
                        style: AppTypography.bodyBold.copyWith(
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Page Title
                    Text(
                      'Account',
                      style: AppTypography.display.copyWith(
                        color: colors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Security, plan and account management',
                      style: AppTypography.body.copyWith(
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SECTION 1: SUBSCRIPTION
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PaywallScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF2E3330)
                                : const Color(0xFFE5E9E2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark
                                    ? const Color(0xFF1E3326)
                                    : const Color(0xFFE8F5E9),
                              ),
                              child: const Center(
                                child: AppIcon(
                                  'ic_shield_verified',
                                  size: 24,
                                  color: AppColors.accentGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Free Plan',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentGreen
                                              .withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Text(
                                          'UPGRADE',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accentGreen,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tap to unlock Nutri AI Premium',
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 12,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 2: SECURITY & SYNC
                    ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: const Text('Sign in or create account'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                    ),
                    Text(
                      'SECURITY & SYNC',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF2E3330)
                              : const Color(0xFFE5E9E2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Cloud synchronization',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Switch(
                                  value: _syncEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: AppColors.accentGreen,
                                  onChanged: (v) =>
                                      setState(() => _syncEnabled = v),
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            height: 24,
                            thickness: 1,
                            color: isDark
                                ? const Color(0xFF2E3330)
                                : const Color(0xFFE5E9E2),
                          ),
                          _AccountLinkRow(
                            icon: 'ic_settings_privacy',
                            title: 'Privacy Policy',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PolicyScreen(
                                    title: 'Privacy Policy',
                                    isPrivacy: true,
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 24,
                            thickness: 1,
                            color: isDark
                                ? const Color(0xFF2E3330)
                                : const Color(0xFFE5E9E2),
                          ),
                          _AccountLinkRow(
                            icon: 'ic_settings_terms',
                            title: 'Terms of Service',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PolicyScreen(
                                    title: 'Terms of Service',
                                    isPrivacy: false,
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 24,
                            thickness: 1,
                            color: isDark
                                ? const Color(0xFF2E3330)
                                : const Color(0xFFE5E9E2),
                          ),
                          _AccountLinkRow(
                            icon: 'ic_settings_privacy',
                            title: 'Language',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LanguageScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 3: DANGER ZONE
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF3B1E22)
                              : const Color(0xFFFFEBEE),
                          width: 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Clear local data'),
                              content: const Text(
                                'This removes data stored on this device. Your Firebase account and cloud data are not deleted.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accentRed,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () async {
                                    final home = context.read<HomeCubit>();
                                    final profile = context
                                        .read<ProfileCubit>();
                                    final reminders = context
                                        .read<ReminderSettingsCubit>();
                                    final appearance = context
                                        .read<AppearanceSettingsCubit>();
                                    final language = context
                                        .read<LanguageCubit>();
                                    final theme = context.read<ThemeCubit>();
                                    await home.clearHistory();
                                    await reminders.resetInMemory();
                                    await profile.resetInMemory();
                                    await appearance.resetInMemory();
                                    await language.resetInMemory();
                                    await theme.resetInMemory();
                                    await LocalAccountRepository()
                                        .deleteAllLocalData();
                                    if (!ctx.mounted || !context.mounted) {
                                      return;
                                    }
                                    Navigator.pop(ctx);
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const OnboardingScreen(),
                                      ),
                                      (_) => false,
                                    );
                                  },
                                  child: const Text('Clear data'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const AppIcon(
                              'ic_delete_trash',
                              size: 20,
                              color: AppColors.accentRed,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Clear local data',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Action Button Container (Fixed Footer)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF2E5642)
                        : const Color(0xFF17201D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Changes saved')),
                    );
                    Navigator.maybePop(context);
                  },
                  child: const Text(
                    'Save changes',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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
}

class _AccountLinkRow extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;

  const _AccountLinkRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppIcon(icon, size: 20, color: colors.textSecondary),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
            AppIcon('ic_arrow_forward', size: 16, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
