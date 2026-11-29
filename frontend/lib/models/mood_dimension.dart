/// Model master dimensi emosi untuk fitur Mood Tracker.
library;

import 'package:flutter/material.dart';

import 'mood_level.dart';

/// Merepresentasikan satu dimensi emosi beserta pertanyaan reflektif,
/// ilustrasi aset, valensi positif/negatif, dan batas skor maksimal.
///
/// Dikelola secara dinamis agar daftar dimensi aktif dapat ditambah, diubah,
/// atau dinonaktifkan dari database tanpa merusak riwayat check-in lama.
class MoodDimension {
  /// Pengenal unik dimensi emosi (Primary Key, contoh: `'bahagia'`, `'cemas'`).
  final String dimensionId;

  /// Label nama emosi yang ditampilkan pada UI (contoh: `'Bahagia'`).
  final String label;

  /// Pertanyaan reflektif yang muncul pada layar check-in.
  final String question;

  /// Path ilustrasi aset untuk dimensi emosi ini.
  final String assetPath;

  /// Menandakan apakah emosi bersifat negatif (`true` untuk Cemas, Marah, Sedih).
  ///
  /// Pada emosi negatif, skor yang lebih tinggi menurunkan tingkat keseimbangan
  /// dan menampilkan warna indikator peringatan yang lebih hangat/merah.
  final bool isNegative;

  /// Batas skor maksimal (default `10`, rentang `1–10`).
  final int maxScore;

  /// Menentukan apakah dimensi ini masih aktif untuk check-in baru.
  final bool isActive;

  const MoodDimension({
    required this.dimensionId,
    required this.label,
    required this.question,
    required this.assetPath,
    required this.isNegative,
    this.maxScore = 10,
    this.isActive = true,
  });

  /// Daftar ID dimensi aktif yang dimuat saat pengguna melakukan check-in baru.
  static const List<String> activeDimensionIds = [
    'bahagia',
    'puas',
    'energi',
    'cemas',
    'marah',
    'sedih',
    'tenang',
  ];

  /// Urutan tampilan dimensi pada kartu rincian riwayat mood.
  static const List<String> historyOrderIds = [
    'bahagia',
    'tenang',
    'puas',
    'energi',
    'cemas',
    'marah',
    'sedih',
  ];

  /// Daftar master 7 dimensi emosi bawaan aplikasi **Gaya Hidup Teduh**.
  static const List<MoodDimension> defaultMasterDimensions = [
    MoodDimension(
      dimensionId: 'bahagia',
      label: 'Bahagia',
      question: 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?',
      assetPath: 'assets/images/moodtracker/Bahagia.png',
      isNegative: false,
    ),
    MoodDimension(
      dimensionId: 'puas',
      label: 'Puas',
      question: 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?',
      assetPath: 'assets/images/moodtracker/Puas.png',
      isNegative: false,
    ),
    MoodDimension(
      dimensionId: 'energi',
      label: 'Energi',
      question: 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?',
      assetPath: 'assets/images/moodtracker/Energi.png',
      isNegative: false,
    ),
    MoodDimension(
      dimensionId: 'cemas',
      label: 'Cemas',
      question: 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?',
      assetPath: 'assets/images/moodtracker/Cemas.png',
      isNegative: true,
    ),
    MoodDimension(
      dimensionId: 'marah',
      label: 'Marah',
      question: 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?',
      assetPath: 'assets/images/moodtracker/Marah.png',
      isNegative: true,
    ),
    MoodDimension(
      dimensionId: 'sedih',
      label: 'Sedih',
      question: 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?',
      assetPath: 'assets/images/moodtracker/Sedih.png',
      isNegative: true,
    ),
    MoodDimension(
      dimensionId: 'tenang',
      label: 'Tenang',
      question: 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?',
      assetPath: 'assets/images/moodtracker/Tenang.png',
      isNegative: false,
    ),
  ];

  /// Mengonversi skor mentah (`1–10`) menjadi skor keseimbangan (`1–10`)
  /// dengan membalik nilai untuk emosi negatif (`11 - score`).
  int effectiveBalanceScore(int rawScore) {
    final clamped = rawScore.clamp(1, maxScore);
    return isNegative ? ((maxScore + 1) - clamped) : clamped;
  }

  /// Menentukan warna *progress bar* pada kartu rincian berdasarkan skor `1–10`.
  Color barColorForScore(int rawScore) {
    return MoodLevel.fromScore(effectiveBalanceScore(rawScore)).activeColor;
  }

  /// Menghitung rata-rata keseimbangan seluruh dimensi pada skala `1.0–10.0`.
  static double calculateOverallAverage({
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) {
    if (dimensions.isEmpty) return 5.5;

    double total = 0;
    for (final dimension in dimensions) {
      final raw = scoresByDimensionId[dimension.dimensionId] ?? 5;
      total += dimension.effectiveBalanceScore(raw);
    }
    return total / dimensions.length;
  }

  /// Membuat salinan [MoodDimension] dengan pembaruan properti tertentu.
  MoodDimension copyWith({
    String? dimensionId,
    String? label,
    String? question,
    String? assetPath,
    bool? isNegative,
    int? maxScore,
    bool? isActive,
  }) {
    return MoodDimension(
      dimensionId: dimensionId ?? this.dimensionId,
      label: label ?? this.label,
      question: question ?? this.question,
      assetPath: assetPath ?? this.assetPath,
      isNegative: isNegative ?? this.isNegative,
      maxScore: maxScore ?? this.maxScore,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Memetakan respons JSON API menjadi objek [MoodDimension].
  factory MoodDimension.fromJson(Map<String, dynamic> json) {
    return MoodDimension(
      dimensionId: json['dimension_id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      assetPath:
          json['asset_path']?.toString() ??
          'assets/images/moodtracker/Bahagia.png',
      isNegative: json['is_negative'] as bool? ?? false,
      maxScore: json['max_score'] as int? ?? 10,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  /// Mengonversi objek [MoodDimension] menjadi format JSON.
  Map<String, dynamic> toJson() {
    return {
      'dimension_id': dimensionId,
      'label': label,
      'question': question,
      'asset_path': assetPath,
      'is_negative': isNegative,
      'max_score': maxScore,
      'is_active': isActive,
    };
  }
}
