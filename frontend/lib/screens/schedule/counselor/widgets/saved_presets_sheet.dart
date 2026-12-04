/// Bottom sheet daftar preset jadwal tersimpan milik konselor.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_detail.dart';
import '../../../../models/counseling/counselor_schedule_template.dart';
import '../../../../services/counseling_service.dart';
import '../../../../widgets/dialogs/teduh_confirm_dialog.dart';

/// Menampilkan daftar preset tersimpan dan mengembalikan `true` jika ada preset
/// yang dihapus sehingga kalender perlu dimuat ulang.
Future<bool> showSavedPresetsSheet(
  BuildContext context, {
  required List<CounselorScheduleTemplate> templates,
  required CounselingService counselingService,
}) async {
  final changed = await showModalBottomSheet<bool>(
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
              Text('Preset Jadwal Tersimpan', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Menghapus preset akan menghapus slot terbuka miliknya, namun sesi yang sudah dipesan klien tetap aman.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              if (templates.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada preset tersimpan.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: templates.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final tpl = templates[i];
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
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${tpl.durationMinutes} menit • ${CounselorDetail.formatRupiah(tpl.defaultPrice)} • ${tpl.repeatType.label}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus Preset',
                              onPressed: () async {
                                final ok = await TeduhConfirmDialog.show(
                                  sheetCtx,
                                  title: 'Hapus Preset "${tpl.title}"?',
                                  message: 'Semua jadwal terbuka dari preset ini akan dihapus. Jadwal yang sudah dipesan klien tidak akan terhapus.',
                                  confirmLabel: 'Hapus Preset',
                                  isDestructive: true,
                                );
                                if (!ok) return;
                                await counselingService.deleteScheduleTemplate(
                                  tpl.id,
                                );
                                if (!sheetCtx.mounted) return;
                                Navigator.pop(sheetCtx, true);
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
  return changed == true;
}
