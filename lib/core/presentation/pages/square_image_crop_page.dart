import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;

/// Interactive square crop screen with pinch-to-zoom, drag-to-pan, and a
/// zoom slider. Captures the exact framed square and compresses it to JPEG.
class SquareImageCropPage extends StatefulWidget {
  final Uint8List imageBytes;
  final String title;
  final bool showCircleGuide;
  final int outputSize;
  final int jpegQuality;

  const SquareImageCropPage({
    super.key,
    required this.imageBytes,
    this.title = 'Enquadrar foto',
    this.showCircleGuide = true,
    this.outputSize = 360,
    this.jpegQuality = 75,
  });

  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
    String title = 'Enquadrar foto',
    bool showCircleGuide = true,
    int outputSize = 360,
    int jpegQuality = 75,
  }) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SquareImageCropPage(
          imageBytes: imageBytes,
          title: title,
          showCircleGuide: showCircleGuide,
          outputSize: outputSize,
          jpegQuality: jpegQuality,
        ),
      ),
    );
  }

  @override
  State<SquareImageCropPage> createState() => _SquareImageCropPageState();
}

class _SquareImageCropPageState extends State<SquareImageCropPage> {
  static const double _minScale = 1.0;
  static const double _maxScale = 4.5;

  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformationController =
      TransformationController();

