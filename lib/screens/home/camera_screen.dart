import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_typography.dart';
import 'result_screen.dart';

class CameraScreen extends StatefulWidget {
  final bool barcode;
  final ui.Image? preloadedBgImage;
  final ui.Image? preloadedThumbImage;

  const CameraScreen({
    super.key,
    this.barcode = false,
    this.preloadedBgImage,
    this.preloadedThumbImage,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

typedef ScanFoodScreen = CameraScreen;

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laser;
  CameraController? _camera;
  final MobileScannerController _barcodeController = MobileScannerController();
  int _mode = 0; // 0: Food, 1: Barcode
  bool _openingResult = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.barcode ? 1 : 0;
    _laser = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    if (!widget.barcode && widget.preloadedBgImage == null) {
      _startFoodCamera();
    }
  }

  Future<void> _startFoodCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final rear = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        rear,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (_) {
      // Usable with neutral fallback
    }
  }

  @override
  void dispose() {
    _laser.dispose();
    _camera?.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background (Camera Preview or Preloaded Image)
          if (_mode == 1 && widget.preloadedBgImage == null)
            MobileScanner(
              controller: _barcodeController,
              onDetect: (capture) {
                final value = capture.barcodes.isEmpty
                    ? null
                    : capture.barcodes.first.rawValue;
                if (value != null) _openResult(barcodeValue: value);
              },
            )
          else if (_camera?.value.isInitialized == true)
            CameraPreview(_camera!)
          else if (widget.preloadedBgImage != null)
            RawImage(image: widget.preloadedBgImage, fit: BoxFit.cover)
          else
            Image.asset(
              'assets/images/camera_food_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/hero_meal_result.jpg',
                fit: BoxFit.cover,
              ),
            ),

          // Dark Overlay for contrast
          ColoredBox(color: Colors.black.withValues(alpha: 0.55)),

          // Screen Content
          SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderCircleBtn(
                        icon: Icons.close,
                        onTap: () => Navigator.maybePop(context),
                      ),
                      Text(
                        _mode == 1 ? 'Scan barcode' : 'Scan your meal',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      _buildHeaderCircleBtn(
                        icon: Icons.bolt,
                        onTap: _toggleFlash,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                // Viewfinder Frame (320 x 320)
                SizedBox(
                  width: 320,
                  height: 320,
                  child: Stack(
                    children: [
                      // Corners with 22px radius
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _buildCorner(isTop: true, isLeft: true),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: _buildCorner(isTop: true, isLeft: false),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: _buildCorner(isTop: false, isLeft: true),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: _buildCorner(isTop: false, isLeft: false),
                      ),

                      // Laser Line (Vibrant Orange with glow)
                      AnimatedBuilder(
                        animation: _laser,
                        builder: (context, child) {
                          final laserPos = widget.preloadedBgImage != null
                              ? 0.0
                              : _laser.value;
                          return Positioned(
                            left: 4,
                            right: 4,
                            top: -2 + (laserPos * 316),
                            child: Container(
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF97316),
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF97316)
                                        .withValues(alpha: 0.7),
                                    blurRadius: 15,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Instructions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        _mode == 1
                            ? 'Place the barcode inside the frame'
                            : 'Place your meal inside the frame',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Make sure the food is clearly visible',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFFD1D5DB),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Mode Switcher (Food vs Barcode)
                Container(
                  width: 256,
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildModeBtn(0, 'Food'),
                      _buildModeBtn(1, 'Barcode'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Shutter Row (Gallery, Shutter Button, Last Preview)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Gallery
                      InkWell(
                        onTap: _pickFromGallery,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.image_outlined,
                            size: 24,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      // Shutter Button
                      GestureDetector(
                        onTap: _captureFood,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3.5),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),

                      // Last Photo Preview
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: widget.preloadedThumbImage != null
                              ? RawImage(
                                  image: widget.preloadedThumbImage,
                                  fit: BoxFit.cover,
                                  width: 48,
                                  height: 48,
                                )
                              : Image.asset(
                                  'assets/images/camera_last_preview.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Image.asset(
                                        'assets/images/alex_avatar.png',
                                        fit: BoxFit.cover,
                                      ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Home Indicator Bar
                Container(
                  width: 128,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24, color: Colors.white),
      ),
    );
  }

  Widget _buildCorner({required bool isTop, required bool isLeft}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: Colors.white, width: 3)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: Colors.white, width: 3)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: Colors.white, width: 3)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: Colors.white, width: 3)
              : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: (isTop && isLeft) ? const Radius.circular(22) : Radius.zero,
          topRight: (isTop && !isLeft)
              ? const Radius.circular(22)
              : Radius.zero,
          bottomLeft: (!isTop && isLeft)
              ? const Radius.circular(22)
              : Radius.zero,
          bottomRight: (!isTop && !isLeft)
              ? const Radius.circular(22)
              : Radius.zero,
        ),
      ),
    );
  }

  Widget _buildModeBtn(int index, String label) {
    final isSelected = _mode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = index),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFlash() async {
    if (_mode == 1) {
      await _barcodeController.toggleTorch();
    } else {
      await _camera?.setFlashMode(
        _camera!.value.flashMode == FlashMode.torch
            ? FlashMode.off
            : FlashMode.torch,
      );
    }
  }

  Future<void> _captureFood() async {
    if (_mode == 1) return;
    try {
      final image = await _camera?.takePicture();
      _openResult(imagePath: image?.path);
    } catch (_) {
      _openResult();
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (image != null) _openResult(imagePath: image.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open the photo gallery.')),
        );
      }
    }
  }

  void _openResult({String? imagePath, String? barcodeValue}) {
    if (_openingResult) return;
    _openingResult = true;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ResultScreen(imagePath: imagePath, barcodeValue: barcodeValue),
      ),
    ).whenComplete(() => _openingResult = false);
  }
}
