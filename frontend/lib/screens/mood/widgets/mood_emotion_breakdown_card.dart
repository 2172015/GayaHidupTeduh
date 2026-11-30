/// Bagian rincian skor tiap dimensi emosi di dalam lembar bawah Riwayat Mood.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../models/mood_record.dart';

/// Menampilkan rincian nilai `1–10` per dimensi emosi secara datar tanpa kotak kartu.
class MoodEmotionBreakdownCard extends StatelessWidget {
  /// Catatan check-in harian yang ditampilkan rinciannya.
  final MoodRecord record;

  const MoodEmotionBreakdownCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final orderedDetails = record.orderedDetails;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Detail ${orderedDetails.length} Emosi',
            style: AppTextTheme.cardTitle(fontSize: 17),
          ),
          const SizedBox(height: 14),
          ...orderedDetails.asMap().entries.map((entry) {
            final isLast = entry.key == orderedDetails.length - 1;
            final detail = entry.value;
            final dimension = detail.dimension;
            final score = detail.score;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(
                      dimension.label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.bodyText,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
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
                  ),
                  SizedBox(
                    width: 46,
                    child: Text(
                      '$score/${dimension.maxScore}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.bodyText,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
