/// Kartu rincian skor tiap dimensi emosi yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../models/mood_record.dart';
import '../../../widgets/cards/default_card.dart';

/// Kartu yang menampilkan rincian nilai `1–10` per dimensi emosi pada [MoodHistoryScreen].
class MoodEmotionBreakdownCard extends DefaultCard {
  /// Catatan check-in harian yang ditampilkan rinciannya.
  final MoodRecord record;

  const MoodEmotionBreakdownCard({
    super.key,
    required this.record,
    super.isActive,
    super.isEnabled,
  }) : super(
         backgroundColor: AppColors.pureWhite,
         borderRadius: 22,
         padding: const EdgeInsets.all(20),
       );

  @override
  Widget buildCardBody(BuildContext context) {
    final orderedDetails = record.orderedDetails;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Detail ${orderedDetails.length} Emosi',
          style: AppTextTheme.cardTitle(fontSize: 17),
        ),
        const SizedBox(height: 14),
        ...orderedDetails.map((detail) {
          final dimension = detail.dimension;
          final score = detail.score;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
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
                      backgroundColor: AppColors.offWhite,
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
                      fontWeight: FontWeight.w500,
                      color: AppColors.bodyText,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
