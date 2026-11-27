import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';

/// A compact, native Flutter equivalent of the profile detail activities in
/// the Android source.  Keeping these sections in one configurable screen
/// avoids the previous dead-end setting cards while retaining the source
/// app's card, stroke and spacing language.
class ProfileDetailScreen extends StatefulWidget {
  final ProfileDetailType type;

  const ProfileDetailScreen({super.key, required this.type});

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

enum ProfileDetailType { personal, goals, activity, appearance, account }

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  bool _switchValue = true;
  String _selected = 'Balanced';

  ({String title, String subtitle, String icon}) get _header => switch (widget.type) {
        ProfileDetailType.personal => (title: 'Personal details', subtitle: 'Body and personal preferences', icon: 'ic_gender_person'),
        ProfileDetailType.goals => (title: 'Goals & nutrition', subtitle: 'Calorie target and macro balance', icon: 'ic_bullseye'),
        ProfileDetailType.activity => (title: 'Activity & health', subtitle: 'Movement and health connections', icon: 'ic_favorite'),
        ProfileDetailType.appearance => (title: 'Appearance & data', subtitle: 'Display, units and your data', icon: 'ic_chart_macro'),
        ProfileDetailType.account => (title: 'Account', subtitle: 'Plan and privacy preferences', icon: 'ic_shield_verified'),
      };

  List<({String label, String value})> get _rows => switch (widget.type) {
        ProfileDetailType.personal => [(label: 'Name', value: 'hii'), (label: 'Sex', value: 'Not specified'), (label: 'Birthday', value: 'Add birthday'), (label: 'Height', value: 'Add height')],
        ProfileDetailType.goals => [(label: 'Daily calorie goal', value: '1,881 kcal'), (label: 'Current weight', value: '68.2 kg'), (label: 'Target weight', value: '65.0 kg'), (label: 'Weekly pace', value: '0.25 kg / week')],
        ProfileDetailType.activity => [(label: 'Activity level', value: 'Moderately active'), (label: 'Exercise calories', value: 'Included'), (label: 'Health Connect', value: 'Not connected')],
        ProfileDetailType.appearance => [(label: 'Theme', value: 'Use system setting'), (label: 'Weight unit', value: 'Kilograms'), (label: 'Energy unit', value: 'kcal'), (label: 'Export data', value: 'CSV')],
        ProfileDetailType.account => [(label: 'Plan', value: 'Free'), (label: 'Email', value: 'Not connected'), (label: 'Privacy policy', value: 'View policy'), (label: 'Delete account', value: 'Manage')],
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final header = _header;
    return Scaffold(
      backgroundColor: colors.bgHome,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 20, 12),
              child: Row(children: [
                IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  icon: AppIcon('ic_arrow_back', color: colors.textPrimary, size: 22),
                ),
                const Spacer(),
                Text('SAVE', style: AppTypography.caption.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w700, letterSpacing: .8)),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(color: AppColors.accentGreenLight, borderRadius: BorderRadius.circular(16)),
                    child: Center(child: AppIcon(header.icon, size: 25, color: AppColors.accentGreen)),
                  ),
                  const SizedBox(height: 18),
                  Text(header.title, style: AppTypography.display.copyWith(color: colors.textPrimary, fontSize: 27, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text(header.subtitle, style: AppTypography.body.copyWith(color: colors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 28),
                  Text('SETTINGS', style: AppTypography.overline.copyWith(color: colors.textSecondary, letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: colors.outlineWarm)),
                    child: Column(children: [
                      for (var i = 0; i < _rows.length; i++) ...[
                        _SettingRow(label: _rows[i].label, value: _rows[i].value),
                        if (i != _rows.length - 1) Divider(height: 1, indent: 18, endIndent: 18, color: colors.outlineWarm),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 24),
                  if (widget.type == ProfileDetailType.goals) ...[
                    Text('NUTRITION STYLE', style: AppTypography.overline.copyWith(color: colors.textSecondary, letterSpacing: 1.2)),
                    const SizedBox(height: 10),
                    for (final item in ['Balanced', 'Higher protein', 'Lower carb']) _ChoiceRow(value: item, selected: _selected == item, onTap: () => setState(() => _selected = item)),
                  ] else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(18)),
                      child: Row(children: [
                        Expanded(child: Text(widget.type == ProfileDetailType.account ? 'Keep my profile private' : 'Use this preference', style: AppTypography.body.copyWith(color: colors.textPrimary))),
                        Switch(value: _switchValue, activeThumbColor: Colors.white, activeTrackColor: AppColors.accentGreen, onChanged: (value) => setState(() => _switchValue = value)),
                      ]),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label, value;
  const _SettingRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(16), onTap: () {},
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17), child: Row(children: [
        Expanded(child: Text(label, style: AppTypography.body.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600))),
        Flexible(child: Text(value, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(color: colors.textSecondary))),
        const SizedBox(width: 8), AppIcon('ic_chevron_right', size: 18, color: colors.textSecondary),
      ])),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final String value; final bool selected; final VoidCallback onTap;
  const _ChoiceRow({required this.value, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: AnimatedContainer(
        duration: const Duration(milliseconds: 160), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(color: selected ? AppColors.accentGreenLight : colors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: selected ? AppColors.accentGreen : colors.outlineWarm)),
        child: Row(children: [Expanded(child: Text(value, style: AppTypography.body.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600))), if (selected) const AppIcon('ic_check', size: 20, color: AppColors.accentGreen)]),
      )),
    );
  }
}
