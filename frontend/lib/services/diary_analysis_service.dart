/// Layanan analisis ringkasan refleksi diary untuk halaman Beranda.
library;

import '../models/diary/diary.dart';

/// Hasil ringkasan analisis dari catatan diary pengguna.
class DiaryAnalysisResult {
  /// Judul utama ringkasan reflektif.
  final String headline;

  /// Paragraf ringkasan pola refleksi pengguna.
  final String summary;

  /// Label aspek yang paling sering direfleksikan bulan ini.
  final String dominantAspectLabel;

  /// Jumlah halaman cerita yang ditulis pada bulan berjalan.
  final int monthlyEntryCount;

  /// Menandakan apakah pengguna sudah membuat halaman diary pada hari ini.
  final bool hasDiaryToday;

  const DiaryAnalysisResult({
    required this.headline,
    required this.summary,
    required this.dominantAspectLabel,
    required this.monthlyEntryCount,
    required this.hasDiaryToday,
  });
}

/// Implementasi mock analisis refleksi diary berbasis pola tulisan pengguna.
class RuleBasedDiaryAnalysisService {
  const RuleBasedDiaryAnalysisService();

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  /// Menganalisis daftar [diaries] milik pengguna menjadi ringkasan singkat.
  DiaryAnalysisResult analyzeDiaries(List<Diary> diaries) {
    final active = diaries.where((d) => !d.isDeleted).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final thisMonth = active.where((d) => d.isCurrentMonth).toList();
    final wroteToday = active.any((d) => _isToday(d.createdAt));

    if (active.isEmpty) {
      return const DiaryAnalysisResult(
        headline: 'Mulai Lembar Ceritamu Hari Ini',
        summary: 'Belum ada catatan refleksi yang tersimpan. Luangkan beberapa menit untuk menuliskan syukur dan perasaanmu hari ini.',
        dominantAspectLabel: '5 Aspek Kehidupan',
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

    String dominantLabel = 'Me & My God';
    int highestCount = -1;
    aspectFrequency.forEach((id, count) {
      if (count > highestCount) {
        highestCount = count;
        dominantLabel = aspectLabelById[id] ?? dominantLabel;
      }
    });

    final latestTitle = active.first.title;
    final count = thisMonth.length;

    final String headline;
    final String summary;

    if (count >= 4) {
      headline = 'Ritme Refleksimu Terjaga Baik';
      summary =
          'Kamu sudah mencatat $count cerita bulan ini, termasuk "$latestTitle". Aspek $dominantLabel paling konsisten hadir dalam tulisanmu.';
    } else if (count >= 1) {
      headline = 'Langkah Positif dalam Bercerita';
      summary =
          'Tercatat $count refleksi bulan ini dengan sorotan utama pada $dominantLabel. Melanjutkan kebiasaan kecil ini membantu menjaga kejernihan pikiran.';
    } else {
      headline = 'Saatnya Menyapa Dirimu Kembali';
      summary =
          'Cerita terakhirmu berjudul "$latestTitle". Mari lanjutkan refleksi bulan ini melalui 5 aspek kehidupan.';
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
