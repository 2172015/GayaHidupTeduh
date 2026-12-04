/// Section datar ringkasan analisis refleksi diary untuk halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../services/diary_analysis_service.dart';
import '../../../../widgets/display/editorial_highlight.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

/// Section *Me & My Everyday Story* yang mewarisi [DefaultSection] dengan
/// ikon buku di [leading], lencana [Pill] *Ringkasan AI*, blok [EditorialHighlight],
/// serta tombol tulis baru jika hari ini belum ada catatan diary.
class DiaryAiSummarySection extends DefaultSection {
  /// Hasil analisis ringkasan diary pengguna.
  final DiaryAnalysisResult analysis;

  /// Aksi saat tombol **"Tulis Refleksi Baru Hari Ini"** diketuk.
  final VoidCallback onWriteTodayTap;

  DiaryAiSummarySection({
    super.key,
    required this.analysis,
    required this.onWriteTodayTap,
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
         padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
         headerSpacing: 10,
         showBottomDivider: true,
       );

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Pill(
          icon: Icons.auto_awesome_rounded,
          label: 'Ringkasan AI',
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

        if (!analysis.hasDiaryToday) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onWriteTodayTap,
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text('Tulis Refleksi Baru Hari Ini'),
            ),
          ),
        ],
      ],
    );
  }
}
