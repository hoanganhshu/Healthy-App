import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import 'chat_screen.dart';

typedef CoachTabScreen = CoachAiScreen;

class CoachAiScreen extends StatelessWidget {
  final ui.Image? preloadedIllustration;

  const CoachAiScreen({super.key, this.preloadedIllustration});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121413) : const Color(0xFFFBFBFB);
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1C1C);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF4C4546);
    final profile = context.watch<ProfileCubit>().state;
    final log = context.watch<HomeCubit>().state.currentLog;
    final plan = profile.planAt(DateTime.now());
    final calorieGoal = profile.calorieGoalAt(DateTime.now());
    final remainingCalories = (calorieGoal - log.consumedCalories).clamp(
      0,
      calorieGoal,
    );
    final proteinGoal = profile.proteinOverride ?? plan.protein;
    final remainingProtein = (proteinGoal - log.consumedProtein).clamp(
      0,
      proteinGoal,
    );
    final activeGoal = profile.activeCaloriesGoal;
    final greetingName = profile.name.trim().isEmpty
        ? 'bạn'
        : profile.name.trim();
    final activeProgress = activeGoal == 0
        ? 0.0
        : (log.burnedCalories / activeGoal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: bgColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    icon: Icon(Icons.arrow_back, color: textPrimary, size: 24),
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  Text(
                    'AI COACH',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: textPrimary,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    icon: Icon(Icons.tune, color: textPrimary, size: 24),
                    onPressed: () {},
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
                      'MONDAY • DAILY BRIEF',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chào buổi sáng, $greetingName',
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bạn đang duy trì nhịp độ rất tốt.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Insight Section Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E2420)
                            : const Color(0xFFF8F5EF),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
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
                                    size: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "TODAY'S INSIGHT",
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Lượng calo vẫn đang đi đúng hướng.\nThêm ${remainingProtein}g protein để hoàn thành mục tiêu ngày.',
                            style: TextStyle(
                              fontFamily: 'Playfair Display',
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  showBackButton: true,
                                  initialPrompt:
                                      'Tại sao tôi cần thêm ${remainingProtein}g protein để hoàn thành mục tiêu ngày?',
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tại sao? ',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 16,
                                  color: textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Metrics Dashboard Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E2020)
                            : const Color(0xFFF4F3F3),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildMetricCol(
                              label: 'Calories',
                              value: '$remainingCalories',
                              subtitle: 'left',
                              progress: calorieGoal == 0
                                  ? 0
                                  : remainingCalories / calorieGoal,
                              barColor: const Color(0xFF60A5FA),
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCol(
                              label: 'Protein',
                              value: '$remainingProtein g',
                              subtitle: 'left',
                              progress: proteinGoal == 0
                                  ? 0
                                  : remainingProtein / proteinGoal,
                              barColor: const Color(0xFF4ADE80),
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCol(
                              label: 'Active',
                              value: '${log.burnedCalories}',
                              subtitle: 'of $activeGoal',
                              progress: activeProgress,
                              barColor: const Color(0xFFFB923C),
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Grid ("Ask your coach")
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        'Ask your coach',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            icon: Icons.chat_bubble_outline,
                            title: 'Hỏi bất cứ điều gì',
                            bgColor: isDark
                                ? const Color(0xFF262828)
                                : const Color(0xFFE8E8E8),
                            textPrimary: textPrimary,
                            prompt: '',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            icon: Icons.restaurant,
                            title: 'Phân tích bữa ăn',
                            bgColor: isDark
                                ? const Color(0xFF1D2833)
                                : const Color(0xFFEFF6FF),
                            textPrimary: textPrimary,
                            prompt: 'Phân tích bữa ăn gần đây của tôi',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            icon: Icons.bar_chart,
                            title: 'Xem lại ngày',
                            bgColor: isDark
                                ? const Color(0xFF1E2D24)
                                : const Color(0xFFF0FDF4),
                            textPrimary: textPrimary,
                            prompt: 'Xem lại dinh dưỡng trong ngày của tôi',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            icon: Icons.shopping_basket_outlined,
                            title: 'Tôi nên ăn gì tiếp theo?',
                            bgColor: isDark
                                ? const Color(0xFF2D261E)
                                : const Color(0xFFFFF7ED),
                            textPrimary: textPrimary,
                            prompt: 'Tôi nên ăn gì tiếp theo để đúng mục tiêu?',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Next Step Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF202220)
                            : const Color(0xFFF2F0EB),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'NEXT STEP',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                        color: textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Bữa tối giàu protein',
                                      style: TextStyle(
                                        fontFamily: 'Playfair Display',
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Chọn một bữa ăn dưới $remainingCalories kcal.',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              ClipOval(
                                child: Container(
                                  width: 88,
                                  height: 88,
                                  color: const Color(0xFFF2EDE1),
                                  child: preloadedIllustration != null
                                      ? RawImage(
                                          image: preloadedIllustration,
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          'assets/images/coach_meal_illustration.png',
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => const SizedBox(),
                                        ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark
                                    ? const Color(0xFF3F4242)
                                    : const Color(0xFF5F5E5E),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    showBackButton: true,
                                    initialPrompt:
                                        'Gợi ý ý tưởng món ăn bữa tối giàu protein dưới $remainingCalories kcal',
                                  ),
                                ),
                              ),
                              child: const Text(
                                'Lấy ý tưởng món ăn',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Footer Prompt
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const ChatScreen(showBackButton: true),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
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
                                'Còn điều gì khác trong tâm trí bạn không?',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward,
                              color: textSecondary,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildMetricCol({
    required String label,
    required String value,
    required String subtitle,
    required double progress,
    required Color barColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Container(
            height: 4,
            width: double.infinity,
            color: const Color(0xFFE8E8E8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                child: Container(color: barColor),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color bgColor,
    required Color textPrimary,
    required String prompt,
  }) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            showBackButton: true,
            initialPrompt: prompt.isNotEmpty ? prompt : null,
          ),
        ),
      ),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, color: textPrimary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
