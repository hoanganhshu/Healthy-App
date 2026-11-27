import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../models/meal_item.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../services/barcode_product_repository.dart';
import '../../features/home/data/food_analysis_repository.dart';

import 'package:path_provider/path_provider.dart';

typedef MealResultScreen = ResultScreen;

class ResultScreen extends StatefulWidget {
  final String? imagePath;
  final String? barcodeValue;
  final ui.Image? preloadedImage;
  final MealItem? initialMeal;
  const ResultScreen({
    super.key,
    this.imagePath,
    this.barcodeValue,
    this.preloadedImage,
    this.initialMeal,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int _servings = 1;
  String _mealType = 'Lunch';
  BarcodeProduct? _barcodeProduct;
  bool _loadingBarcode = false;
  String? _analysisError;
  late final TextEditingController _name;
  DateTime _mealTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    final meal = widget.initialMeal;
    _name = TextEditingController(text: meal?.name);
    if (meal != null) {
      _mealTime = meal.timestamp ?? DateTime.now();
      _barcodeProduct = BarcodeProduct(
        barcode: '',
        name: meal.name,
        servingLabel: meal.portion ?? '1 serving',
        calories: meal.calories,
        protein: meal.protein,
        carbs: meal.carbs,
        fats: meal.fats,
      );
      _mealType =
          '${meal.type.name[0].toUpperCase()}${meal.type.name.substring(1)}';
    }
    if (widget.barcodeValue != null) _loadBarcode();
    if (widget.imagePath != null && meal == null) _analyzePhoto();
  }

  Future<void> _analyzePhoto() async {
    setState(() {
      _loadingBarcode = true;
      _analysisError = null;
    });
    try {
      final product = await FoodAnalysisRepository().analyze(widget.imagePath!);
      if (!mounted) return;
      setState(() {
        _barcodeProduct = product;
        _name.text = product.name;
        _loadingBarcode = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingBarcode = false;
        _analysisError = 'Could not analyze the photo. Check your connection and AI configuration, then retry.';
      });
    }
  }

  Future<void> _loadBarcode() async {
    setState(() => _loadingBarcode = true);
    final product = await BarcodeProductRepository().find(widget.barcodeValue!);
    if (!mounted) return;
    setState(() {
      _barcodeProduct = product;
      _loadingBarcode = false;
      if (product != null) _name.text = product.name;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseCalories = _barcodeProduct?.calories ?? 0;
    final calories = baseCalories * _servings;
    final currentLog = context.watch<HomeCubit>().state.currentLog;
    final remainingCalories = currentLog.remainingCalories;
    final calorieProgress = currentLog.goalCalories <= 0
        ? 0.0
        : ((currentLog.consumedCalories + calories) / currentLog.goalCalories)
              .clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: colors.bgHome,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              decoration: BoxDecoration(
                color: colors.bgHome,
                border: Border(
                  bottom: BorderSide(color: colors.outlineWarm, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: AppIcon('ic_arrow_back', color: colors.textPrimary),
                  ),
                  Expanded(
                    child: Text(
                      'Scan result',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: AppIcon(
                      'ic_more_vert_black',
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Food Image Card
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          widget.preloadedImage != null
                              ? RawImage(
                                  image: widget.preloadedImage!,
                                  width: double.infinity,
                                  height: 230,
                                  fit: BoxFit.cover,
                                )
                              : File(
                                  widget.imagePath ??
                                      'assets/images/hero_meal_result.jpg',
                                ).existsSync()
                              ? Image.file(
                                  File(
                                    widget.imagePath ??
                                        'assets/images/hero_meal_result.jpg',
                                  ),
                                  width: double.infinity,
                                  height: 230,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  'assets/images/hero_meal_result.jpg',
                                  width: double.infinity,
                                  height: 230,
                                  fit: BoxFit.cover,
                                ),
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isDark
                                            ? const Color(0xFF222624)
                                            : Colors.white)
                                        .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: colors.outlineWarm),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    'ic_auto_awesome',
                                    size: 14,
                                    color: colors.textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _loadingBarcode
                                        ? 'Analyzing…'
                                        : widget.barcodeValue == null
                                        ? (_barcodeProduct == null
                                              ? 'Analysis failed'
                                              : 'AI analyzed')
                                        : _barcodeProduct == null
                                        ? 'Product not found'
                                        : 'Product found',
                                    style: AppTypography.caption.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_analysisError != null)
                      TextButton(
                        onPressed: _analyzePhoto,
                        child: Text('$_analysisError Retry'),
                      ),

                    // Retake Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 8),
                        child: OutlinedButton(
                          onPressed: () => Navigator.maybePop(context),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: colors.textPrimary,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                size: 18,
                                color: colors.textPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Retake',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  color: colors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 2. Title & Basic Info
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _name.text,
                            style: AppTypography.display.copyWith(
                              color: colors.textPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _showEditNameDialog,
                          icon: AppIcon(
                            'ic_edit',
                            size: 20,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_barcodeProduct?.servingLabel ?? 'Estimated portion'} · $_servings serving${_servings == 1 ? '' : 's'}',
                      style: AppTypography.body.copyWith(
                        color: colors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF232725)
                            : const Color(0xFFEDEDEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.outlineWarm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.textPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'High confidence',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 3. Estimated Calories Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.outlineWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated calories',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$calories',
                                style: AppTypography.display.copyWith(
                                  color: colors.textPrimary,
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'kcal',
                                style: AppTypography.body.copyWith(
                                  color: colors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 8,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF333835)
                                    : const Color(0xFFE2E2E2),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: calorieProgress,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colors.textPrimary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'of $remainingCalories kcal remaining',
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Nutrition Section
                    Text(
                      'Nutrition',
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.outlineWarm),
                      ),
                      child: Column(
                        children: [
                          _buildMacroRow(
                            icon: 'ic_fitness_center',
                            label: 'Protein',
                            value:
                                '${(_barcodeProduct?.protein ?? 0) * _servings} g',
                            progress:
                                ((_barcodeProduct?.protein ?? 0) *
                                        _servings /
                                        40)
                                    .clamp(0.0, 1.0),
                            progressColor: const Color(0xFFE57373),
                            colors: colors,
                          ),
                          Divider(height: 1, color: colors.outlineWarm),
                          _buildMacroRow(
                            icon: 'ic_grass',
                            label: 'Carbohydrates',
                            value:
                                '${(_barcodeProduct?.carbs ?? 0) * _servings} g',
                            progress:
                                ((_barcodeProduct?.carbs ?? 0) * _servings / 93)
                                    .clamp(0.0, 1.0),
                            progressColor: const Color(0xFFFFB74D),
                            colors: colors,
                          ),
                          Divider(height: 1, color: colors.outlineWarm),
                          _buildMacroRow(
                            icon: 'ic_water_drop',
                            label: 'Fat',
                            value:
                                '${(_barcodeProduct?.fats ?? 0) * _servings} g',
                            progress:
                                ((_barcodeProduct?.fats ?? 0) * _servings / 60)
                                    .clamp(0.0, 1.0),
                            progressColor: const Color(0xFF64B5F6),
                            colors: colors,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 5. Meal Details Section
                    Text(
                      'Meal details',
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.outlineWarm),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            label: 'Portion size',
                            value:
                                '$_servings serving${_servings == 1 ? '' : 's'}',
                            colors: colors,
                            onTap: _showServingsSheet,
                          ),
                          Divider(height: 1, color: colors.outlineWarm),
                          _buildDetailRow(
                            label: 'Meal type',
                            value: _mealType,
                            colors: colors,
                            onTap: _showMealTypeSheet,
                          ),
                          Divider(height: 1, color: colors.outlineWarm),
                          _buildDetailRow(
                            label: 'Date & time',
                            value: DateFormat('EEE, MMM d • ')
                                .add_jm()
                                .format(_mealTime),
                            colors: colors,
                            onTap: _selectMealTime,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 6. AI Insight Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.outlineWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppIcon(
                                'ic_auto_awesome',
                                size: 18,
                                color: colors.textPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'AI insight',
                                style: AppTypography.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'A balanced meal with strong protein. It fits your remaining calories and leaves room for a light snack.',
                            style: AppTypography.body.copyWith(
                              color: colors.textSecondary,
                              fontSize: 15,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            Container(
              decoration: BoxDecoration(
                color: colors.bgHome,
                border: Border(
                  top: BorderSide(color: colors.outlineWarm, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        side: BorderSide(color: colors.textPrimary, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: _showEditNameDialog,
                      child: Text(
                        'Edit meal',
                        style: AppTypography.bodyBold.copyWith(
                          color: colors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.textPrimary,
                        foregroundColor: isDark
                            ? const Color(0xFF17201D)
                            : Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: _barcodeProduct != null && !_loadingBarcode
                          ? _save
                          : null,
                      child: Text(
                        'Add to today',
                        style: AppTypography.bodyBold.copyWith(
                          color: isDark
                              ? const Color(0xFF17201D)
                              : Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroRow({
    required String icon,
    required String label,
    required String value,
    required double progress,
    required Color progressColor,
    required dynamic colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                AppIcon(icon, size: 18, color: colors.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.body.copyWith(
                      color: colors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 6,
                  color: const Color(0xFFE5E7EB),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(color: progressColor),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTypography.bodyBold.copyWith(
                color: colors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required dynamic colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: colors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
            Text(
              value,
              style: AppTypography.body.copyWith(
                color: colors.textSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 6),
            AppIcon('ic_chevron_right', size: 16, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit meal name'),
        content: TextField(
          controller: _name,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter meal name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showServingsSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Portion size', style: AppTypography.titleMedium),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const AppIcon('ic_minus', size: 24),
                    onPressed: _servings > 1
                        ? () {
                            setSheetState(() => _servings--);
                            setState(() {});
                          }
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('$_servings', style: AppTypography.display),
                  ),
                  IconButton(
                    icon: const AppIcon('ic_plus', size: 24),
                    onPressed: () {
                      setSheetState(() => _servings++);
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMealTypeSheet() {
    final types = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: types
              .map(
                (t) => ListTile(
                  title: Text(t),
                  trailing: _mealType == t
                      ? const AppIcon('ic_check_new', size: 20)
                      : null,
                  onTap: () {
                    setState(() => _mealType = t);
                    Navigator.pop(ctx);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _selectMealTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _mealTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_mealTime),
    );
    if (time == null || !mounted) return;
    setState(() {
      _mealTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final product = _barcodeProduct;
    if (product == null) return;
    String? imagePath;
    if (widget.imagePath != null) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        imagePath =
            '${directory.path}/meal_${DateTime.now().microsecondsSinceEpoch}.jpg';
        await File(widget.imagePath!).copy(imagePath);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Unable to save photo')));
        }
        return;
      }
    }
    if (!mounted) return;
    final mealTypeEnum = switch (_mealType) {
      'Breakfast' => MealType.breakfast,
      'Dinner' => MealType.dinner,
      'Snack' => MealType.snack,
      _ => MealType.lunch,
    };

    context.read<HomeCubit>().addMeal(
      MealItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim().isEmpty ? product.name : _name.text.trim(),
        calories: product.calories * _servings,
        protein: product.protein * _servings,
        carbs: product.carbs * _servings,
        fats: product.fats * _servings,
        time: DateFormat.jm().format(_mealTime),
        type: mealTypeEnum,
        timestamp: _mealTime,
        portion: '$_servings × ${product.servingLabel}',
        imagePath: imagePath,
      ),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
