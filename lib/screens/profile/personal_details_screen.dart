import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../features/profile/presentation/profile_cubit.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

class PersonalDetailsScreen extends StatefulWidget {
  final ui.Image? preloadedAvatar;
  const PersonalDetailsScreen({super.key, this.preloadedAvatar});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  String _name = '';
  String _gender = 'Female';
  String _dob = '24 May';
  String _height = '168 cm';
  String _weight = '72.4 kg';
  String _activityLevel = 'Moderately active';
  String _units = 'Metric';
  DateTime? _birthDate;
  double _heightCm = 170, _weightKg = 70;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final profile = context.read<ProfileCubit>().state;
    _name = profile.name;
    _gender = profile.gender;
    _birthDate = profile.birthDate;
    _heightCm = profile.heightCm;
    _weightKg = profile.weightKg;
    _activityLevel = profile.activity;
    _units = profile.units;
    _refreshLabels();
    _initialized = true;
  }

  void _refreshLabels() {
    _dob = _birthDate == null
        ? 'Select date'
        : DateFormat.yMMMd().format(_birthDate!);
    _height = _units == 'Imperial'
        ? '${(_heightCm / 2.54).toStringAsFixed(1)} in'
        : '${_heightCm.toStringAsFixed(0)} cm';
    _weight = _units == 'Imperial'
        ? '${(_weightKg * 2.20462).toStringAsFixed(1)} lbs'
        : '${_weightKg.toStringAsFixed(1)} kg';
  }

  Future<void> _save() async {
    final cubit = context.read<ProfileCubit>();
    final weightChanged = _weightKg != cubit.state.weightKg;
    try {
      await cubit.save(
        cubit.state.copyWith(
          gender: _gender,
          birthDate: _birthDate,
          heightCm: _heightCm,
          weightKg: _weightKg,
          activity: _activityLevel,
          units: _units,
        ),
      );
      if (weightChanged) await cubit.logWeight(DateTime.now(), _weightKg);
      if (mounted) Navigator.maybePop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to save profile')));
      }
    }
  }

  Future<void> _choose(
    String title,
    List<String> values,
    ValueChanged<String> onSelected,
  ) async {
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: values
            .map(
              (v) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, v),
                child: Text(v),
              ),
            )
            .toList(),
      ),
    );
    if (value != null && mounted) {
      setState(() {
        onSelected(value);
        _refreshLabels();
      });
    }
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1995, 10, 15),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 13, now.month, now.day),
    );
    if (value != null && mounted) {
      setState(() {
        _birthDate = value;
        _refreshLabels();
      });
    }
  }

  Future<void> _chooseNumber(bool height) async {
    final controller = TextEditingController(
      text: (height ? _heightCm : _weightKg).toStringAsFixed(1),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(height ? 'Height (cm)' : 'Weight (kg)'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final n = double.tryParse(controller.text);
              if (n != null &&
                  n >= (height ? 100 : 25) &&
                  n <= (height ? 250 : 350)) {
                Navigator.pop(ctx, n);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && mounted) {
      setState(() {
        if (height) {
          _heightCm = value;
        } else {
          _weightKg = value;
        }
        _refreshLabels();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFFAFAF8);
    final cardBg = isDark ? const Color(0xFF1E2220) : const Color(0xFFF3F3F3);
    final circleBg = isDark ? const Color(0xFF262A28) : const Color(0xFFFAFAF8);
    final borderSub = isDark
        ? const Color(0xFF333835)
        : const Color(0xFFE5E5E5);
    final textSub = isDark ? const Color(0xFF9E9E9E) : const Color(0xFF6B6B6B);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: screenBg,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 44,
                      height: 44,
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
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                  GestureDetector(
                    onTap: _save,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: colors.textPrimary,
                          fontSize: 15,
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Page Title
                    Text(
                      'Personal details',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your body and lifestyle information',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: textSub,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // User Profile Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: widget.preloadedAvatar != null
                                  ? RawImage(
                                      image: widget.preloadedAvatar!,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      'assets/images/alex_avatar.png',
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => Container(
                                            color: AppColors.accentGreen
                                                .withValues(alpha: 0.2),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'AM',
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.fontFamily,
                                                color: AppColors.accentGreen,
                                                fontSize: 22,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _name,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    color: colors.textPrimary,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Your body and lifestyle information',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    color: textSub,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.textPrimary,
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Edit',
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
                    const SizedBox(height: 24),

                    // BODY SECTION
                    Text(
                      'Body',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          // Row 1: Gender | Date of birth
                          Row(
                            children: [
                              Expanded(
                                child: _buildBodyCell(
                                  icon: Icon(
                                    Icons.female,
                                    size: 24,
                                    color: textSub,
                                  ),
                                  label: 'Gender',
                                  value: _gender,
                                  textSub: textSub,
                                  borderSub: borderSub,
                                  circleBg: circleBg,
                                  colors: colors,
                                  onEdit: () => _choose('Gender', [
                                    'Female',
                                    'Male',
                                    'Other',
                                  ], (v) => _gender = v),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buildBodyCell(
                                  icon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 20,
                                    color: textSub,
                                  ),
                                  label: 'Date of birth',
                                  value: _dob,
                                  textSub: textSub,
                                  borderSub: borderSub,
                                  circleBg: circleBg,
                                  colors: colors,
                                  onEdit: _chooseDate,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          // Row 2: Height | Current weight
                          Row(
                            children: [
                              Expanded(
                                child: _buildBodyCell(
                                  icon: RotatedBox(
                                    quarterTurns: 1,
                                    child: Icon(
                                      Icons.straighten_outlined,
                                      size: 22,
                                      color: textSub,
                                    ),
                                  ),
                                  label: 'Height',
                                  value: _height,
                                  textSub: textSub,
                                  borderSub: borderSub,
                                  circleBg: circleBg,
                                  colors: colors,
                                  onEdit: () => _chooseNumber(true),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buildBodyCell(
                                  icon: ScaleSvgIcon(color: textSub, size: 22),
                                  label: 'Current weight',
                                  value: _weight,
                                  textSub: textSub,
                                  borderSub: borderSub,
                                  circleBg: circleBg,
                                  colors: colors,
                                  onEdit: () => _chooseNumber(false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // LIFESTYLE SECTION
                    Text(
                      'Lifestyle',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Activity Level Tile
                    _buildLifestyleTile(
                      icon: Icon(
                        Icons.directions_run,
                        size: 24,
                        color: textSub,
                      ),
                      label: 'Activity level',
                      value: _activityLevel,
                      caption: 'Exercise 3–5 days a week',
                      cardBg: cardBg,
                      circleBg: circleBg,
                      borderSub: borderSub,
                      textSub: textSub,
                      colors: colors,
                      onTap: () => _choose('Activity level', [
                        'I don’t work out',
                        '1–2 times per week',
                        '3–4 times per week',
                        '5+ times per week',
                      ], (v) => _activityLevel = v),
                    ),
                    const SizedBox(height: 12),

                    // Units Tile
                    _buildLifestyleTile(
                      icon: RotatedBox(
                        quarterTurns: 1,
                        child: Icon(
                          Icons.straighten_outlined,
                          size: 24,
                          color: textSub,
                        ),
                      ),
                      label: 'Units',
                      value: _units,
                      caption: 'kg · cm',
                      cardBg: cardBg,
                      circleBg: circleBg,
                      borderSub: borderSub,
                      textSub: textSub,
                      colors: colors,
                      onTap: () => _choose('Units', [
                        'Metric',
                        'Imperial',
                      ], (v) => _units = v),
                    ),
                    const SizedBox(height: 16),

                    // Info Note
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, size: 18, color: textSub),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Accurate details help tailor your calorie and nutrition goals.',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: textSub,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Save changes button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.textPrimary,
                          foregroundColor: isDark
                              ? const Color(0xFF141715)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _save,
                        child: Text(
                          'Save changes',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyCell({
    required Widget icon,
    required String label,
    required String value,
    required Color textSub,
    required Color borderSub,
    required Color circleBg,
    required dynamic colors,
    required VoidCallback onEdit,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: SizedBox(width: 22, height: 22, child: Center(child: icon)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  color: textSub,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  color: colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleBg,
              border: Border.all(color: borderSub, width: 1),
            ),
            child: Center(
              child: Icon(
                Icons.edit_outlined,
                size: 16,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLifestyleTile({
    required Widget icon,
    required String label,
    required String value,
    required String caption,
    required Color cardBg,
    required Color circleBg,
    required Color borderSub,
    required Color textSub,
    required dynamic colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
              ),
              child: Center(child: icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: textSub,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: colors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    caption,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: textSub,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderSub, width: 1),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScaleSvgIcon extends StatelessWidget {
  final Color color;
  final double size;
  const ScaleSvgIcon({super.key, required this.color, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ScaleSvgPainter(color: color),
    );
  }
}

class _ScaleSvgPainter extends CustomPainter {
  final Color color;
  _ScaleSvgPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final scaleX = size.width / 24;
    final scaleY = size.height / 24;
    canvas.scale(scaleX, scaleY);

    // rect x=4 y=5 w=16 h=14 rx=3
    final rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(4, 5, 16, 14),
      const Radius.circular(3),
    );
    canvas.drawRRect(rrect, paint);

    // dial line
    canvas.drawLine(const Offset(8, 9), const Offset(16, 9), paint);
    // pointer
    canvas.drawLine(const Offset(12, 9), const Offset(12, 11), paint);
  }

  @override
  bool shouldRepaint(covariant _ScaleSvgPainter oldDelegate) =>
      oldDelegate.color != color;
}
