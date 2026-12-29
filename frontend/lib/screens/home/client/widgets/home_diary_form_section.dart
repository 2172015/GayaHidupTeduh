/// Form inline pengisian aspek diary yang belum terisi di halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../models/diary/diary_aspect.dart';
import '../../../../services/diary_service.dart';
import '../../../../widgets/display/pill.dart';
import '../../../diary/widgets/diary_aspect_info_sheet.dart';

class HomeDiaryFormSection extends StatelessWidget {
  static const int _maxTitleLength = 80;

  final List<DiaryAspect> unfilledAspects;
  final int currentIndex;
  final bool showTitleInput;
  final bool hasDraft;
  final bool isSaving;
  final String? infoNote;
  final TextEditingController titleController;
  final TextEditingController currentAspectController;
  final Set<String> draftedAspectIds;
  final VoidCallback onPreviousAspect;
  final VoidCallback onNextAspect;
  final VoidCallback onSave;

  const HomeDiaryFormSection({
    super.key,
    required this.unfilledAspects,
    required this.currentIndex,
    required this.showTitleInput,
    required this.hasDraft,
    required this.isSaving,
    this.infoNote,
    required this.titleController,
    required this.currentAspectController,
    required this.draftedAspectIds,
    required this.onPreviousAspect,
    required this.onNextAspect,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    if (unfilledAspects.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    final safeIndex = currentIndex.clamp(0, unfilledAspects.length - 1);
    final aspect = unfilledAspects[safeIndex];
    final canGoPrev = safeIndex > 0;
    final canGoNext = safeIndex < unfilledAspects.length - 1;
    final minChars = DiaryService.minCharsPerAspect;
    final hasGuideDescription = DiaryAspectInfoSheet.resolveDescription(
      context,
      aspect,
    ).trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Judul Aspek + Tombol Info + Panah Kiri & Kanan (Centered)
        Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                tooltip: context.tr('home_diary_aspek_sebelumnya'),
                padding: EdgeInsets.zero,
                onPressed: canGoPrev ? onPreviousAspect : null,
                icon: Icon(
                  Icons.chevron_left_rounded,
                  size: 24,
                  color: canGoPrev
                      ? AppColors.forestGreen
                      : AppColors.forestGreen.withValues(alpha: 0.22),
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: draftedAspectIds.contains(aspect.aspectId)
                          ? AppColors.sand
                          : AppColors.softMint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      aspect.icon,
                      size: 16,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      aspect.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextTheme.cardTitle(),
                    ),
                  ),
                  if (hasGuideDescription) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: context.tr('diary_info_panduan_tooltip'),
                      child: InkWell(
                        onTap: () => DiaryAspectInfoSheet.show(context, aspect),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.forestGreen.withValues(
                              alpha: 0.68,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                tooltip: context.tr('home_diary_aspek_berikutnya'),
                padding: EdgeInsets.zero,
                onPressed: canGoNext ? onNextAspect : null,
                icon: Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: canGoNext
                      ? AppColors.forestGreen
                      : AppColors.forestGreen.withValues(alpha: 0.22),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Teks Deskripsi / Pertanyaan Reflektif Aspek Aktif
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              DiaryAspectInfoSheet.resolveQuestion(context, aspect),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.mutedText,
                height: 1.45,
              ),
            ),
          ),
        ),

        if (infoNote != null && infoNote!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              infoNote!,
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.forestGreen.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        if (hasDraft) ...[
          const SizedBox(height: 8),
          Center(
            child: Pill(
              icon: Icons.cloud_done_outlined,
              label: context.tr('diary_draft_tersimpan'),
              backgroundColor: AppColors.softMint,
              foregroundColor: AppColors.forestGreen,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            ),
          ),
        ],
        const SizedBox(height: 14),

        // Input Judul Diary 1 Baris (tampil saat belum ada diary hari ini)
        if (showTitleInput) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.18),
              ),
            ),
            child: TextField(
              controller: titleController,
              enabled: !isSaving,
              maxLines: 1,
              maxLength: _maxTitleLength,
              textCapitalization: TextCapitalization.sentences,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.forestGreen,
              ),
              decoration: InputDecoration(
                hintText: context.tr('diary_hint_judul'),
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText.withValues(alpha: 0.8),
                ),
                counterText: '',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Area TextField Isi Aspek dengan Live Guard Minimal Karakter
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: currentAspectController,
          builder: (context, value, _) {
            final trimmedLen = value.text.trim().length;
            final isTooShort = trimmedLen > 0 && trimmedLen < minChars;
            final isValidDraft = trimmedLen >= minChars;
            final remaining = (minChars - trimmedLen).clamp(0, minChars);
            final isNearLimit = value.text.length >= (aspect.maxChar * 0.9);

            final borderColor = isTooShort
                ? AppColors.errorRed.withValues(alpha: 0.55)
                : isValidDraft
                ? AppColors.forestGreen.withValues(alpha: 0.35)
                : AppColors.forestGreen.withValues(alpha: 0.16);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 118),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                  ),
                  child: TextField(
                    key: ValueKey('home_diary_input_${aspect.aspectId}'),
                    controller: currentAspectController,
                    enabled: !isSaving,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: aspect.maxChar,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.bodyText,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: context.tr('diary_hint_refleksi'),
                      hintStyle: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText.withValues(alpha: 0.8),
                      ),
                      counterText: '',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: isTooShort
                          ? Text(
                              context.tr(
                                'diary_guard_min_karakter',
                                params: {
                                  'min': minChars,
                                  'remaining': remaining,
                                },
                              ),
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Text(
                      '${value.text.length}/${aspect.maxChar}',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: isNearLimit
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isNearLimit
                            ? AppColors.errorRed
                            : AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),

        // Tombol Save Story
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: isSaving ? null : onSave,
            icon: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.pureWhite,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 19),
            label: Text(context.tr('home_diary_tombol_simpan_awal')),
          ),
        ),
      ],
    );
  }
}
