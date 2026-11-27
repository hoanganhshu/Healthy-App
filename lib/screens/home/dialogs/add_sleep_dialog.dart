import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../models/sleep_session.dart';

enum SleepType { night, nap, other }

class AddSleepDialog extends StatefulWidget {
  final int initialMinutes;
  final ValueChanged<int>? onSave;
  final void Function(DateTime date, int minutes)? onSaveForDate;
  final ValueChanged<SleepSession>? onSessionSaved;

  const AddSleepDialog({
    super.key,
    this.initialMinutes = 450, // 7h 30m
    this.onSave,
    this.onSaveForDate,
    this.onSessionSaved,
  });

  static Future<void> show(
    BuildContext context, {
    int initialMinutes = 450,
    ValueChanged<int>? onSave,
    void Function(DateTime date, int minutes)? onSaveForDate,
    ValueChanged<SleepSession>? onSessionSaved,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => Center(
        child: AddSleepDialog(
          initialMinutes: initialMinutes,
          onSave: onSave,
          onSaveForDate: onSaveForDate,
          onSessionSaved: onSessionSaved,
        ),
      ),
    );
  }

  @override
  State<AddSleepDialog> createState() => _AddSleepDialogState();
}

class _AddSleepDialogState extends State<AddSleepDialog> {
  int _selectedTab = 0; // 0 = Time range, 1 = Duration
  SleepType _selectedType = SleepType.night;
  TimeOfDay _bedtime = const TimeOfDay(hour: 23, minute: 30);
  TimeOfDay _wakeup = const TimeOfDay(hour: 7, minute: 0);
  DateTime _date = DateTime.now();
  int get _duration {
    final start = _bedtime.hour * 60 + _bedtime.minute;
    final end = _wakeup.hour * 60 + _wakeup.minute;
    if (start == end) return 0;
    return (end - start + 1440) % 1440;
  }

  DateTime get _end => DateTime(
    _date.year,
    _date.month,
    _date.day,
    _wakeup.hour,
    _wakeup.minute,
  );
  bool get _valid => _duration > 0 && !_end.isAfter(DateTime.now());
  DateTime get _start {
    final overnight =
        _bedtime.hour * 60 + _bedtime.minute >=
        _wakeup.hour * 60 + _wakeup.minute;
    return DateTime(
      _date.year,
      _date.month,
      _date.day - (overnight ? 1 : 0),
      _bedtime.hour,
      _bedtime.minute,
    );
  }

  Future<void> _pickTime(bool bedtime) async {
    final value = await showTimePicker(
      context: context,
      initialTime: bedtime ? _bedtime : _wakeup,
    );
    if (value != null && mounted) {
      setState(() {
        if (bedtime) {
          _bedtime = value;
        } else {
          _wakeup = value;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (value != null && mounted) setState(() => _date = value);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Add Sleep',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: Color(0xFF1C1C21),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Record a sleep session',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                // Moon Icon
                SvgPicture.asset(
                  'assets/icons/ic_sleep_moon_art.svg',
                  width: 52,
                  height: 52,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Segmented Control (Pill toggle)
            Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _selectedTab == 0
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedTab == 0
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Time range',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: _selectedTab == 0
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: _selectedTab == 0
                                ? const Color(0xFF1C1C21)
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _selectedTab == 1
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedTab == 1
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Duration',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: _selectedTab == 1
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: _selectedTab == 1
                                ? const Color(0xFF1C1C21)
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Date Selector Row
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_date_time.svg',
                      width: 22,
                      height: 22,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF6B7280),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Wake-up date: ${DateFormat.MMMd().format(_date)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1C1C21),
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      'assets/icons/ic_chevron_thin_right.svg',
                      width: 18,
                      height: 18,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF9CA3AF),
                        BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Time Inputs (Bedtime -> Next Day -> Wake-up)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Bedtime
                InkWell(
                  onTap: () => _pickTime(true),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BEDTIME',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _bedtime.format(context),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1C1C21),
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow Indicator with NEXT DAY
                Column(
                  children: [
                    SizedBox(
                      width: 60,
                      height: 12,
                      child: CustomPaint(
                        painter: _SleepArrowPainter(
                          color: const Color(0xFFF9DC5C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'NEXT DAY',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),

                // Wake-up
                InkWell(
                  onTap: () => _pickTime(false),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'WAKE-UP',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _wakeup.format(context),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1C1C21),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 18),

            // Type Selector
            const Text(
              'Type',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C21),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Night (Selected)
                GestureDetector(
                  onTap: () => setState(() => _selectedType = SleepType.night),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedType == SleepType.night
                          ? const Color(0xFFFEF4D5)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/ic_crescent_moon.svg',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Night',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _selectedType == SleepType.night
                                ? const Color(0xFF1C1C21)
                                : const Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Nap
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = SleepType.nap),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedType == SleepType.nap
                            ? const Color(0xFFFEF4D5)
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Nap',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: _selectedType == SleepType.nap
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: _selectedType == SleepType.nap
                              ? const Color(0xFF1C1C21)
                              : const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Other
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _selectedType = SleepType.other),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedType == SleepType.other
                            ? const Color(0xFFFEF4D5)
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Other',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: _selectedType == SleepType.other
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: _selectedType == SleepType.other
                              ? const Color(0xFF1C1C21)
                              : const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 18),

            // Summary Section
            Center(
              child: Column(
                children: [
                  const Text(
                    'SESSION DURATION',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _end.isAfter(DateTime.now())
                        ? 'Wake-up time must be in the past'
                        : '${_duration ~/ 60} hr ${_duration % 60} min',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: Color(0xFF1C1C21),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_selectedType.name} · Sleep session',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Status Message (No overlapping sessions)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border.symmetric(
                  horizontal: BorderSide(color: Color(0xFFF3F4F6), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFF739E73),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Saved for the wake-up date',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    if (!_valid) return;
                    widget.onSave?.call(_duration);
                    widget.onSaveForDate?.call(_date, _duration);
                    widget.onSessionSaved?.call(
                      SleepSession(
                        start: _start,
                        end: _end,
                        type: _selectedType.name,
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C21),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 13,
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepArrowPainter extends CustomPainter {
  final Color color;
  const _SleepArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final y = size.height / 2;
    // Horizontal line
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

    // Open arrowhead ->
    const arrowLen = 5.0;
    final path = Path()
      ..moveTo(size.width - arrowLen, y - arrowLen)
      ..lineTo(size.width, y)
      ..lineTo(size.width - arrowLen, y + arrowLen);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
