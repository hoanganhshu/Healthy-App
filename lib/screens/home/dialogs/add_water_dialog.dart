import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AddWaterDialog extends StatefulWidget {
  final ValueChanged<int>? onSave;
  final int initialAmount;

  const AddWaterDialog({super.key, this.onSave, this.initialAmount = 500});

  static Future<void> show(
    BuildContext context, {
    ValueChanged<int>? onSave,
    int initialAmount = 500,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => Center(
        child: AddWaterDialog(onSave: onSave, initialAmount: initialAmount),
      ),
    );
  }

  @override
  State<AddWaterDialog> createState() => _AddWaterDialogState();
}

class _AddWaterDialogState extends State<AddWaterDialog> {
  late final TextEditingController _controller;
  late int _selectedAmount;
  bool _isOz = false;

  @override
  void initState() {
    super.initState();
    _selectedAmount = widget.initialAmount;
    _controller = TextEditingController(text: '$_selectedAmount');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSelectAmount(int amount) {
    setState(() {
      _selectedAmount = amount;
      _controller.text = '${_isOz ? (amount / 29.5735).round() : amount}';
    });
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
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 40,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              children: [
                // Icon Container
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F1FF),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    'assets/icons/ic_water_cup_stitch.svg',
                    width: 28,
                    height: 32,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF1D6EF7),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Water',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'How much water did you drink?',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Amount Input Container
            Container(
              height: 74,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1D6EF7), width: 2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        final parsed = int.tryParse(val) ?? 0;
                        setState(
                          () => _selectedAmount = _isOz
                              ? (parsed * 29.5735).round()
                              : parsed,
                        );
                      },
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),

                  // Unit Selector Pill
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isOz = !_isOz;
                        _controller.text =
                            '${_isOz ? (_selectedAmount / 29.5735).round() : _selectedAmount}';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F1FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isOz ? 'oz' : 'ml',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1D6EF7),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SvgPicture.asset(
                            'assets/icons/ic_chevron_down_water.svg',
                            width: 14,
                            height: 8,
                            colorFilter: const ColorFilter.mode(
                              Color(0xFF1D6EF7),
                              BlendMode.srcIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // Quick Amount Label
            const Text(
              'Quick amount',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),

            const SizedBox(height: 14),

            // 2x2 Grid of Quick Amounts
            Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildQuickButton(250)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildQuickButton(500)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildQuickButton(750)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildQuickButton(1000)),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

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
                        fontSize: 16.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1D6EF7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    final raw = int.tryParse(_controller.text) ?? 0;
                    final amount = _isOz ? (raw * 29.5735).round() : raw;
                    if (amount < 1 || amount > 10000) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter an amount between 1 and 10,000 ml',
                          ),
                        ),
                      );
                      return;
                    }
                    widget.onSave?.call(amount);
                    Navigator.of(context).pop();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D6EF7),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1D6EF7).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w500,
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

  Widget _buildQuickButton(int amount) {
    final isSelected = (_selectedAmount - amount).abs() < 20;

    return GestureDetector(
      onTap: () => _onSelectAmount(amount),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1D6EF7) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1D6EF7)
                : const Color(0xFFD1D5DB),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF1D6EF7).withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          _isOz ? '${(amount / 29.5735).round()} oz' : '$amount ml',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16.5,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF111827),
          ),
        ),
      ),
    );
  }
}
