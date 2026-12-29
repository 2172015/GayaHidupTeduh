/// Section daftar satu riwayat check-in mood klien yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

/// Item daftar riwayat mood selebar layar tanpa card (seragam dengan [DiaryItemSection]).
class ClientMoodSection extends DefaultSection {
  final MoodRecord record;

  const ClientMoodSection({
    super.key,
    required this.record,
    required VoidCallback super.onTap,
    super.showTopDivider = false,
    super.showBottomDivider = true,
  }) : super(
         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
         dividerHorizontalPadding: 0,
       );

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = record.overallLevel;
    final dominant = record.dominantDetail;
    final maxScore = record.maxScore;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppDateFormatter.formatShortDate(record.date),
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                dominant != null
                    ? context.tr(
                        'konselor_mood_dominan',
                        params: {
                          'label': dominant.scoreLabel,
                          'score': dominant.score,
                          'max': dominant.dimension.maxScore,
                          'avg': record.overallAverage.toStringAsFixed(1),
                          'maxScore': maxScore,
                        },
                      )
                    : context.tr(
                        'konselor_mood_rata',
                        params: {
                          'avg': record.overallAverage.toStringAsFixed(1),
                          'maxScore': maxScore,
                        },
                      ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pill(
          label: level.label,
          backgroundColor: level.activeColor,
          foregroundColor: level.useLightForeground
              ? AppColors.pureWhite
              : AppColors.bodyText,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: AppColors.mutedText,
        ),
      ],
    );
  }
}
