/// Model master dimensi emosi untuk fitur Mood Tracker (skala Likert 1–5).
library;

import 'package:flutter/material.dart';

import 'mood_level.dart';

/// Merepresentasikan satu dimensi emosi beserta pertanyaan reflektif,
/// ilustrasi aset, valensi positif/negatif, label skala Likert, dan batas skor.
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

  /// Batas skor maksimal (default `5`, rentang Likert `1–5`).
  final int maxScore;

  /// Daftar label deskriptif skala Likert dari skor `1` hingga [maxScore].
  final List<String> scaleLabels;

  /// Menentukan apakah dimensi ini masih aktif untuk check-in baru.
  final bool isActive;

  const MoodDimension({
    required this.dimensionId,
    required this.label,
    required this.question,
    required this.assetPath,
    required this.isNegative,
    this.maxScore = 5,
    this.scaleLabels = const [],
    this.isActive = true,
  });

  /// Daftar ID dimensi aktif yang dimuat saat check-in baru
  /// (seluruh emosi positif terlebih dahulu, dilanjutkan emosi negatif).
  static const List<String> activeDimensionIds = [
    'bahagia',
    'tenang',
    'puas',
    'energi',
    'cemas',
    'marah',
    'sedih',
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
    // Emosi Positif
    MoodDimension(
      dimensionId: 'bahagia',
      label: 'Bahagia',
      question: 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?',
      assetPath: 'assets/images/moodtracker/Bahagia.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Bahagia',
        'Kurang Bahagia',
        'Netral',
        'Bahagia',
        'Sangat Bahagia',
      ],
    ),
    MoodDimension(
      dimensionId: 'tenang',
      label: 'Tenang',
      question: 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?',
      assetPath: 'assets/images/moodtracker/Tenang.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Tenang',
        'Kurang Tenang',
        'Netral',
        'Tenang',
        'Sangat Tenang',
      ],
    ),
    MoodDimension(
      dimensionId: 'puas',
      label: 'Puas',
      question: 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?',
      assetPath: 'assets/images/moodtracker/Puas.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Puas',
        'Kurang Puas',
        'Netral',
        'Puas',
        'Sangat Puas',
      ],
    ),
    MoodDimension(
      dimensionId: 'energi',
      label: 'Energi',
      question: 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?',
      assetPath: 'assets/images/moodtracker/Energi.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Berenergi',
        'Kurang Berenergi',
        'Netral',
        'Berenergi',
        'Sangat Berenergi',
      ],
    ),

    // Emosi Negatif
    MoodDimension(
      dimensionId: 'cemas',
      label: 'Cemas',
      question: 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?',
      assetPath: 'assets/images/moodtracker/Cemas.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Cemas',
        'Sedikit Cemas',
        'Cukup Cemas',
        'Cemas',
        'Sangat Cemas',
      ],
    ),
    MoodDimension(
      dimensionId: 'marah',
      label: 'Marah',
      question: 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?',
      assetPath: 'assets/images/moodtracker/Marah.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Marah',
        'Sedikit Marah',
        'Cukup Marah',
        'Marah',
        'Sangat Marah',
      ],
    ),
    MoodDimension(
      dimensionId: 'sedih',
      label: 'Sedih',
      question: 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?',
      assetPath: 'assets/images/moodtracker/Sedih.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Sedih',
        'Sedikit Sedih',
        'Cukup Sedih',
        'Sedih',
        'Sangat Sedih',
      ],
    ),
  ];

  /// Mengembalikan label Likert untuk skor [rawScore] (`1–5`).
  String labelForScore(int rawScore) {
    final clamped = rawScore.clamp(1, maxScore);
    if (scaleLabels.length >= clamped) {
      return scaleLabels[clamped - 1];
    }

    if (isNegative) {
      return switch (clamped) {
        1 => 'Tidak $label',
        2 => 'Sedikit $label',
        3 => 'Cukup$label',
        4 => label,
        _ => 'Sangat $label',
      };
    }

    return switch (clamped) {
      1 => 'Tidak $label',
      2 => 'Kurang$label',
      3 => 'Netral',
      4 => label,
      _ => 'Sangat $label',
    };
  }

  /// Mengonversi skor mentah (`1–5`) menjadi skor keseimbangan (`1–5`)
  /// dengan membalik nilai untuk emosi negatif (`6 - score`).
  int effectiveBalanceScore(int rawScore) {
    final clamped = rawScore.clamp(1, maxScore);
    return isNegative ? ((maxScore + 1) - clamped) : clamped;
  }

  /// Menentukan warna *progress bar* pada kartu rincian berdasarkan skor `1–5`.
  Color barColorForScore(int rawScore) {
    return MoodLevel.fromScore(effectiveBalanceScore(rawScore)).activeColor;
  }

  /// Menghitung rata-rata keseimbangan seluruh dimensi pada skala `1.0–5.0`.
  static double calculateOverallAverage({
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) {
    if (dimensions.isEmpty) return 3.0;

    double total = 0;
    for (final dimension in dimensions) {
      final raw = scoresByDimensionId[dimension.dimensionId] ?? 3;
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
    List<String>? scaleLabels,
    bool? isActive,
  }) {
    return MoodDimension(
      dimensionId: dimensionId ?? this.dimensionId,
      label: label ?? this.label,
      question: question ?? this.question,
      assetPath: assetPath ?? this.assetPath,
      isNegative: isNegative ?? this.isNegative,
      maxScore: maxScore ?? this.maxScore,
      scaleLabels: scaleLabels ?? this.scaleLabels,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Memetakan respons JSON API menjadi objek [MoodDimension].
  factory MoodDimension.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['scale_labels'] as List<dynamic>?;
    return MoodDimension(
      dimensionId: json['dimension_id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      assetPath:
          json['asset_path']?.toString() ??
          'assets/images/moodtracker/Bahagia.png',
      isNegative: json['is_negative'] as bool? ?? false,
      maxScore: json['max_score'] as int? ?? 5,
      scaleLabels: rawLabels?.map((e) => e.toString()).toList() ?? const [],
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
      'scale_labels': scaleLabels,
      'is_active': isActive,
    };
  }
}
