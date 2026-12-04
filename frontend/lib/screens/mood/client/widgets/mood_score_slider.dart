/// Slider pemilihan skor intensitas emosi pada rentang skala Likert 1–5.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Komponen slider kustom dengan thumb melingkar polos, baris angka skala 1–5,
/// label deskriptif skala Likert aktif, serta keterangan ujung skala.
class MoodScoreSlider extends StatelessWidget {
  /// Nilai skor terpilih saat ini (`1–5`).
  final int value;

  /// Batas skor maksimal (default `5`).
  final int maxScore;

  /// Label skala Likert untuk [value] saat ini (contoh: `'Sangat Bahagia'`).
  final String scaleLabel;

  /// Keterangan batas bawah skala (skor `1`).
  final String minLabel;

  /// Keterangan batas atas skala (skor [maxScore]).
  final String maxLabel;

  /// Callback saat pengguna menggeser nilai skor.
  final ValueChanged<int> onChanged;

  const MoodScoreSlider({
    super.key,
    required this.value,
    this.maxScore = 5,
    required this.scaleLabel,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final clampedValue = value.clamp(1, maxScore);

    return Column(
      children: [
        // Lencana Label Likert Aktif (tanpa mengulang angka)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          child: Container(
            key: ValueKey(scaleLabel),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              scaleLabel,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Slider Skala 1–5
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 11,
            activeTrackColor: AppColors.sageGreen,
            inactiveTrackColor: AppColors.forestGreen.withValues(alpha: 0.12),
            overlayColor: AppColors.sageGreen.withValues(alpha: 0.2),
            tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2.5),
            activeTickMarkColor: AppColors.forestGreen.withValues(alpha: 0.35),
            inactiveTickMarkColor: AppColors.forestGreen.withValues(alpha: 0.2),
            thumbShape: const _CircleThumbShape(thumbRadius: 16),
          ),
          child: Slider(
            value: clampedValue.toDouble(),
            min: 1,
            max: maxScore.toDouble(),
            divisions: maxScore - 1,
            semanticFormatterCallback: (_) =>
                '$scaleLabel, $clampedValue dari $maxScore',
            onChanged: (raw) => onChanged(raw.round().clamp(1, maxScore)),
          ),
        ),
        const SizedBox(height: 6),

        // Angka 1-5 di bawah slider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(maxScore, (idx) {
              final numValue = idx + 1;
              final isSelected = numValue == clampedValue;
              return Text(
                '$numValue',
                style: TextStyle(
                  fontSize: isSelected ? 16 : 14,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.forestGreen
                      : AppColors.mutedText,
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),

        // Keterangan Ujung Kiri–Kanan
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  minLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  maxLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleThumbShape extends SliderComponentShape {
  final double thumbRadius;

  const _CircleThumbShape({required this.thumbRadius});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center.translate(0, 2), thumbRadius, shadowPaint);

    canvas.drawCircle(
      center,
      thumbRadius,
      Paint()..color = const Color(0xFF9AB87A),
    );

    canvas.drawCircle(
      center,
      thumbRadius,
      Paint()
        ..color = AppColors.forestGreen.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }
}