  Size? _naturalImageSize;
  double _currentScale = _minScale;
  double _lastCropSize = 0;
  bool _isSaving = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_syncScaleFromController);
    _resolveNaturalSize();
  }

  @override
  void dispose() {
    _transformationController.removeListener(_syncScaleFromController);
    _transformationController.dispose();
    super.dispose();
  }

  void _resolveNaturalSize() {
    try {
      final info = img
          .findDecoderForData(widget.imageBytes)
          ?.startDecode(widget.imageBytes);
      if (info != null && info.width > 0 && info.height > 0) {
        _naturalImageSize = Size(
          info.width.toDouble(),
          info.height.toDouble(),
        );
        return;
      }
    } catch (_) {
      // Fall back to Flutter engine decoder below.
    }
    _decodeNaturalSizeAsync();
  }

  Future<void> _decodeNaturalSizeAsync() async {
    try {
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(widget.imageBytes, completer.complete);
      final decoded = await completer.future;
      final size = Size(decoded.width.toDouble(), decoded.height.toDouble());
      decoded.dispose();
      if (!mounted) return;
      setState(() {
        _naturalImageSize = size;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
      });
    }
  }

  void _syncScaleFromController() {
    final scale = _transformationController.value.getMaxScaleOnAxis().clamp(
      _minScale,
      _maxScale,
    );
    if ((scale - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = scale);
    }
  }

  Size _displaySizeFor(double cropSize) {
    final natural = _naturalImageSize;
    if (natural == null || natural.width <= 0 || natural.height <= 0) {
      return Size(cropSize, cropSize);
    }
    if (natural.width >= natural.height) {
      return Size(cropSize * (natural.width / natural.height), cropSize);
    }
    return Size(cropSize, cropSize * (natural.height / natural.width));
  }

  void _resetTransform(double cropSize) {
    final display = _displaySizeFor(cropSize);
    final dx = -(display.width - cropSize) / 2;
    final dy = -(display.height - cropSize) / 2;
    _transformationController.value = Matrix4.identity()
      ..setTranslationRaw(dx, dy, 0);
    setState(() => _currentScale = _minScale);
  }

  void _setZoomFromSlider(double targetScale, double cropSize) {
    final clampedScale = targetScale.clamp(_minScale, _maxScale);
    final display = _displaySizeFor(cropSize);
    final center = Offset(cropSize / 2, cropSize / 2);
    final focalScene = _transformationController.toScene(center);

    var tx = center.dx - focalScene.dx * clampedScale;
    var ty = center.dy - focalScene.dy * clampedScale;

    final minTx = cropSize - display.width * clampedScale;
    final minTy = cropSize - display.height * clampedScale;
    tx = tx.clamp(minTx, 0.0);
    ty = ty.clamp(minTy, 0.0);

    final matrix = Matrix4.identity()
      ..setEntry(0, 0, clampedScale)
      ..setEntry(1, 1, clampedScale)
      ..setTranslationRaw(tx, ty, 0);

    _transformationController.value = matrix;
    setState(() => _currentScale = clampedScale);
  }

  Future<void> _confirmCrop(double cropSize) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final boundary =
          _cropBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Crop boundary not ready');
      }

      final pixelRatio = (widget.outputSize / cropSize).clamp(1.0, 4.0);
      final uiImage = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await uiImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final width = uiImage.width;
      final height = uiImage.height;
      uiImage.dispose();

      if (byteData == null) {
        throw StateError('Could not read cropped pixels');
      }

      final rawImage = img.Image.fromBytes(
        width: width,
        height: height,
        bytes: byteData.buffer,
        numChannels: 4,
        order: img.ChannelOrder.rgba,
      );

      final resized =
          (width != widget.outputSize || height != widget.outputSize)
              ? img.copyResize(
                  rawImage,
                  width: widget.outputSize,
                  height: widget.outputSize,
                  interpolation: img.Interpolation.linear,
                )
              : rawImage;

      final jpegBytes = Uint8List.fromList(
        img.encodeJpg(resized, quality: widget.jpegQuality),
      );

      if (!mounted) return;
      Navigator.of(context).pop(jpegBytes);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Não foi possível recortar a imagem. Tente novamente.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0F14),
        foregroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded, color: AppColors.white),
          tooltip: 'Cancelar',
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_naturalImageSize != null && !_hasError)
            TextButton(
              onPressed: _isSaving || _lastCropSize <= 0
                  ? null
                  : () => _resetTransform(_lastCropSize),
              child: const Text(
                'Centralizar',
                style: TextStyle(
                  color: AppColors.primaryOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _hasError
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                        size: 52,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Não foi possível abrir esta imagem.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.white, fontSize: 15),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.white,
                          side: const BorderSide(color: Colors.white38),
                        ),
                        child: const Text('Voltar'),
                      ),
                    ],
                  ),
                ),
              )
            : _naturalImageSize == null
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryOrange,
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final maxSide = math.min(
                        constraints.maxWidth - 40,
                        constraints.maxHeight - 210,
                      );
                      final cropSize = maxSide.clamp(210.0, 340.0);

                      if (_lastCropSize != cropSize) {
                        _lastCropSize = cropSize;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _resetTransform(cropSize);
                        });
                      }

                      final display = _displaySizeFor(cropSize);

                      return Column(
                        children: [
                          const Spacer(),
                          Center(
                            child: SizedBox(
                              width: cropSize,
                              height: cropSize,
                              child: Stack(
                                children: [
                                  RepaintBoundary(
                                    key: _cropBoundaryKey,
                                    child: ClipRect(
                                      child: SizedBox(
                                        width: cropSize,
                                        height: cropSize,
                                        child: InteractiveViewer(
                                          transformationController:
                                              _transformationController,
                                          constrained: false,
                                          minScale: _minScale,
                                          maxScale: _maxScale,
                                          boundaryMargin: EdgeInsets.zero,
                                          child: SizedBox(
                                            width: display.width,
                                            height: display.height,
                                            child: Image.memory(
                                              widget.imageBytes,
                                              width: display.width,
                                              height: display.height,
                                              fit: BoxFit.cover,
                                              gaplessPlayback: true,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: _CropFrameGuidePainter(
                                          showCircleGuide:
                                              widget.showCircleGuide,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                            child: Column(
                              children: [
                                const Text(
                                  'Arraste para enquadrar • Faça pinça ou use a barra para zoom',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.zoom_out_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                    Expanded(
                                      child: Slider(
                                        value: _currentScale.clamp(
                                          _minScale,
                                          _maxScale,
                                        ),
                                        min: _minScale,
                                        max: _maxScale,
                                        activeColor: AppColors.primaryOrange,
                                        inactiveColor: Colors.white24,
                                        onChanged: _isSaving
                                            ? null
                                            : (val) => _setZoomFromSlider(
                                                  val,
                                                  cropSize,
                                                ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.zoom_in_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _isSaving
                                        ? null
                                        : () => _confirmCrop(cropSize),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryOrange,
                                      foregroundColor: AppColors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: _isSaving
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: AppColors.white,
                                            ),
                                          )
                                        : const Text(
                                            'Usar esta foto',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
      ),
    );
  }
}

class _CropFrameGuidePainter extends CustomPainter {
  final bool showCircleGuide;

  const _CropFrameGuidePainter({required this.showCircleGuide});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Subtle darkened corners outside the circular preview guide
    if (showCircleGuide) {
      final dimPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill;
      final overlayPath = Path()
        ..addRect(rect)
        ..addOval(rect)
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(overlayPath, dimPaint);
    }

    // Rule-of-thirds inner grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;
    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), gridPaint);
    canvas.drawLine(
      Offset(thirdW * 2, 0),
      Offset(thirdW * 2, size.height),
      gridPaint,
    );
    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), gridPaint);
    canvas.drawLine(
      Offset(0, thirdH * 2),
      Offset(size.width, thirdH * 2),
      gridPaint,
    );

    // Circular avatar guide ring
    if (showCircleGuide) {
      final circlePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawOval(rect.deflate(1), circlePaint);
    }

    // Crisp outer static square border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(rect.deflate(1), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CropFrameGuidePainter oldDelegate) {
    return oldDelegate.showCircleGuide != showCircleGuide;
  }
}
