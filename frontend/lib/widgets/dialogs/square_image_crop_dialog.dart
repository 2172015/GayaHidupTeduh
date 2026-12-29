/// Dialog crop interaktif 1:1 yang otomatis mengekspor gambar ke PNG 272x272 px.
library;

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';

class SquareImageCropDialog extends StatefulWidget {
  final Uint8List imageBytes;
  final int targetSize;

  const SquareImageCropDialog({
    super.key,
    required this.imageBytes,
    this.targetSize = 272,
  });

  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
    int targetSize = 272,
  }) {
    return showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          SquareImageCropDialog(imageBytes: imageBytes, targetSize: targetSize),
    );
  }

  @override
  State<SquareImageCropDialog> createState() => _SquareImageCropDialogState();
}

class _SquareImageCropDialogState extends State<SquareImageCropDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  final TransformationController _transformController =
      TransformationController();

  double? _imgWidth;
  double? _imgHeight;
  double _lastViewportSize = 0;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _decodeDimensions();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _decodeDimensions() async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(widget.imageBytes, completer.complete);
    final decoded = await completer.future;
    if (!mounted) {
      decoded.dispose();
      return;
    }
    setState(() {
      _imgWidth = decoded.width.toDouble();
      _imgHeight = decoded.height.toDouble();
    });
    decoded.dispose();
  }

  (double, double) _computeChildSize(double viewportSize) {
    final w = _imgWidth;
    final h = _imgHeight;
    if (w == null || h == null || w <= 0 || h <= 0) {
      return (viewportSize, viewportSize);
    }
    if (w >= h) {
      final scaledW = viewportSize * (w / h);
      return (scaledW, viewportSize);
    } else {
      final scaledH = viewportSize * (h / w);
      return (viewportSize, scaledH);
    }
  }

  void _centerImageIfNeeded(double viewportSize, double childW, double childH) {
    if ((_lastViewportSize - viewportSize).abs() < 0.5) return;
    _lastViewportSize = viewportSize;
    final dx = -(childW - viewportSize) / 2;
    final dy = -(childH - viewportSize) / 2;
    _transformController.value = Matrix4.translationValues(dx, dy, 0);
  }

  Future<void> _exportCropped(double viewportSize) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.pop(context, widget.imageBytes);
        return;
      }
      final pixelRatio = widget.targetSize / viewportSize;
      final uiImage = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      uiImage.dispose();

      if (!mounted) return;
      if (byteData == null) {
        Navigator.pop(context, null);
        return;
      }
      Navigator.pop(context, byteData.buffer.asUint8List());
    } catch (e) {
      debugPrint('SquareImageCropDialog export error: $e');
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxAllowed = (MediaQuery.of(context).size.width - 96).clamp(
      200.0,
      272.0,
    );
    final viewportSize = maxAllowed.toDouble();
    final (childW, childH) = _computeChildSize(viewportSize);
    if (_imgWidth != null) {
      _centerImageIfNeeded(viewportSize, childW, childH);
    }

    return AlertDialog(
      backgroundColor: AppColors.warmIvory,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        context.tr('admin_crop_judul'),
        style: textTheme.titleMedium?.copyWith(
          color: AppColors.forestGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('admin_crop_petunjuk'),
            style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          Container(
            width: viewportSize + 4,
            height: viewportSize + 4,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: viewportSize,
                height: viewportSize,
                child: _imgWidth == null
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      )
                    : RepaintBoundary(
                        key: _boundaryKey,
                        child: ColoredBox(
                          color: Colors.transparent,
                          child: InteractiveViewer(
                            transformationController: _transformController,
                            constrained: false,
                            minScale: 1.0,
                            maxScale: 4.0,
                            child: Image.memory(
                              widget.imageBytes,
                              width: childW,
                              height: childH,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _exporting ? null : () => Navigator.pop(context),
          child: Text(context.tr('batal')),
        ),
        FilledButton(
          onPressed: (_imgWidth == null || _exporting)
              ? null
              : () => _exportCropped(viewportSize),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.forestGreen,
            foregroundColor: AppColors.pureWhite,
          ),
          child: Text(context.tr('admin_crop_gunakan')),
        ),
      ],
    );
  }
}
