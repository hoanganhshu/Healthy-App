import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/profile/presentation/profile_cubit.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController(text: '');
  final TextEditingController _emailController = TextEditingController(
    text: 'Linked account email',
  );
  final TextEditingController _noteController = TextEditingController();

  String _country = 'Select region';
  String _dob = 'Select date';
  String _gender = 'Select';
  DateTime? _birthDate;
  String _avatarPath = '';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final profile = context.read<ProfileCubit>().state;
      _nameController.text = profile.name;
      _avatarPath = profile.avatarPath;
      _noteController.text = profile.note;
      _country = profile.country.isEmpty ? 'Select region' : profile.country;
      _gender = profile.gender.isEmpty ? 'Select' : profile.gender;
      if (profile.birthDate != null) {
        _birthDate = profile.birthDate;
        _dob =
            '${profile.birthDate!.year}-${profile.birthDate!.month.toString().padLeft(2, '0')}-${profile.birthDate!.day.toString().padLeft(2, '0')}';
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<ProfileCubit>();
    await cubit.save(
      cubit.state.copyWith(
        name: _nameController.text.trim(),
        avatarPath: _avatarPath,
        note: _noteController.text.trim(),
        country: _country == 'Select region' ? '' : _country,
        gender: _gender == 'Select' ? '' : _gender,
        birthDate: _birthDate,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
    Navigator.pop(context);
  }

  Future<void> _changePhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final extension = image.path.split('.').last;
      final target = File(
        '${directory.path}${Platform.pathSeparator}profile_avatar_${DateTime.now().microsecondsSinceEpoch}.$extension',
      );
      await File(image.path).copy(target.path);
      if (mounted) setState(() => _avatarPath = target.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to save profile photo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFFAFAFA);
    final inputBg = isDark ? const Color(0xFF242725) : const Color(0xFFF3F3F3);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              height: 60,
              color: screenBg,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Edit profile',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: GestureDetector(
                        onTap: _save,
                        child: Text(
                          'Save',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: colors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Photo Avatar
                    Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 6),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF2E3230)
                                      : const Color(0xFFE5E5E5),
                                  shape: BoxShape.circle,
                                ),
                                child:
                                    _avatarPath.isNotEmpty &&
                                        File(_avatarPath).existsSync()
                                    ? ClipOval(
                                        child: Image.file(
                                          File(_avatarPath),
                                          width: 108,
                                          height: 108,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Center(
                                        child: Icon(
                                          Icons.person,
                                          size: 72,
                                          color: Color(0xFF999999),
                                        ),
                                      ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: colors.textPrimary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: screenBg,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.camera_alt,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _changePhoto,
                            child: Text(
                              'Change photo',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                color: colors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Section: Personal Information
                    Text(
                      'Personal information',
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keep your profile details up to date.',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Full Name Input Group
                    Row(
                      children: [
                        Text(
                          'Full name',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: colors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.textPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 20,
                            color: Color(0xFF666666),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                color: colors.textPrimary,
                                fontSize: 15,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Enter your full name',
                                hintStyle: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  color: Color(0xFF666666),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email Address Input Group
                    Text(
                      'Email address',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mail_outline,
                            size: 20,
                            color: Color(0xFF666666),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _emailController.text,
                              style: const TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                color: Color(0xFF666666),
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.lock_outline,
                            size: 18,
                            color: Color(0xFF666666),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Country or Region Group
                    Text(
                      'Country or region',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        color: colors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildSelectorRow(
                      value: _country,
                      icon: Icons.language,
                      inputBg: inputBg,
                      colors: colors,
                      onTap: _showCountryPicker,
                    ),
                    const SizedBox(height: 24),

                    // Date of Birth & Gender Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date of birth
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date of birth',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  color: colors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildSelectorRow(
                                value: _dob,
                                icon: Icons.calendar_today,
                                inputBg: inputBg,
                                colors: colors,
                                onTap: _showDobPicker,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Gender
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Gender',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  color: colors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildSelectorRow(
                                value: _gender,
                                icon: Icons.person_outline,
                                inputBg: inputBg,
                                colors: colors,
                                onTap: _showGenderPicker,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Personal Note Group
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Personal note',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: colors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: inputBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Optional',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.edit,
                                  size: 20,
                                  color: Color(0xFF666666),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 72,
                                  child: TextField(
                                    controller: _noteController,
                                    maxLines: null,
                                    maxLength: 120,
                                    onChanged: (_) => setState(() {}),
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      color: colors.textPrimary,
                                      fontSize: 15,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      hintText: 'A short note about you',
                                      hintStyle: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        color: Color(0xFF666666),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      counterText: '',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${_noteController.text.length} / 120',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                color: colors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Security Note
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Your information is private and secure.',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: colors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar (Fixed at bottom)
            Container(
              decoration: BoxDecoration(
                color: screenBg,
                border: Border(
                  top: BorderSide(
                    color: colors.outlineWarm.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 18),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF111111),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  onPressed: _save,
                  child: const Text(
                    'Save changes',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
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

  Widget _buildSelectorRow({
    required String value,
    required IconData icon,
    required Color inputBg,
    required dynamic colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: inputBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF666666)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  color: Color(0xFF666666),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF666666)),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker() {
    final countries = [
      'Vietnam VN',
      'United States US',
      'United Kingdom GB',
      'Japan JP',
      'Germany DE',
      'France FR',
    ];
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: countries
              .map(
                (c) => ListTile(
                  title: Text(c),
                  trailing: _country == c
                      ? const AppIcon('ic_check_new', size: 20)
                      : null,
                  onTap: () {
                    setState(() => _country = c);
                    Navigator.pop(ctx);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showGenderPicker() {
    final genders = ['Female', 'Male', 'Other'];
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: genders
              .map(
                (g) => ListTile(
                  title: Text(g),
                  trailing: _gender == g
                      ? const AppIcon('ic_check_new', size: 20)
                      : null,
                  onTap: () {
                    setState(() => _gender = g);
                    Navigator.pop(ctx);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showDobPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 10, 15),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _dob = '${picked.day} ${_monthName(picked.month)} ${picked.year}';
      });
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
