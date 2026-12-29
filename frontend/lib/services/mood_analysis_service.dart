/// Modul layanan analisis ringkasan suasana hati harian (AI Summary + fallback rule-based).
library;

import '../core/l10n/app_i18n.dart';
import '../models/mood/mood_detail.dart';
import '../models/mood/mood_level.dart';
import '../models/mood/mood_record.dart';
import 'ai_summary_service.dart';

/// Hasil sintesis analisis menyeluruh untuk satu catatan [MoodRecord].
class MoodOverallAnalysis {
  final MoodLevel overallLevel;
  final double averageScore;
  final String headline;
  final String summary;
  final bool isAiGenerated;
  final bool isAiPending;

  const MoodOverallAnalysis({
    required this.overallLevel,
    required this.averageScore,
    required this.headline,
    required this.summary,
    this.isAiGenerated = false,
    this.isAiPending = false,
  });
}

/// Kontrak layanan analisis suasana hati keseluruhan.
abstract class MoodAnalysisService {
  MoodOverallAnalysis analyzeRecord(MoodRecord record);
}

/// Implementasi analisis keseluruhan: memprioritaskan `ai_summary` dari Gemini,
/// dan menyediakan ringkasan rule-based otomatis bila AI belum tersedia / gagal.
class RuleBasedMoodAnalysisService implements MoodAnalysisService {
  const RuleBasedMoodAnalysisService();

  @override
  MoodOverallAnalysis analyzeRecord(MoodRecord record) {
    final ordered = record.orderedDetails;
    final avg = record.overallAverage;
    final level = record.overallLevel;

    MoodDetail? strongestPositive;
    MoodDetail? lowestPositive;
    MoodDetail? highestNegative;

    for (final detail in ordered) {
      if (detail.dimension.isNegative) {
        if (highestNegative == null || detail.score > highestNegative.score) {
          highestNegative = detail;
        }
      } else {
        if (strongestPositive == null ||
            detail.score > strongestPositive.score) {
          strongestPositive = detail;
        }
        if (lowestPositive == null || detail.score < lowestPositive.score) {
          lowestPositive = detail;
        }
      }
    }

    final isPending = AiSummaryService.isPending(
      record.aiSummary,
      referenceTime: record.updatedAt,
    );
    final hasAiSummary = AiSummaryService.hasCompletedSummary(record.aiSummary);

    return MoodOverallAnalysis(
      overallLevel: level,
      averageScore: avg,
      headline: _overallHeadline(level),
      summary: isPending
          ? AppI18n.t('ai_summary_pending')
          : hasAiSummary
          ? record.aiSummary!.trim()
          : _composeOverallSummary(
              level: level,
              strongestPositive: strongestPositive,
              lowestPositive: lowestPositive,
              highestNegative: highestNegative,
            ),
      isAiGenerated: hasAiSummary,
      isAiPending: isPending,
    );
  }

  String _overallHeadline(MoodLevel level) {
    return switch (level) {
      MoodLevel.veryLow => AppI18n.t('mood_ai_very_low_judul'),
      MoodLevel.low => AppI18n.t('mood_ai_low_judul'),
      MoodLevel.balance => AppI18n.t('mood_ai_balance_judul'),
      MoodLevel.high => AppI18n.t('mood_ai_high_judul'),
      MoodLevel.veryHigh => AppI18n.t('mood_ai_very_high_judul'),
    };
  }

  String _composeOverallSummary({
    required MoodLevel level,
    required MoodDetail? strongestPositive,
    required MoodDetail? lowestPositive,
    required MoodDetail? highestNegative,
  }) {
    final buffer = StringBuffer();

    switch (level) {
      case MoodLevel.veryLow:
        buffer.write(
          'Secara keseluruhan, beban emosional hari ini terasa cukup berat dan menguras energi batinmu. ',
        );
      case MoodLevel.low:
        buffer.write(
          'Secara keseluruhan, suasana hatimu cenderung menurun dan membutuhkan ruang jeda yang lebih ramah. ',
        );
      case MoodLevel.balance:
        buffer.write(
          'Secara keseluruhan, dinamika emosimu berada dalam rentang yang stabil dan terkendali. ',
        );
      case MoodLevel.high:
        buffer.write(
          'Secara keseluruhan, kamu mampu merawat keseimbangan emosi dengan baik sepanjang hari ini. ',
        );
      case MoodLevel.veryHigh:
        buffer.write(
          'Secara keseluruhan, kondisi batinmu berada pada tingkat harmoni dan keteduhan yang sangat tinggi. ',
        );
    }

    if (strongestPositive != null && strongestPositive.score >= 4) {
      buffer.write(
        'Aspek ${strongestPositive.dimension.label} (${strongestPositive.score}/${strongestPositive.dimension.maxScore}) menjadi penopang utama hari ini. ',
      );
    }

    final negThreshold =
        (highestNegative != null && highestNegative.dimension.maxScore <= 5)
        ? 4
        : 7;
    final posLowThreshold =
        (lowestPositive != null && lowestPositive.dimension.maxScore <= 5)
        ? 2
        : 4;

    if (highestNegative != null && highestNegative.score >= negThreshold) {
      buffer.write(
        'Di sisi lain, ${highestNegative.dimension.label} (${highestNegative.score}/${highestNegative.dimension.maxScore}) sedang cukup tinggi—berilah jeda napas perlahan atau tuangkan isi hatimu di diary.',
      );
    } else if (lowestPositive != null &&
        lowestPositive.score <= posLowThreshold) {
      buffer.write(
        'Aspek ${lowestPositive.dimension.label} (${lowestPositive.score}/${lowestPositive.dimension.maxScore}) sedang terasa rendah—luangkan waktu istirahat singkat untuk memulihkan daya.',
      );
    } else {
      buffer.write(
        'Pertahankan ritme istirahat dan refleksi harianmu agar keseimbangan ini tetap terjaga.',
      );
    }

    return buffer.toString().trim();
  }
}
