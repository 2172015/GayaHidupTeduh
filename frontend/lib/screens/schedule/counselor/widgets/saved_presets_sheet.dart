/// Bottom sheet daftar Grup Jadwal aktif milik konselor (Edit & Hapus).
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_detail.dart';
import '../../../../models/counseling/counselor_schedule_template.dart';
import '../../../../services/counseling_service.dart';
import '../../../../widgets/dialogs/teduh_confirm_dialog.dart';

class ScheduleGroupSummary {
  final CounselorScheduleTemplate template;
  final int openSlotsCount;
  final int bookedSlotsCount;
  final int displayPrice;

  const ScheduleGroupSummary({
    required this.template,
    required this.openSlotsCount,
    required this.bookedSlotsCount,
    required this.displayPrice,
  });
}

/// Hasil aksi dari bottom sheet Grup Jadwal.
class ScheduleGroupsSheetResult {
  final bool deleted;
  final CounselorScheduleTemplate? editTemplate;

  const ScheduleGroupsSheetResult({this.deleted = false, this.editTemplate});
}

Future<ScheduleGroupsSheetResult?> showScheduleGroupsSheet(
  BuildContext context, {
  required List<ScheduleGroupSummary> groups,
  required CounselingService counselingService,
}) {
  return showModalBottomSheet<ScheduleGroupsSheetResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      final textTheme = Theme.of(sheetCtx).textTheme;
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
              Text(
                sheetCtx.tr('jadwal_grup_judul'),
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                sheetCtx.tr('jadwal_grup_subjudul'),
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      sheetCtx.tr('jadwal_grup_kosong'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 380),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final group = groups[i];
                      final tpl = group.template;
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.forestGreen.withValues(
                              alpha: 0.14,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tpl.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${sheetCtx.tr('jadwal_form_menit', params: {'min': tpl.durationMinutes})} • '
                                    '${CounselorDetail.formatRupiah(group.displayPrice)} • '
                                    '${tpl.repeatType.localizedLabel(sheetCtx)}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    sheetCtx.tr(
                                      'jadwal_grup_ringkas_slot',
                                      params: {
                                        'open': group.openSlotsCount,
                                        'booked': group.bookedSlotsCount,
                                      },
                                    ),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: sheetCtx.tr('jadwal_grup_edit_tooltip'),
                              onPressed: () {
                                Navigator.pop(
                                  sheetCtx,
                                  ScheduleGroupsSheetResult(editTemplate: tpl),
                                );
                              },
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.forestGreen,
                              ),
                            ),
                            IconButton(
                              tooltip: sheetCtx.tr('jadwal_grup_hapus_tooltip'),
                              onPressed: () async {
                                final ok = await TeduhConfirmDialog.show(
                                  sheetCtx,
                                  title: sheetCtx.tr(
                                    'jadwal_grup_hapus_judul',
                                    params: {'title': tpl.title},
                                  ),
                                  message: sheetCtx.tr(
                                    'jadwal_grup_hapus_pesan',
                                  ),
                                  confirmLabel: sheetCtx.tr(
                                    'jadwal_grup_hapus_tombol',
                                  ),
                                  isDestructive: true,
                                );
                                if (!ok) return;
                                await counselingService.deleteScheduleTemplate(
                                  tpl.id,
                                );
                                if (!sheetCtx.mounted) return;
                                Navigator.pop(
                                  sheetCtx,
                                  const ScheduleGroupsSheetResult(
                                    deleted: true,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
