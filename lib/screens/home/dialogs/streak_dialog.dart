import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StreakDialog extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final VoidCallback? onClose;

  const StreakDialog({
    super.key,
    this.currentStreak = 10,
    this.longestStreak = 30,
    this.onClose,
  });

  static Future<void> show(
    BuildContext context, {
    int currentStreak = 10,
    int longestStreak = 30,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => Center(
        child: StreakDialog(
          currentStreak: currentStreak,
          longestStreak: longestStreak,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Container(
        width: 320,
        height: 496,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Close Button
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: onClose ?? () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(
                    'assets/icons/ic_close.svg',
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF767676),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),

            // Main Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Hero Icon with Halo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFEDD5).withValues(alpha: 0.8),
                          spreadRadius: 6,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/icons/ic_flame_streak_solid.svg',
                      width: 42,
                      height: 42,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFFFF5C28),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Header Badge
                  const Text(
                    'MILESTONE UNLOCKED',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Color(0xFFFF5C28),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$currentStreak-day streak',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF000000),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$currentStreak',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 70,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      letterSpacing: -2,
                      color: Color(0xFF000000),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'days in a row',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF000000),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Stats Cards Row
                  Row(
                    children: [
                      // Current streak card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Current streak',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF767676),
                                ),
                              ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    color: Color(0xFF000000),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '$currentStreak ',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: 'days',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Longest streak card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Longest streak',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF767676),
                                ),
                              ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    color: Color(0xFF000000),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '$longestStreak ',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: 'days',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Timeline Milestone Nodes
                  _buildTimeline(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(BuildContext context) {
    const milestones = [3, 10, 30, 100, 365];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: milestones.map((m) {
          final isCurrent = (m == currentStreak);
          final isPassed = (m < currentStreak);

          if (isCurrent) {
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Flame icon above current node
                Positioned(
                  top: -22,
                  child: SvgPicture.asset(
                    'assets/icons/ic_flame_indicator_small.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFFFF5C28),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                // Current node with accent ring
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFFF5C28),
                        spreadRadius: 2,
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$m',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          }

          return Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPassed ? Colors.black : const Color(0xFFEEEEEE),
            ),
            alignment: Alignment.center,
            child: Text(
              '$m',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: isPassed ? FontWeight.w700 : FontWeight.w500,
                color: isPassed ? Colors.white : const Color(0xFF767676),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
