import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _selectedPlan = 0; // 0: Annual, 1: Monthly

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2220) : Colors.white;
    final selectedAnnualBg = isDark
        ? const Color(0xFF2E2C1E)
        : const Color(0xFFFFF9C4).withValues(alpha: 0.35);
    final outlineColor = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFCFC4C5);
    const checkGreen = Color(0xFF2E7D32);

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
                        Icons.close,
                        size: 24,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Purchase restoration is unavailable until a billing provider is configured.',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Restore',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  children: [
                    // Hero Section
                    Text(
                      'YOUR PERSONAL PLAN',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 260,
                      child: Text(
                        'Make progress easier every day',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: colors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Unlock tools designed around your goals.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Feature Highlights Row (3 columns)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildFeatureCol(
                          icon: Icons.restaurant,
                          iconColor: const Color(0xFF2E7D32),
                          bgColor: const Color(0xFFE8F5E9),
                          label: 'AI meal\nanalysis',
                          colors: colors,
                        ),
                        _buildFeatureCol(
                          icon: Icons.track_changes,
                          iconColor: const Color(0xFF1565C0),
                          bgColor: const Color(0xFFE3F2FD),
                          label: 'Personal\ntargets',
                          colors: colors,
                        ),
                        _buildFeatureCol(
                          icon: Icons.trending_up,
                          iconColor: const Color(0xFF7B1FA2),
                          bgColor: const Color(0xFFF3E5F5),
                          label: 'Progress\ninsights',
                          colors: colors,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Subscription Cards
                    // Card 1: Annual Plan
                    GestureDetector(
                      onTap: () => setState(() => _selectedPlan = 0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedPlan == 0 ? selectedAnnualBg : cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedPlan == 0
                                ? colors.textPrimary
                                : outlineColor,
                            width: _selectedPlan == 0 ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Annual plan',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD54F),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: const Text(
                                        'BEST VALUE',
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontFamily,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '\$39.99 per year',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 14,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '~\$3.33/month - Save 50%',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _selectedPlan == 0
                                    ? colors.textPrimary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _selectedPlan == 0
                                      ? colors.textPrimary
                                      : outlineColor,
                                  width: 2,
                                ),
                              ),
                              child: _selectedPlan == 0
                                  ? const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Card 2: Monthly Plan
                    GestureDetector(
                      onTap: () => setState(() => _selectedPlan = 1),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedPlan == 1 ? selectedAnnualBg : cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedPlan == 1
                                ? colors.textPrimary
                                : outlineColor,
                            width: _selectedPlan == 1 ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Monthly',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '\$7.99/month',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 14,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _selectedPlan == 1
                                    ? colors.textPrimary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _selectedPlan == 1
                                      ? colors.textPrimary
                                      : outlineColor,
                                  width: 2,
                                ),
                              ),
                              child: _selectedPlan == 1
                                  ? const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Feature Checklist
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        children: [
                          _buildCheckItem(
                            'AI-powered meal analysis',
                            checkGreen,
                            colors,
                          ),
                          const SizedBox(height: 8),
                          _buildCheckItem(
                            'Targets tailored to your body',
                            checkGreen,
                            colors,
                          ),
                          const SizedBox(height: 8),
                          _buildCheckItem(
                            'Clear weekly progress insights',
                            checkGreen,
                            colors,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Security Note
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 15,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Cancel anytime - Secure Google Play payment',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Action Buttons
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.textPrimary,
                          foregroundColor: isDark
                              ? const Color(0xFF141715)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Purchases are unavailable until a billing provider is configured.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Start my plan',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Continue with limited access
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        child: Text(
                          'Continue with limited access',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Footer Links
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Terms',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Privacy',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCol({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required dynamic colors,
  }) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Center(child: Icon(icon, size: 24, color: iconColor)),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.textPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckItem(String text, Color checkColor, dynamic colors) {
    return Row(
      children: [
        Icon(Icons.check, size: 18, color: checkColor),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
