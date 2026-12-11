/// Model relasional yang menyimpan isi refleksi pengguna per aspek diary.
library;

import 'diary_aspect.dart';

class DiaryDetail {
  final String detailId;
  final String diaryId;
  final String aspectId;
  final DiaryAspect aspect;
  final String? content;
  final DateTime updatedAt;

  const DiaryDetail({
    required this.detailId,
    required this.diaryId,
    required this.aspectId,
    required this.aspect,
    this.content,
    required this.updatedAt,
  });

  bool get isFilled => content != null && content!.trim().isNotEmpty;

  DiaryDetail copyWith({
    String? detailId,
    String? diaryId,
    String? aspectId,
    DiaryAspect? aspect,
    String? content,
    bool clearContent = false,
    DateTime? updatedAt,
  }) {
    return DiaryDetail(
      detailId: detailId ?? this.detailId,
      diaryId: diaryId ?? this.diaryId,
      aspectId: aspectId ?? this.aspectId,
      aspect: aspect ?? this.aspect,
      content: clearContent ? null : (content ?? this.content),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory DiaryDetail.fromJson(Map<String, dynamic> json) {
    final rawAspect = json['diary_aspects'] ?? json['aspect'];
    final aspectJson = rawAspect is Map<String, dynamic> ? rawAspect : null;

    final diaryId = (json['diary_created_at'] ?? json['diary_id'] ?? '')
        .toString();
    final aspectId = (json['diary_aspect_id'] ?? json['aspect_id'] ?? '')
        .toString();

    final parsedAspect = aspectJson != null
        ? DiaryAspect.fromJson(aspectJson)
        : DiaryAspect(
            aspectId: aspectId,
            shortLabel: json['short_label']?.toString() ?? 'Aspek',
            title: json['aspect_title']?.toString() ?? 'Refleksi',
            question: json['question']?.toString() ?? '',
            description: json['description']?.toString() ?? '',
          );

    final resolvedAspectId = aspectId.isNotEmpty
        ? aspectId
        : parsedAspect.aspectId;

    return DiaryDetail(
      detailId: json['detail_id']?.toString() ?? '${diaryId}_$resolvedAspectId',
      diaryId: diaryId,
      aspectId: resolvedAspectId,
      aspect: parsedAspect,
      content: json['content']?.toString(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diary_created_at': diaryId,
      'diary_aspect_id': aspectId,
      'content': content,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
