/// Model utama hasil check-in suasana hati harian pengguna.
library;

import 'mood_detail.dart';
import 'mood_dimension.dart';
import 'mood_level.dart';

class MoodRecord {
  /// Primary Key dari tabel `mood_records` (raw ISO string `created_at` di Supabase).
  final String moodId;
  final String userId;
  final DateTime date;
  final String? aiSummary;
  final List<MoodDetail> details;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MoodRecord({
    required this.moodId,
    required this.userId,
    required this.date,
    this.aiSummary,
    required this.details,
    required this.createdAt,
    required this.updatedAt,
  });

  int get maxScore => details.isEmpty ? 5 : details.first.dimension.maxScore;

  int scoreFor(String dimensionId) {
    for (final detail in details) {
      if (detail.dimensionId == dimensionId) return detail.score;
    }
    return 3;
  }

  List<MoodDetail> get orderedDetails {
    final orderIndex = {
      for (int i = 0; i < MoodDimension.historyOrderIds.length; i++)
        MoodDimension.historyOrderIds[i]: i,
    };
    final sorted = List<MoodDetail>.from(details)
      ..sort((a, b) {
        final idxA = orderIndex[a.dimensionId] ?? 999;
        final idxB = orderIndex[b.dimensionId] ?? 999;
        if (idxA != idxB) return idxA.compareTo(idxB);
        return a.dimensionId.compareTo(b.dimensionId);
      });
    return sorted;
  }

  double get overallAverage {
    if (details.isEmpty) return 3.0;
    final dimensions = details.map((d) => d.dimension).toList();
    final scoreMap = {for (final d in details) d.dimensionId: d.score};
    return MoodDimension.calculateOverallAverage(
      dimensions: dimensions,
      scoresByDimensionId: scoreMap,
    );
  }

  MoodLevel get overallLevel => MoodLevel.fromScore(overallAverage.round());

  MoodDetail? get dominantDetail {
    if (details.isEmpty) return null;
    MoodDetail highest = orderedDetails.first;
    for (final detail in orderedDetails) {
      if (detail.score > highest.score) {
        highest = detail;
      }
    }
    return highest;
  }

  String get formattedDate => formatIndoDate(date);

  static String formatIndoDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  MoodRecord copyWith({
    String? moodId,
    String? userId,
    DateTime? date,
    String? aiSummary,
    List<MoodDetail>? details,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoodRecord(
      moodId: moodId ?? this.moodId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      aiSummary: aiSummary ?? this.aiSummary,
      details: details ?? List<MoodDetail>.from(this.details),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory MoodRecord.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at']?.toString() ?? '';
    final rawDate = (json['recorded_date'] ?? json['date'] ?? '').toString();
    final rawDetails =
        (json['mood_details'] ?? json['details']) as List<dynamic>? ?? [];

    final parsedCreatedAt = rawCreatedAt.isNotEmpty
        ? DateTime.parse(rawCreatedAt)
        : DateTime.now();

    return MoodRecord(
      moodId:
          json['mood_id']?.toString() ??
          (rawCreatedAt.isNotEmpty
              ? rawCreatedAt
              : parsedCreatedAt.toIso8601String()),
      userId:
          (json['user_data_id'] ?? json['profile_id'] ?? json['user_id'] ?? '')
              .toString(),
      date: rawDate.isNotEmpty ? DateTime.parse(rawDate) : parsedCreatedAt,
      aiSummary: json['ai_summary']?.toString(),
      details: rawDetails
          .whereType<Map<String, dynamic>>()
          .map(MoodDetail.fromJson)
          .toList(),
      createdAt: parsedCreatedAt,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': moodId,
      'user_data_id': userId,
      'recorded_date': date.toIso8601String().split('T').first,
      'ai_summary': aiSummary,
    };
  }
}
