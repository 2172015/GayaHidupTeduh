/// Layanan analisis ringkasan refleksi diary untuk halaman Beranda.
library;

import '../core/utils/app_clock.dart';
import '../core/l10n/app_i18n.dart';
import '../models/diary/diary.dart';
import 'ai_summary_service.dart';
import 'diary_service.dart';

class DiaryAnalysisResult {
  final String headline;
  final String summary;
  final String dominantAspectLabel;
  final int monthlyEntryCount;
  final bool hasDiaryToday;
  final bool isAiGenerated;
  final bool isAiPending;

  const DiaryAnalysisResult({
    required this.headline,
    required this.summary,
    required this.dominantAspectLabel,
    required this.monthlyEntryCount,
    required this.hasDiaryToday,
    this.isAiGenerated = false,
    this.isAiPending = false,
  });
}

class RuleBasedDiaryAnalysisService {
  const RuleBasedDiaryAnalysisService();

  bool _isToday(DateTime date) {
    final now = AppClock.now();
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  DiaryAnalysisResult analyzeDiaries(List<Diary> diaries) {
    final active = diaries.where((d) => !d.isDeleted).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final thisMonth = active.where((d) => d.isCurrentMonth).toList();
    final todayDiary = active.where((d) => _isToday(d.createdAt)).firstOrNull;
    final wroteToday = todayDiary != null;

    if (active.isEmpty) {
      return DiaryAnalysisResult(
        headline: AppI18n.t('diary_ai_kosong_judul'),
        summary: AppI18n.t('diary_ai_kosong_ringkasan'),
        dominantAspectLabel: '-',
        monthlyEntryCount: 0,
        hasDiaryToday: false,
      );
    }

    final aspectFrequency = <String, int>{};
    final aspectLabelById = <String, String>{};
    final sourceList = thisMonth.isNotEmpty ? thisMonth : active;

    for (final diary in sourceList) {
      for (final detail in diary.details) {
        if (detail.isFilled) {
          aspectFrequency[detail.aspectId] =
              (aspectFrequency[detail.aspectId] ?? 0) + 1;
          aspectLabelById[detail.aspectId] = detail.aspect.title;
        }
      }
    }

    String dominantLabel =
        active.first.details.firstOrNull?.aspect.title ?? '-';
    int highestCount = -1;
    aspectFrequency.forEach((id, count) {
      if (count > highestCount) {
        highestCount = count;
        dominantLabel = aspectLabelById[id] ?? dominantLabel;
      }
    });

    final count = thisMonth.length;
    final todayFilledCount =
        todayDiary?.details.where((d) => d.isFilled).length ?? 0;

    if (todayDiary != null &&
        todayFilledCount >= DiaryService.minAspectsForAiSummary) {
      final headlineTitle = todayDiary.title.trim().isNotEmpty
          ? todayDiary.title.trim()
          : AppI18n.t('diary_ai_hari_ini_judul');

      if (AiSummaryService.isPending(
        todayDiary.aiSummary,
        referenceTime: todayDiary.updatedAt,
      )) {
        return DiaryAnalysisResult(
          headline: headlineTitle,
          summary: AppI18n.t('ai_summary_pending'),
          dominantAspectLabel: dominantLabel,
          monthlyEntryCount: count,
          hasDiaryToday: true,
          isAiPending: true,
        );
      }

      if (AiSummaryService.hasCompletedSummary(todayDiary.aiSummary)) {
        return DiaryAnalysisResult(
          headline: headlineTitle,
          summary: todayDiary.aiSummary!.trim(),
          dominantAspectLabel: dominantLabel,
          monthlyEntryCount: count,
          hasDiaryToday: true,
          isAiGenerated: true,
        );
      }
    }

    final latestTitle = active.first.title;
    final String headline;
    final String summary;

    if (count >= 4) {
      headline = AppI18n.t('diary_ai_baik_judul');
      summary = AppI18n.t(
        'diary_ai_baik_ringkasan',
        params: {'count': count, 'title': latestTitle, 'aspect': dominantLabel},
      );
    } else if (count >= 1) {
      headline = AppI18n.t('diary_ai_awal_judul');
      summary = AppI18n.t(
        'diary_ai_awal_ringkasan',
        params: {'count': count, 'aspect': dominantLabel},
      );
    } else {
      headline = AppI18n.t('diary_ai_kembali_judul');
      summary = AppI18n.t(
        'diary_ai_kembali_ringkasan',
        params: {'title': latestTitle},
      );
    }

    return DiaryAnalysisResult(
      headline: headline,
      summary: summary,
      dominantAspectLabel: dominantLabel,
      monthlyEntryCount: count,
      hasDiaryToday: wroteToday,
    );
  }
}
