/// Bottom sheet detail skor dimensi check-in mood klien.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../widgets/display/pill.dart';

void showClientMoodDetailSheet(BuildContext context, MoodRecord record) {
  final textTheme = Theme.of(context).textTheme;
  final level = record.overallLevel;
  final details = record.orderedDetails;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.forestGreen.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppDateFormatter.formatShortDate(
                      record.date,
                      context: sheetCtx,
                    ),
                    style: textTheme.titleLarge,
                  ),
                  Pill(
                    label:
                        '${level.label} (${record.overallAverage.toStringAsFixed(1)}/${record.maxScore})',
                    backgroundColor: level.activeColor,
                    foregroundColor: level.useLightForeground
                        ? AppColors.pureWhite
                        : AppColors.bodyText,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...details.map((detail) {
                final barColor = detail.dimension.barColorForScore(
                  detail.score,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            detail.dimension.label,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${detail.scoreLabel} (${detail.score}/${detail.dimension.maxScore})',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: detail.score / detail.dimension.maxScore,
                          minHeight: 8,
                          backgroundColor: AppColors.lightGray.withValues(
                            alpha: 0.55,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}
