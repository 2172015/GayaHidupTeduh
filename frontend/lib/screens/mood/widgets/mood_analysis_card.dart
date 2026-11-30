/// Bagian analisis suasana hati keseluruhan dan per dimensi emosi tanpa kotak kartu.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../models/mood_record.dart';
import '../../../services/mood_analysis_service.dart';

/// Menampilkan hasil analisis check-in suasana hati langsung di atas latar
/// layar ([AppColors.offWhite]) agar area bacaan teks lebih luas.
class MoodAnalysisCard extends StatefulWidget {
  /// Catatan check-in yang sedang ditampilkan.
  final MoodRecord record;

  /// Layanan analisis mood (default: [RuleBasedMoodAnalysisService]).
  final MoodAnalysisService analysisService;

  const MoodAnalysisCard({
    super.key,
    required this.record,
    this.analysisService = const RuleBasedMoodAnalysisService(),
  });

  @override
  State<MoodAnalysisCard> createState() => _MoodAnalysisCardState();
}

class _MoodAnalysisCardState extends State<MoodAnalysisCard> {
  String? _selectedDimensionId;

  @override
  void didUpdateWidget(covariant MoodAnalysisCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record.moodId != widget.record.moodId) {
      _selectedDimensionId = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.analysisService.analyzeRecord(widget.record);
    final level = analysis.overallLevel;
    final dimensionAnalyses = analysis.dimensionAnalyses;

    MoodDimensionAnalysis? activeDimensionAnalysis;
    if (dimensionAnalyses.isNotEmpty) {
      activeDimensionAnalysis = dimensionAnalyses.firstWhere(
        (item) => item.dimension.dimensionId == _selectedDimensionId,
        orElse: () =>
            analysis.attentionHighlight ??
            analysis.positiveHighlight ??
            dimensionAnalyses.first,
      );
    }

    final levelTextColor = level.useLightForeground
        ? AppColors.pureWhite
        : AppColors.bodyText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bagian 1: Analisis Keseluruhan (Full-width single padding)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.record.formattedDate,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: level.activeColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${level.label} • ${analysis.averageScore.toStringAsFixed(1)}/10',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: levelTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                analysis.headline,
                style: AppTextTheme.cardTitle(fontSize: 17.5),
              ),
              const SizedBox(height: 6),
              Text(
                analysis.summary,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: AppColors.bodyText,
                ),
              ),
            ],
          ),
        ),

        if (dimensionAnalyses.isNotEmpty &&
            activeDimensionAnalysis != null) ...[
          // Divider tipis pemisah sub-bagian analisis
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.12),
            ),
          ),

          // Bagian 2: Analisis per Dimensi (Tanpa Card dalam Card)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Analisis per Dimensi',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Chip Pemilih Dimensi (Edge-to-edge scroll agar tidak terpotong margin)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: dimensionAnalyses.map((item) {
                final isSelected =
                    item.dimension.dimensionId ==
                    activeDimensionAnalysis!.dimension.dimensionId;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item.dimension.label),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedDimensionId = item.dimension.dimensionId;
                      });
                    },
                    selectedColor: AppColors.forestGreen,
                    backgroundColor: AppColors.pureWhite,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.pureWhite
                          : AppColors.forestGreen,
                    ),
                    side: BorderSide(
                      color: AppColors.forestGreen.withValues(alpha: 0.25),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Detail Analisis Dimensi dengan Garis Aksen Kiri (Editorial Left Bar)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 3.5,
                    decoration: BoxDecoration(
                      color: activeDimensionAnalysis.dimension.barColorForScore(
                        activeDimensionAnalysis.score,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                activeDimensionAnalysis.headline,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sand.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Level ${activeDimensionAnalysis.scoreRangeLabel}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.bodyText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          activeDimensionAnalysis.insight,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.bodyText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Saran: ${activeDimensionAnalysis.suggestion}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
