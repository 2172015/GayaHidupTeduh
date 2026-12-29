/// Indikator 5 tingkat keseimbangan suasana hati secara real-time saat check-in.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_level.dart';
import '../../../../widgets/display/pill.dart';

class MoodLevelIndicator extends StatelessWidget {
  final double averageScore;
  final int maxScore;

  const MoodLevelIndicator({
    super.key,
    required this.averageScore,
    this.maxScore = 5,
  });

  String _localizedMoodLevel(BuildContext context, MoodLevel level) {
    return switch (level) {
      MoodLevel.veryLow => context.tr('mood_level_sangat_rendah'),
      MoodLevel.low => context.tr('mood_level_rendah'),
      MoodLevel.balance => context.tr('mood_level_seimbang'),
      MoodLevel.high => context.tr('mood_level_baik'),
      MoodLevel.veryHigh => context.tr('mood_level_sangat_baik'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final clampedAvg = averageScore.clamp(1.0, maxScore.toDouble());
    final activeLevel = MoodLevel.fromScore(clampedAvg.round());

    return Column(
      children: [
        Row(
          children: MoodLevel.values.map((level) {
            final isSelected = level == activeLevel;
            final fgColor = (isSelected && level.useLightForeground)
                ? AppColors.pureWhite
                : AppColors.bodyText;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: level == MoodLevel.veryHigh ? 0 : 8,
                ),
                child: Column(
                  children: [
                    Pill(
                      height: 36,
                      borderRadius: 18,
                      padding: EdgeInsets.zero,
                      centerContent: true,
                      animate: true,
                      backgroundColor: isSelected
                          ? level.activeColor
                          : const Color(0xFFD9D9D9),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                      leading: CustomPaint(
                        size: const Size(24, 18),
                        painter: _MoodFacePainter(level: level, color: fgColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _localizedMoodLevel(context, level),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr(
            'mood_keseimbangan_hari_ini',
            params: {'score': clampedAvg.toStringAsFixed(1), 'max': maxScore},
          ),
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.forestGreen.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

class _MoodFacePainter extends CustomPainter {
  final MoodLevel level;
  final Color color;

  const _MoodFacePainter({required this.level, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final eyePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final leftEye = Offset(size.width * 0.34, size.height * 0.35);
    final rightEye = Offset(size.width * 0.66, size.height * 0.35);

    if (level == MoodLevel.high) {
      canvas.drawLine(
        leftEye.translate(-2.5, -2),
        leftEye.translate(1.5, 0),
        strokePaint,
      );
      canvas.drawLine(
        leftEye.translate(-2.5, 2),
        leftEye.translate(1.5, 0),
        strokePaint,
      );
      canvas.drawLine(
        rightEye.translate(2.5, -2),
        rightEye.translate(-1.5, 0),
        strokePaint,
      );
      canvas.drawLine(
        rightEye.translate(2.5, 2),
        rightEye.translate(-1.5, 0),
        strokePaint,
      );
    } else {
      canvas.drawCircle(leftEye, 1.7, eyePaint);
      canvas.drawCircle(rightEye, 1.7, eyePaint);
    }

    final mouthPath = Path();
    switch (level) {
      case MoodLevel.veryLow:
        mouthPath.moveTo(size.width * 0.34, size.height * 0.74);
        mouthPath.lineTo(size.width * 0.66, size.height * 0.74);
        break;
      case MoodLevel.low:
        mouthPath.moveTo(size.width * 0.34, size.height * 0.76);
        mouthPath.quadraticBezierTo(
          size.width * 0.5,
          size.height * 0.60,
          size.width * 0.66,
          size.height * 0.76,
        );
        break;
      case MoodLevel.balance:
        mouthPath.moveTo(size.width * 0.35, size.height * 0.72);
        mouthPath.lineTo(size.width * 0.65, size.height * 0.72);
        break;
      case MoodLevel.high:
        mouthPath.moveTo(size.width * 0.36, size.height * 0.66);
        mouthPath.quadraticBezierTo(
          size.width * 0.5,
          size.height * 0.82,
          size.width * 0.64,
          size.height * 0.66,
        );
        break;
      case MoodLevel.veryHigh:
        mouthPath.moveTo(size.width * 0.33, size.height * 0.62);
        mouthPath.quadraticBezierTo(
          size.width * 0.5,
          size.height * 0.88,
          size.width * 0.67,
          size.height * 0.62,
        );
        break;
    }
    canvas.drawPath(mouthPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _MoodFacePainter oldDelegate) {
    return oldDelegate.level != level || oldDelegate.color != color;
  }
}
