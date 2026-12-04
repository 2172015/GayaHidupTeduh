/// Bagian analisis suasana hati keseluruhan dan per dimensi emosi tanpa kotak kartu.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../services/mood_analysis_service.dart';
import '../../../../widgets/display/editorial_highlight.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

/// Menampilkan hasil analisis check-in suasana hati menggunakan [DefaultSection],
/// pemilih dimensi berbasis [Pill], dan sorotan [EditorialHighlight].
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
    final textTheme = Theme.of(context).textTheme;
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
        // Bagian 1: Analisis Keseluruhan
        DefaultSection(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          showBottomDivider: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pill(
                label:
                    '${level.label} • ${analysis.averageScore.toStringAsFixed(1)}/${widget.record.maxScore}',
                backgroundColor: level.activeColor,
                foregroundColor: levelTextColor,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 10),
              Text(analysis.headline, style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(analysis.summary, style: textTheme.bodyMedium),
            ],
          ),
        ),

        // Bagian 2: Analisis per Dimensi (Pemilih berbasis Pill + EditorialHighlight)
        if (dimensionAnalyses.isNotEmpty && activeDimensionAnalysis != null)
          DefaultSection(
            title: 'Analisis per Dimensi',
            titleStyle: textTheme.titleMedium,
            headerPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            padding: const EdgeInsets.only(bottom: 20),
            headerSpacing: 12,
            showBottomDivider: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris Pill Pemilih Dimensi (Edge-to-edge scroll tanpa terpotong margin)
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
                        child: Pill(
                          label: item.dimension.label,
                          backgroundColor: isSelected
                              ? AppColors.forestGreen
                              : AppColors.pureWhite,
                          foregroundColor: isSelected
                              ? AppColors.pureWhite
                              : AppColors.forestGreen,
                          borderColor: isSelected
                              ? AppColors.forestGreen
                              : AppColors.forestGreen.withValues(alpha: 0.25),
                          borderRadius: 18,
                          fontSize: 13,
                          animate: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          onTap: () {
                            setState(() {
                              _selectedDimensionId = item.dimension.dimensionId;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Detail Analisis Dimensi dengan EditorialHighlight
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: EditorialHighlight(
                    accentColor: activeDimensionAnalysis.dimension
                        .barColorForScore(activeDimensionAnalysis.score),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                activeDimensionAnalysis.headline,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forestGreen,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Pill(
                              label:
                                  '${activeDimensionAnalysis.dimension.labelForScore(activeDimensionAnalysis.score)} (${activeDimensionAnalysis.score}/${activeDimensionAnalysis.dimension.maxScore})',
                              backgroundColor: AppColors.sand.withValues(
                                alpha: 0.7,
                              ),
                              foregroundColor: AppColors.bodyText,
                              borderRadius: 10,
                              fontSize: 11.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activeDimensionAnalysis.insight,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Saran: ${activeDimensionAnalysis.suggestion}',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
