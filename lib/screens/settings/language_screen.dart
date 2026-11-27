import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../features/settings/presentation/cubit/language_cubit.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final List<Map<String, String>> _defaultLanguages = [
    {
      'code': 'vi',
      'name': 'Tiếng Việt',
      'native': 'Tiếng Việt',
      'flag': '🇻🇳',
    },
    {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇺🇸'},
  ];

  final List<Map<String, String>> _otherLanguages = [
    {'code': 'ar', 'name': 'Arabic', 'native': 'العربية', 'flag': '🇸🇦'},
    {'code': 'de', 'name': 'Deutsch', 'native': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'es', 'name': 'Español', 'native': 'Español', 'flag': '🇪🇸'},
    {'code': 'fr', 'name': 'Français', 'native': 'Français', 'flag': '🇫🇷'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'flag': '🇮🇳'},
    {
      'code': 'id',
      'name': 'Bahasa Indonesia',
      'native': 'Bahasa Indonesia',
      'flag': '🇮🇩',
    },
    {'code': 'it', 'name': 'Italiano', 'native': 'Italiano', 'flag': '🇮🇹'},
    {'code': 'ja', 'name': 'Japanese', 'native': '日本語', 'flag': '🇯🇵'},
    {'code': 'ko', 'name': 'Korean', 'native': '한국어', 'flag': '🇰🇷'},
    {'code': 'pt', 'name': 'Portuguese', 'native': 'Português', 'flag': '🇵🇹'},
    {'code': 'ru', 'name': 'Russian', 'native': 'Русский', 'flag': '🇷🇺'},
    {'code': 'th', 'name': 'Thai', 'native': 'ไทย', 'flag': '🇹🇭'},
    {'code': 'tr', 'name': 'Turkish', 'native': 'Türkçe', 'flag': '🇹🇷'},
    {'code': 'zh', 'name': 'Chinese', 'native': '简体中文', 'flag': '🇨🇳'},
  ];

  @override
  Widget build(BuildContext context) {
    final selectedCode = context.watch<LanguageCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF121212) : const Color(0xFFF7F4ED);
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF17201D);
    final textSecondary = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF6E7772);
    final dividerColor = isDark
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFE5E5E5);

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
          'Language',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentGreen,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Default Languages section
          _buildSectionHeader('Default languages', textSecondary),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: dividerColor),
            ),
            child: Column(
              children: _defaultLanguages.asMap().entries.map((entry) {
                final item = entry.value;
                final isLast = entry.key == _defaultLanguages.length - 1;
                return Column(
                  children: [
                    _buildLanguageRow(
                      item,
                      selectedCode,
                      textPrimary,
                      textSecondary,
                    ),
                    if (!isLast)
                      Divider(height: 1, indent: 56, color: dividerColor),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Other Languages section
          _buildSectionHeader('Other languages', textSecondary),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: dividerColor),
            ),
            child: Column(
              children: _otherLanguages.asMap().entries.map((entry) {
                final item = entry.value;
                final isLast = entry.key == _otherLanguages.length - 1;
                return Column(
                  children: [
                    _buildLanguageRow(
                      item,
                      selectedCode,
                      textPrimary,
                      textSecondary,
                    ),
                    if (!isLast)
                      Divider(height: 1, indent: 56, color: dividerColor),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildLanguageRow(
    Map<String, String> item,
    String selectedCode,
    Color textPrimary,
    Color textSecondary,
  ) {
    final code = item['code']!;
    final isSelected = selectedCode == code;

    return InkWell(
      onTap: () => context.read<LanguageCubit>().select(code),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Text(item['flag'] ?? '', style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name']!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    item['native']!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.accentGreen
                      : textSecondary.withValues(alpha: 0.4),
                  width: 2,
                ),
                color: isSelected ? AppColors.accentGreen : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
