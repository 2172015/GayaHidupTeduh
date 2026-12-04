/// Model relasional yang menyimpan skor tiap dimensi emosi per check-in.
library;

import 'mood_dimension.dart';

/// Entitas penghubung (*junction model*) antara [MoodRecord] dan [MoodDimension].
///
/// Mengunci snapshot [dimension] saat check-in disimpan agar riwayat lama tetap
/// utuh meskipun daftar dimensi aktif berubah di masa mendatang.
class MoodDetail {
  /// Pengenal unik baris detail (Primary Key).
  final String detailId;

  /// Foreign Key yang merujuk ke [MoodRecord.moodId].
  final String moodId;

  /// Foreign Key yang merujuk ke [MoodDimension.dimensionId].
  final String dimensionId;

  /// Snapshot metadata [MoodDimension] yang melekat pada check-in ini.
  final MoodDimension dimension;

  /// Skor intensitas emosi pada rentang Likert `1–5`.
  final int score;

  const MoodDetail({
    required this.detailId,
    required this.moodId,
    required this.dimensionId,
    required this.dimension,
    required this.score,
  });

  /// Skor keseimbangan efektif setelah memperhitungkan valensi positif/negatif.
  int get effectiveBalanceScore => dimension.effectiveBalanceScore(score);

  /// Label Likert untuk skor yang tersimpan (contoh: `'Sangat Bahagia'`).
  String get scoreLabel => dimension.labelForScore(score);

  /// Membuat salinan [MoodDetail] dengan skor atau dimensi yang diperbarui.
  MoodDetail copyWith({
    String? detailId,
    String? moodId,
    String? dimensionId,
    MoodDimension? dimension,
    int? score,
  }) {
    return MoodDetail(
      detailId: detailId ?? this.detailId,
      moodId: moodId ?? this.moodId,
      dimensionId: dimensionId ?? this.dimensionId,
      dimension: dimension ?? this.dimension,
      score: score ?? this.score,
    );
  }

  /// Memetakan respons JSON API menjadi objek [MoodDetail].
  factory MoodDetail.fromJson(Map<String, dynamic> json) {
    final dimJson = json['dimension'] as Map<String, dynamic>?;
    final parsedDimension = dimJson != null
        ? MoodDimension.fromJson(dimJson)
        : MoodDimension(
            dimensionId: json['dimension_id']?.toString() ?? '',
            label: json['label']?.toString() ?? 'Emosi',
            question: json['question']?.toString() ?? '',
            assetPath:
                json['asset_path']?.toString() ??
                'assets/images/moodtracker/Bahagia.png',
            isNegative: json['is_negative'] as bool? ?? false,
          );

    final rawScore = json['score'] as int? ?? 3;
    return MoodDetail(
      detailId: json['detail_id']?.toString() ?? '',
      moodId: json['mood_id']?.toString() ?? '',
      dimensionId:
          json['dimension_id']?.toString() ?? parsedDimension.dimensionId,
      dimension: parsedDimension,
      score: rawScore.clamp(1, parsedDimension.maxScore),
    );
  }

  /// Mengonversi objek [MoodDetail] menjadi format JSON.
  Map<String, dynamic> toJson() {
    return {
      'detail_id': detailId,
      'mood_id': moodId,
      'dimension_id': dimensionId,
      'score': score,
    };
  }
}
