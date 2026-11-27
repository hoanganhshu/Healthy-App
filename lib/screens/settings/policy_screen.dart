import 'package:flutter/material.dart';

class PolicyScreen extends StatelessWidget {
  final String title;
  final bool isPrivacy;

  const PolicyScreen({
    super.key,
    this.title = 'Privacy Policy',
    this.isPrivacy = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF121212) : const Color(0xFFF7F4ED);
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF17201D);
    final textSecondary = isDark ? const Color(0xFF9E9E9E) : const Color(0xFF6E7772);
    final dividerColor = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E5E5);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last updated: November 2024',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (isPrivacy) ...[
                _buildSection(
                  '1. Information We Collect',
                  'We collect information to provide better services to our users. This includes information you provide directly, such as your profile details (age, height, weight, dietary goals), food logs, and health measurements.',
                  textPrimary,
                  textSecondary,
                ),
                _buildSection(
                  '2. How We Use Information',
                  'We use the information we collect to maintain and improve our calorie counting and nutrition coaching services, to develop new features, and to provide personalized nutrition recommendations.',
                  textPrimary,
                  textSecondary,
                ),
                _buildSection(
                  '3. Data Protection and Security',
                  'We work hard to protect our users from unauthorized access to or unauthorized alteration, disclosure, or destruction of information we hold. Your personal data is encrypted in transit and at rest.',
                  textPrimary,
                  textSecondary,
                ),
                _buildSection(
                  '4. Your Rights and Choices',
                  'You may access, update, or request deletion of your personal data at any time via the Account Settings in the Nutri AI app.',
                  textPrimary,
                  textSecondary,
                ),
              ] else ...[
                _buildSection(
                  '1. Acceptance of Terms',
                  'By accessing and using Nutri AI, you agree to be bound by these Terms of Service and all applicable laws and regulations.',
                  textPrimary,
                  textSecondary,
                ),
                _buildSection(
                  '2. Medical Disclaimer',
                  'Nutri AI is designed for nutritional guidance and fitness tracking purposes only. It is not intended to provide medical advice, diagnosis, or treatment. Always consult a qualified physician.',
                  textPrimary,
                  textSecondary,
                ),
                _buildSection(
                  '3. Subscriptions and Payments',
                  'Premium features are available through recurring subscription plans. You may cancel your subscription at any time via your Google Play account settings.',
                  textPrimary,
                  textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String heading, String body, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.5,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
