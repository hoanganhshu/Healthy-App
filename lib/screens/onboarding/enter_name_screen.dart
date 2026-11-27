import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';

class EnterNameScreen extends StatefulWidget {
  final TextEditingController? controller;
  final VoidCallback? onContinue;
  final bool showBottomButton;

  const EnterNameScreen({
    super.key,
    this.controller,
    this.onContinue,
    this.showBottomButton = false,
  });

  @override
  State<EnterNameScreen> createState() => _EnterNameScreenState();
}

class _EnterNameScreenState extends State<EnterNameScreen> {
  late final TextEditingController _nameController;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _nameController = widget.controller!;
    } else {
      _nameController = TextEditingController(text: 'Enter your name');
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _nameController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F9);
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1C1C);
    final textSecondary = isDark ? const Color(0xFF9E9E9E) : const Color(0xFF5F5E5E);
    final inputBg = isDark ? const Color(0xFF1E2220) : const Color(0xFFF4F3F3);
    final dividerColor = isDark ? const Color(0xFF2E3330) : const Color(0xFFCFC4C5);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Eyebrow
              Text(
                "LET'S GET TO KNOW YOU",
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 12),

              // Headline
              Text(
                'What should we\ncall you?',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.6,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // Description
              SizedBox(
                width: 280,
                child: Text(
                  "We'll use your name to personalize your experience.",
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                    color: textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Input Field
              Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: inputBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 28,
                      color: textPrimary,
                    ),
                    const SizedBox(width: 16),
                    Container(
                      height: 32,
                      width: 1,
                      color: dividerColor,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter your name',
                          hintStyle: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: textSecondary,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Helper note below input
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'You can change this later in Profile.',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Security Hint above bottom
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Your name stays private.',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              if (widget.showBottomButton) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: widget.onContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : const Color(0xFF111827),
                      foregroundColor: isDark ? const Color(0xFF111827) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
