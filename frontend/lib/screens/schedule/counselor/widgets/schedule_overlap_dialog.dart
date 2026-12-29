/// Dialog konfirmasi saat jadwal baru bentrok dengan slot lama di kalender.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_schedule.dart';

/// Mengembalikan `true` jika pengguna memilih menimpa jadwal lama (`overwrite`),
/// atau `false` jika memilih mempertahankan jadwal lama.
Future<bool> showScheduleOverlapDialog(
  BuildContext context, {
  required List<CounselingSchedule> conflicts,
  required bool savedNonConflicting,
}) async {
  final preview = conflicts.take(5).toList();
  final overwrite = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: AppColors.warmIvory,
        title: Text(ctx.tr('jadwal_bentrok_judul')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ctx.tr(
                savedNonConflicting
                    ? 'jadwal_bentrok_desc_sebagian'
                    : 'jadwal_bentrok_desc_semua',
              ),
            ),
            const SizedBox(height: 10),
            ...preview.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${AppDateFormatter.formatShortDate(c.startAt, context: ctx)} (${c.timeSlotLabel})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.errorRed,
                  ),
                ),
              ),
            ),
            if (conflicts.length > preview.length)
              Text(
                ctx.tr(
                  'jadwal_bentrok_lainnya',
                  params: {'count': conflicts.length - preview.length},
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              ctx.tr('jadwal_bentrok_pertahankan'),
              style: const TextStyle(
                color: AppColors.forestGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              ctx.tr('jadwal_bentrok_timpa'),
              style: const TextStyle(
                color: AppColors.errorRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    },
  );
  return overwrite == true;
}
