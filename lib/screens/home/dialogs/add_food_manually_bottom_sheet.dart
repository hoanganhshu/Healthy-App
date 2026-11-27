import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../models/meal_item.dart';

typedef AddFoodBottomSheet = AddFoodManuallyBottomSheet;

class AddFoodManuallyBottomSheet extends StatefulWidget {
  final ValueChanged<MealItem>? onMealAdded;

  const AddFoodManuallyBottomSheet({super.key, this.onMealAdded});

  static Future<void> show(
    BuildContext context, {
    ValueChanged<MealItem>? onMealAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddFoodManuallyBottomSheet(onMealAdded: onMealAdded),
    );
  }

  @override
  State<AddFoodManuallyBottomSheet> createState() =>
      _AddFoodManuallyBottomSheetState();
}

class _AddFoodManuallyBottomSheetState
    extends State<AddFoodManuallyBottomSheet> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();
  MealType? _mealType;
  String _portion = '1 serving';
  DateTime _dateTime = DateTime.now();
  XFile? _image;
  bool _saving = false;

  bool get _valid =>
      _nameController.text.trim().isNotEmpty &&
      (int.tryParse(_caloriesController.text) ?? 0) > 0 &&
      _mealType != null;

  Future<void> _save() async {
    if (!_valid || _saving || widget.onMealAdded == null) return;
    setState(() => _saving = true);
    String? imagePath;
    try {
      if (_image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final file = File(
          '${directory.path}/meal_${DateTime.now().microsecondsSinceEpoch}.jpg',
        );
        await file.writeAsBytes(await _image!.readAsBytes());
        imagePath = file.path;
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to save photo')));
      }
      return;
    }
    if (!mounted) return;
    int macro(TextEditingController controller) =>
        (double.tryParse(controller.text) ?? 0).toInt().clamp(0, 100000);
    widget.onMealAdded?.call(
      MealItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        calories: int.parse(_caloriesController.text),
        protein: macro(_proteinController),
        carbs: macro(_carbsController),
        fats: macro(_fatsController),
        time: DateFormat.jm().format(_dateTime),
        type: _mealType!,
        timestamp: _dateTime,
        portion: _portion,
        imagePath: imagePath,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _choosePhoto() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (mounted && image != null) setState(() => _image = image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to select photo')));
      }
    }
  }

  Future<void> _chooseDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _chooseMealType() async {
    final value = await showDialog<MealType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select meal type'),
        children: MealType.values
            .map(
              (type) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, type),
                child: Text(
                  '${type.name[0].toUpperCase()}${type.name.substring(1)}',
                ),
              ),
            )
            .toList(),
      ),
    );
    if (value != null && mounted) setState(() => _mealType = value);
  }

  Future<void> _choosePortion() async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select portion size'),
        children:
            [
                  '0.5 serving',
                  '1 serving',
                  '1.5 servings',
                  '2 servings',
                  '3 servings',
                ]
                .map(
                  (value) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, value),
                    child: Text(value),
                  ),
                )
                .toList(),
      ),
    );
    if (value != null && mounted) setState(() => _portion = value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 840,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 14),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: SvgPicture.asset(
                      'assets/icons/ic_arrow_back.svg',
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF111827),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Add food manually',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(width: 32),
              ],
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic Info Section: Add Photo & Meal Name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Add Photo Button
                      GestureDetector(
                        onTap: _choosePhoto,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: _image != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.file(
                                    File(_image!.path),
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/icons/ic_photo_add.svg',
                                      width: 32,
                                      height: 32,
                                      colorFilter: const ColorFilter.mode(
                                        Color(0xFF6B7280),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Add photo',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Meal Name Box
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 4, bottom: 8),
                              child: Text(
                                'MEAL NAME',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            Container(
                              height: 88,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: TextField(
                                controller: _nameController,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  color: Color(0xFF111827),
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'e.g. Chicken rice',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Nutrition Section
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'NUTRITION',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        // Calories Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Calories',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF111827),
                              ),
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: TextField(
                                    controller: _caloriesController,
                                    onChanged: (_) => setState(() {}),
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF111827),
                                    ),
                                    decoration: const InputDecoration(
                                      border: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFFD1D5DB),
                                        ),
                                      ),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFFD1D5DB),
                                        ),
                                      ),
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                      isDense: true,
                                      contentPadding: EdgeInsets.only(
                                        bottom: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'kcal',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE5E7EB),
                        ),
                        const SizedBox(height: 18),

                        // Macros Row: Protein, Carbs, Fat
                        Row(
                          children: [
                            // Protein
                            Expanded(
                              child: _buildMacroInput(
                                label: 'Protein',
                                controller: _proteinController,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 38,
                              color: const Color(0xFFE5E7EB),
                            ),
                            // Carbs
                            Expanded(
                              child: _buildMacroInput(
                                label: 'Carbs',
                                controller: _carbsController,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 38,
                              color: const Color(0xFFE5E7EB),
                            ),
                            // Fat
                            Expanded(
                              child: _buildMacroInput(
                                label: 'Fat',
                                controller: _fatsController,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Details Section
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'DETAILS',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),

                  _buildDetailRow(
                    iconAsset: 'assets/icons/ic_portion_size.svg',
                    title: 'Portion size',
                    subtitle: _portion,
                    onTap: _choosePortion,
                    showDivider: true,
                  ),
                  _buildDetailRow(
                    iconAsset: 'assets/icons/ic_meal_type.svg',
                    title: 'Meal type',
                    subtitle:
                        _mealType?.name ?? 'Breakfast, lunch, dinner or snack',
                    onTap: _chooseMealType,
                    showDivider: true,
                  ),
                  _buildDetailRow(
                    iconAsset: 'assets/icons/ic_date_time.svg',
                    title: 'Date & time',
                    subtitle: DateFormat.yMMMd().add_jm().format(_dateTime),
                    onTap: _chooseDateTime,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),

          // Bottom Action Area
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF3F4F6), width: 1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: _valid && !_saving ? _save : null,
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _valid
                          ? const Color(0xFF303031)
                          : const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Add meal',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _valid ? Colors.white : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Home Indicator
                Center(
                  child: Container(
                    width: 130,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInput({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                  decoration: const InputDecoration(
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6B7280)),
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.only(bottom: 2),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Text(
                  'g',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String iconAsset,
    required String title,
    required String subtitle,
    required bool showDivider,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  alignment: Alignment.centerLeft,
                  child: SvgPicture.asset(
                    iconAsset,
                    width: 24,
                    height: 24,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF6B7280),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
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
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
      ],
    );
  }
}
