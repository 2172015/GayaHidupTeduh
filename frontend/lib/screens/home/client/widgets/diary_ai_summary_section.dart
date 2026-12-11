/// Section Me & My Everyday Story (3 State) untuk halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../models/diary/diary.dart';
import '../../../../models/diary/diary_aspect.dart';
import '../../../../services/diary_analysis_service.dart';
import '../../../../widgets/display/editorial_highlight.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

/// Section *Me & My Everyday Story* pada Beranda dengan 3 state:
/// 1. Belum ada diary hari ini -> ajakan + tombol tulis diary baru.
/// 2. Diary hari ini belum lengkap -> daftar aspek yang belum terisi + tombol edit.
/// 3. Diary hari ini lengkap semua aspek -> Ringkasan AI + tombol lihat/ubah.
class DiaryAiSummarySection extends DefaultSection {
  /// Hasil analisis ringkasan diary pengguna.
  final DiaryAnalysisResult analysis;

  /// Catatan diary hari ini (bernilai `null` jika belum dibuat hari ini).
  final Diary? todayDiary;

  /// Aksi saat tombol **"Tulis Cerita Hari Ini"** diketuk.
  final VoidCallback onWriteTodayTap;

  /// Aksi saat tombol **"Lengkapi / Lihat Diary Hari Ini"** diketuk.
  final VoidCallback onEditTodayTap;

  DiaryAiSummarySection({
    super.key,
    required this.analysis,
    required this.todayDiary,
    required this.onWriteTodayTap,
    required this.onEditTodayTap,
  }) : super(
         leading: Container(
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
         title: 'Me & My Everyday Story',
         titleStyle: AppTextTheme.cardTitle(),
         padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
         headerSpacing: 12,
         showBottomDivider: true,
       );

  List<DiaryAspect> _unfilledAspects(Diary diary) {
    return diary.details
        .where((detail) => (detail.content?.trim() ?? '').isEmpty)
        .map((detail) => detail.aspect)
        .toList();
  }

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final diary = todayDiary;

    // STATE 1: Belum ada diary hari ini
    if (diary == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('home_diary_belum_judul'),
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.forestGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('home_diary_belum_deskripsi'),
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onWriteTodayTap,
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: Text(context.tr('home_diary_tombol_tulis')),
            ),
          ),
        ],
      );
    }

    final totalAspects = diary.details.length;
    final unfilled = _unfilledAspects(diary);
    final filledCount = totalAspects - unfilled.length;

    // STATE 2: Diary hari ini sudah ada, namun belum semua aspek terisi
    if (unfilled.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Pill(
                icon: Icons.pending_actions_rounded,
                label: context.tr(
                  'home_diary_progres_pill',
                  params: {'filled': filledCount, 'total': totalAspects},
                ),
                backgroundColor: AppColors.sand,
                foregroundColor: AppColors.bodyText,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            diary.title,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.forestGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('home_diary_belum_lengkap_label'),
            style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: unfilled.map((aspect) {
              return Pill(
                label: aspect.shortLabel,
                backgroundColor: AppColors.pureWhite,
                foregroundColor: AppColors.forestGreen,
                borderColor: AppColors.forestGreen.withValues(alpha: 0.25),
                borderRadius: 14,
                fontSize: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onEditTodayTap,
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: Text(context.tr('home_diary_tombol_lengkapi')),
            ),
          ),
        ],
      );
    }

    // STATE 3: Diary hari ini terisi lengkap semua aspek -> tampilkan Ringkasan AI
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Pill(
          icon: Icons.auto_awesome_rounded,
          label: context.tr('home_diary_ringkasan_ai'),
          backgroundColor: AppColors.sand,
          foregroundColor: AppColors.bodyText,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 12),
        EditorialHighlight(
          accentColor: AppColors.lightForestGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                analysis.headline,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestGreen,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(analysis.summary, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onEditTodayTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.forestGreen,
              side: BorderSide(
                color: AppColors.forestGreen.withValues(alpha: 0.3),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: Text(context.tr('home_diary_tombol_lihat_ubah')),
          ),
        ),
      ],
    );
  }
}
