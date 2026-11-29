/// Kartu analisis suasana hati keseluruhan dan per dimensi emosi.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../models/mood_record.dart';
import '../../../services/mood_analysis_service.dart';
import '../../../widgets/cards/default_card.dart';

/// Kartu yang menampilkan hasil analisis check-in suasana hati pada [MoodHistoryScreen].
///
/// Memadukan:
/// - Tingkat keseimbangan keseluruhan ([MoodOverallAnalysis.overallLevel]) dan skor rata-rata.
/// - Narasi analisis menyeluruh (*synthesis*).
/// - Pemilih interaktif per dimensi untuk melihat analisis spesifik per kelompok 2 poin
///   (`1–2`, `3–4`, `5–6`, `7–8`, `9–10`).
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

    return DefaultCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Tanggal & Badge Mood Level Keseluruhan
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
                  horizontal: 10,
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

          // Judul Analisis Keseluruhan
          Text(
            analysis.headline,
            style: AppTextTheme.cardTitle(fontSize: 16.5),
          ),
          const SizedBox(height: 6),

          // Narasi Analisis Keseluruhan
          Text(
            analysis.summary,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.bodyText,
            ),
          ),

          if (dimensionAnalyses.isNotEmpty &&
              activeDimensionAnalysis != null) ...[
            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.14),
            ),
            const SizedBox(height: 12),

            const Text(
              'Analisis per Dimensi',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 8),

            // Chip Pemilih Dimensi
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: dimensionAnalyses.map((item) {
                  final isSelected =
                      item.dimension.dimensionId ==
                      activeDimensionAnalysis!.dimension.dimensionId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text('${item.dimension.label} (${item.score})'),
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
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.pureWhite
                            : AppColors.forestGreen,
                      ),
                      side: BorderSide(
                        color: AppColors.forestGreen.withValues(alpha: 0.28),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),

            // Kotak Detail Analisis Dimensi Terpilih (Skor 2, 4, 6, 8, atau 10)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          activeDimensionAnalysis.headline,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sand.withValues(alpha: 0.55),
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
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.bodyText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Saran: ${activeDimensionAnalysis.suggestion}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
