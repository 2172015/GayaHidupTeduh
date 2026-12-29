/// Section Me & My Everyday Story (3 State + Form Inline) untuk halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../models/diary/diary.dart';
import '../../../../models/diary/diary_aspect.dart';
import '../../../../services/ai_summary_service.dart';
import '../../../../services/diary_analysis_service.dart';
import '../../../../services/diary_service.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';
import 'home_diary_form_section.dart';

/// Section *Me & My Everyday Story* pada Beranda:
/// 1. Belum ada diary hari ini -> langsung form inline (aspek + panah kiri/kanan, deskripsi, judul, isi, Save Story).
/// 2. Diary hari ini sudah ada (< 2 aspek terisi) -> langsung form inline aspek tersisa.
/// 3. Diary hari ini >= 2 aspek terisi -> judul "Me & My Everyday Story" + Ringkasan AI polos;
///    bila belum lengkap tampilkan peringatan + tombol Lengkapi Diary; bila sudah lengkap tanpa tombol.
class DiaryAiSummarySection extends DefaultSection {
  final DiaryAnalysisResult analysis;
  final Diary? todayDiary;
  final List<DiaryAspect> allAspects;
  final int currentAspectIndex;
  final TextEditingController titleController;
  final TextEditingController? currentAspectController;
  final Set<String> draftedAspectIds;
  final bool hasDraft;
  final bool isSavingDiary;
  final VoidCallback onPreviousAspect;
  final VoidCallback onNextAspect;
  final VoidCallback onSaveDiary;
  final VoidCallback onOpenFullDiary;

  const DiaryAiSummarySection({
    super.key,
    required this.analysis,
    required this.todayDiary,
    required this.allAspects,
    required this.currentAspectIndex,
    required this.titleController,
    required this.currentAspectController,
    required this.draftedAspectIds,
    required this.hasDraft,
    required this.isSavingDiary,
    required this.onPreviousAspect,
    required this.onNextAspect,
    required this.onSaveDiary,
    required this.onOpenFullDiary,
  }) : super(
         padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
         showBottomDivider: true,
       );

  List<DiaryAspect> _unfilledAspects(Diary? diary) {
    if (diary == null) return allAspects;
    return diary.details
        .where((detail) => (detail.content?.trim() ?? '').isEmpty)
        .map((detail) => detail.aspect)
        .toList();
  }

  Widget _buildInlineForm({
    required List<DiaryAspect> unfilled,
    required bool showTitleInput,
    String? infoNote,
  }) {
    final controller = currentAspectController;
    if (unfilled.isEmpty || controller == null) {
      return const SizedBox.shrink();
    }

    return HomeDiaryFormSection(
      unfilledAspects: unfilled,
      currentIndex: currentAspectIndex,
      showTitleInput: showTitleInput,
      hasDraft: hasDraft,
      isSaving: isSavingDiary,
      infoNote: infoNote,
      titleController: titleController,
      currentAspectController: controller,
      draftedAspectIds: draftedAspectIds,
      onPreviousAspect: onPreviousAspect,
      onNextAspect: onNextAspect,
      onSave: onSaveDiary,
    );
  }

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final diary = todayDiary;
    final unfilled = _unfilledAspects(diary);

    // STATE 1: Belum ada diary hari ini -> langsung form inline tanpa header "Me & My Everyday Story"
    if (diary == null) {
      if (unfilled.isNotEmpty && currentAspectController != null) {
        return _buildInlineForm(unfilled: unfilled, showTitleInput: true);
      }
      return SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: onOpenFullDiary,
          icon: const Icon(Icons.edit_note_rounded, size: 20),
          label: Text(context.tr('home_diary_tombol_tulis')),
        ),
      );
    }

    final totalAspects = diary.details.length;
    final filledCount = totalAspects - unfilled.length;

    // STATE 2: Diary hari ini sudah ada, tetapi baru < 2 aspek terisi -> langsung form inline aspek tersisa
    if (filledCount < DiaryService.minAspectsForAiSummary) {
      return _buildInlineForm(
        unfilled: unfilled,
        showTitleInput: false,
        infoNote: context.tr('home_diary_min_aspek_info'),
      );
    }

    // STATE 3: Diary hari ini >= 2 aspek terisi -> Header "Me & My Everyday Story" + AI Summary
    final isPending =
        AiSummaryService.isPending(
          diary.aiSummary,
          referenceTime: diary.updatedAt,
        ) ||
        analysis.isAiPending;

    final summaryText = AiSummaryService.hasCompletedSummary(diary.aiSummary)
        ? diary.aiSummary!.trim()
        : analysis.summary;
    final headlineText = diary.title.trim().isNotEmpty
        ? diary.title.trim()
        : analysis.headline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header "Me & My Everyday Story" (hanya muncul di State 3 bersama AI Summary)
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.softMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_stories_outlined,
                size: 19,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Me & My Everyday Story',
                style: AppTextTheme.cardTitle(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Badge Status AI Summary
        Pill(
          icon: isPending
              ? Icons.hourglass_top_rounded
              : Icons.auto_awesome_rounded,
          label: context.tr(
            isPending ? 'ai_summary_pending_badge' : 'home_diary_ringkasan_ai',
          ),
          backgroundColor: AppColors.sand,
          foregroundColor: AppColors.bodyText,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 12),

        // Konten AI Summary Polos (tanpa EditorialHighlight bar, warna body normal)
        Text(
          headlineText,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.forestGreen,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 6),
        if (isPending)
          Row(
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.forestGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('ai_summary_pending'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          )
        else
          Text(
            summaryText,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.bodyText,
              height: 1.55,
            ),
          ),

        // Jika masih ada aspek belum terisi -> tampilkan peringatan + tombol Lengkapi Diary
        // Jika sudah lengkap semua aspek -> tidak ada peringatan dan tidak ada tombol
        if (unfilled.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.sand.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.forestGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr(
                      'home_diary_peringatan_belum_lengkap',
                      params: {'count': unfilled.length},
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.bodyText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onOpenFullDiary,
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: Text(context.tr('home_diary_tombol_lengkapi')),
            ),
          ),
        ],
      ],
    );
  }
}
