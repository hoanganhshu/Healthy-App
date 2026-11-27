import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';

import 'chat_screen.dart';
import '../home/camera_screen.dart';
import 'widgets/chat_history_sheet.dart';

class AskAndAnalyzeScreen extends StatelessWidget {
  const AskAndAnalyzeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final log = context.watch<HomeCubit>().state.currentLog;
    final profile = context.watch<ProfileCubit>().state;
    final proteinGoal =
        profile.proteinOverride ?? profile.planAt(DateTime.now()).protein;
    final bgColor = isDark ? const Color(0xFF141515) : const Color(0xFFF9F9F9);
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1C1C);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF4C4546);
    final borderColor = isDark
        ? const Color(0xFF2C2E2E)
        : const Color(0xFFE2E2E2);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top App Bar
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border(
                    bottom: BorderSide(color: borderColor, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: Icon(
                        Icons.arrow_back,
                        color: textPrimary,
                        size: 24,
                      ),
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                    Text(
                      'Ask & Analyze',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: Icon(Icons.history, color: textPrimary, size: 24),
                      onPressed: () => ChatHistorySheet.show(context),
                    ),
                  ],
                ),
              ),

              // Body Content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daily Stats Section
                    Text(
                      'TODAY',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            value: '${log.remainingCalories}',
                            label: 'KCAL LEFT',
                            bgColor: isDark
                                ? const Color(0xFF1D2833)
                                : const Color(0xFFEFF6FF),
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatTile(
                            value:
                                '${(proteinGoal - log.consumedProtein).clamp(0, proteinGoal)}g',
                            label: 'PROTEIN',
                            bgColor: isDark
                                ? const Color(0xFF1E2D24)
                                : const Color(0xFFF0FDF4),
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatTile(
                            value: '${log.burnedCalories}',
                            label: 'ACTIVE',
                            bgColor: isDark
                                ? const Color(0xFF2E261A)
                                : const Color(0xFFFFFBEB),
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Using your diary data',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Hero Section
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A1C1C),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.auto_awesome,
                              color: isDark
                                  ? const Color(0xFF1A1C1C)
                                  : Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'NUTRITION COACH',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'What can I help you understand?',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ask about your meals, calories, macros or progress.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Quick Prompts Section
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: textSecondary,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'START HERE',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Choose a prompt or ask your own question below.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Try asking',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPromptButton(
                      context: context,
                      label: 'What should I eat next?',
                      hasArrow: true,
                      textPrimary: textPrimary,
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 10),
                    _buildPromptButton(
                      context: context,
                      label: 'Is this meal balanced?',
                      textPrimary: textPrimary,
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 10),
                    _buildPromptButton(
                      context: context,
                      label: 'Help me reach 58 g protein',
                      textPrimary: textPrimary,
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 10),
                    _buildPromptButton(
                      context: context,
                      label: 'Explain my calorie target',
                      textPrimary: textPrimary,
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 24),

                    // Analyze Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF222424) : Colors.black,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.center_focus_strong,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Analyze a meal',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Snap a photo for calories and macros',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        color: Colors.white.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 140,
                            height: 42,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CameraScreen(),
                                ),
                              ),
                              child: const Text(
                                'Add photo',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Bottom Input Capsule
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF222424)
                            : const Color(0xFFEEEEEE),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: textSecondary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ask your nutrition coach...',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                color: textSecondary,
                              ),
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: Icon(
                              Icons.photo_camera_outlined,
                              color: textSecondary,
                              size: 22,
                            ),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CameraScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white : Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.send,
                                size: 16,
                                color: isDark ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required String value,
    required String label,
    required Color bgColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptButton({
    required BuildContext context,
    required String label,
    required Color textPrimary,
    required Color bgColor,
    bool hasArrow = false,
  }) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ChatScreen(showBackButton: true, initialPrompt: label),
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: const Color(0xFF7E7576), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
            if (hasArrow)
              Icon(Icons.arrow_forward, size: 18, color: textPrimary)
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
