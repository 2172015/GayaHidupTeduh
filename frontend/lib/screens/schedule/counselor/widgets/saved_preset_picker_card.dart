/// Kartu pemilih cepat Preset Tersimpan (dropdown + tombol hapus preset).
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_schedule_template.dart';
import '../../../../widgets/cards/default_card.dart';

class SavedPresetPickerCard extends StatelessWidget {
  final List<CounselorScheduleTemplate> presets;
  final String? selectedPresetId;
  final bool isBusy;
  final ValueChanged<CounselorScheduleTemplate> onSelectPreset;
  final VoidCallback onDeleteSelected;

  const SavedPresetPickerCard({
    super.key,
    required this.presets,
    required this.selectedPresetId,
    required this.isBusy,
    required this.onSelectPreset,
    required this.onDeleteSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bookmarks_outlined,
                size: 18,
                color: AppColors.forestGreen,
              ),
              const SizedBox(width: 8),
              Text(
                context.tr('jadwal_preset_gunakan_judul'),
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('jadwal_preset_gunakan_sub'),
            style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey(
                    'preset_dd_${selectedPresetId ?? "none"}_${presets.length}',
                  ),
                  isExpanded: true,
                  initialValue: selectedPresetId,
                  hint: Text(
                    context.tr('jadwal_preset_pilih_hint'),
                    overflow: TextOverflow.ellipsis,
                  ),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  items: presets.map((preset) {
                    return DropdownMenuItem<String?>(
                      value: preset.id,
                      child: Text(
                        preset.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    final matched = presets
                        .where((p) => p.id == val)
                        .firstOrNull;
                    if (matched != null) onSelectPreset(matched);
                  },
                ),
              ),
              if (selectedPresetId != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: context.tr('jadwal_preset_hapus_tooltip'),
                  onPressed: isBusy ? null : onDeleteSelected,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.errorRed.withValues(alpha: 0.10),
                    foregroundColor: AppColors.errorRed,
                    minimumSize: const Size(44, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
