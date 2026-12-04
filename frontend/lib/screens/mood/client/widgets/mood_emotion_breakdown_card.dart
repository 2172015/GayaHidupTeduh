/// Bagian rincian skor tiap dimensi emosi di dalam lembar Riwayat Mood.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../widgets/sections/default_section.dart';

/// Menampilkan rincian nilai skala Likert `1–5` per dimensi emosi menggunakan [DefaultSection].
class MoodEmotionBreakdownCard extends StatelessWidget {
  /// Catatan check-in harian yang ditampilkan rinciannya.
  final MoodRecord record;

  const MoodEmotionBreakdownCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final orderedDetails = record.orderedDetails;

    return DefaultSection(
      title: 'Detail ${orderedDetails.length} Emosi',
      titleStyle: textTheme.titleMedium,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      headerSpacing: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: orderedDetails.asMap().entries.map((entry) {
          final isLast = entry.key == orderedDetails.length - 1;
          final detail = entry.value;
          final dimension = detail.dimension;
          final score = detail.score;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dimension.label,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${detail.scoreLabel} ($score/${dimension.maxScore})',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: score / dimension.maxScore,
                    minHeight: 10,
                    backgroundColor: AppColors.lightGray.withValues(
                      alpha: 0.45,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      dimension.barColorForScore(score),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
