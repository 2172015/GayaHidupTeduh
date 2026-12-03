/// Model utama hasil check-in suasana hati harian pengguna.
library;

import 'mood_detail.dart';
import 'mood_dimension.dart';
import 'mood_level.dart';

/// Merepresentasikan satu catatan check-in mood harian milik pengguna beserta
/// seluruh rincian skor per dimensi ([details]).
class MoodRecord {
  /// Pengenal unik catatan check-in (Primary Key).
  final String moodId;

  /// Foreign Key ID pengguna pemilik catatan.
  final String userId;

  /// Tanggal kalender lokal pelaksanaan check-in.
  final DateTime date;

  /// Daftar relasi skor tiap dimensi emosi ([MoodDetail]).
  final List<MoodDetail> details;

  /// Waktu catatan dibuat.
  final DateTime createdAt;

  /// Waktu catatan diperbarui.
  final DateTime updatedAt;

  const MoodRecord({
    required this.moodId,
    required this.userId,
    required this.date,
    required this.details,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Batas skor maksimal pada catatan ini (default `5`).
  int get maxScore => details.isEmpty ? 5 : details.first.dimension.maxScore;

  /// Mengambil skor untuk [dimensionId] tertentu (default `3`).
  int scoreFor(String dimensionId) {
    for (final detail in details) {
      if (detail.dimensionId == dimensionId) return detail.score;
    }
    return 3;
  }

  /// Daftar [details] yang diurutkan mengikuti [MoodDimension.historyOrderIds],
  /// tetap menyertakan dimensi tambahan lain jika ada di masa depan.
  List<MoodDetail> get orderedDetails {
    final orderIndex = {
      for (int i = 0; i < MoodDimension.historyOrderIds.length; i++)
        MoodDimension.historyOrderIds[i]: i,
    };
    final sorted = List<MoodDetail>.from(details)
      ..sort((a, b) {
        final idxA = orderIndex[a.dimensionId] ?? 999;
        final idxB = orderIndex[b.dimensionId] ?? 999;
        return idxA.compareTo(idxB);
      });
    return sorted;
  }

  /// Rata-rata keseimbangan seluruh dimensi pada skala `1.0–5.0`.
  double get overallAverage {
    if (details.isEmpty) return 3.0;
    final dimensions = details.map((d) => d.dimension).toList();
    final scoreMap = {for (final d in details) d.dimensionId: d.score};
    return MoodDimension.calculateOverallAverage(
      dimensions: dimensions,
      scoresByDimensionId: scoreMap,
    );
  }

  /// Klasifikasi [MoodLevel] keseluruhan berdasarkan [overallAverage].
  MoodLevel get overallLevel => MoodLevel.fromScore(overallAverage.round());

  /// Detail dimensi dengan skor intensitas tertinggi pada check-in ini.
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

  /// Tanggal check-in dalam format ringkas Indonesia (contoh: `'29 Nov 2026'`).
  String get formattedDate => formatIndoDate(date);

  /// Memformat [DateTime] menjadi string tanggal ringkas Indonesia.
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

  /// Membuat salinan [MoodRecord] dengan pembaruan properti tertentu.
  MoodRecord copyWith({
    String? moodId,
    String? userId,
    DateTime? date,
    List<MoodDetail>? details,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoodRecord(
      moodId: moodId ?? this.moodId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      details: details ?? List<MoodDetail>.from(this.details),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Memetakan respons JSON API menjadi objek [MoodRecord].
  factory MoodRecord.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'] as List<dynamic>? ?? [];
    return MoodRecord(
      moodId: json['mood_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      date: DateTime.parse(json['date'].toString()),
      details: rawDetails
          .whereType<Map<String, dynamic>>()
          .map(MoodDetail.fromJson)
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : DateTime.now(),
    );
  }

  /// Mengonversi objek [MoodRecord] beserta daftar [details] menjadi format JSON.
  Map<String, dynamic> toJson() {
    return {
      'mood_id': moodId,
      'user_id': userId,
      'date': date.toIso8601String().split('T').first,
      'details': details.map((d) => d.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
