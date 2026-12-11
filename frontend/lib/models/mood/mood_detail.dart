/// Model relasional yang menyimpan skor tiap dimensi emosi per check-in.
library;

import 'mood_dimension.dart';

class MoodDetail {
  final String detailId;
  final String moodId;
  final String dimensionId;
  final MoodDimension dimension;
  final int score;

  const MoodDetail({
    required this.detailId,
    required this.moodId,
    required this.dimensionId,
    required this.dimension,
    required this.score,
  });

  int get effectiveBalanceScore => dimension.effectiveBalanceScore(score);
  String get scoreLabel => dimension.labelForScore(score);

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

  factory MoodDetail.fromJson(Map<String, dynamic> json) {
    final rawDim = json['mood_dimensions'] ?? json['dimension'];
    final dimJson = rawDim is Map<String, dynamic> ? rawDim : null;

    final moodId = (json['mood_record_created_at'] ?? json['mood_id'] ?? '')
        .toString();
    final dimId = (json['mood_dimension_id'] ?? json['dimension_id'] ?? '')
        .toString();

    final parsedDimension = dimJson != null
        ? MoodDimension.fromJson(dimJson)
        : MoodDimension(
            dimensionId: dimId,
            label: (json['dimension'] ?? json['label'] ?? 'Emosi').toString(),
            question: json['question']?.toString() ?? '',
            assetPath:
                json['asset_path']?.toString() ??
                'assets/images/moodtracker/Bahagia.png',
            isNegative: json['is_negative'] as bool? ?? false,
          );

    final resolvedDimId = dimId.isNotEmpty
        ? dimId
        : parsedDimension.dimensionId;
    final rawScore = (json['score'] as num?)?.toInt() ?? 3;

    return MoodDetail(
      detailId: json['detail_id']?.toString() ?? '${moodId}_$resolvedDimId',
      moodId: moodId,
      dimensionId: resolvedDimId,
      dimension: parsedDimension,
      score: rawScore.clamp(1, parsedDimension.maxScore),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mood_record_created_at': moodId,
      'mood_dimension_id': dimensionId,
      'score': score,
    };
  }
}
