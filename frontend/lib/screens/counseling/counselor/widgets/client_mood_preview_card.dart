/// Kartu ringkasan riwayat check-in mood klien untuk dibaca konselor.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

class ClientMoodPreviewCard extends StatelessWidget {
  final MoodRecord record;

  const ClientMoodPreviewCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = record.overallLevel;
    final details = record.orderedDetails;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(record.formattedDate, style: textTheme.titleMedium),
              Pill(
                label:
                    '${level.label} (${record.overallAverage.toStringAsFixed(1)}/10)',
                backgroundColor: level.activeColor,
                foregroundColor: level.useLightForeground
                    ? AppColors.pureWhite
                    : AppColors.bodyText,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: details.map((detail) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmIvory,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: detail.dimension
                        .barColorForScore(detail.score)
                        .withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  '${detail.dimension.label}: ${detail.score}/10',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.bodyText,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
