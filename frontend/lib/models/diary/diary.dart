/// Model utama halaman cerita pada fitur Me & My Everyday Story.
library;

import '../../core/utils/app_clock.dart';
import 'diary_detail.dart';

class Diary {
  /// Primary Key dari tabel `diaries` (raw ISO string `created_at` di Supabase).
  final String diaryId;
  final String userId;
  final String title;
  final String? aiSummary;
  final List<DiaryDetail> details;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Diary({
    required this.diaryId,
    required this.userId,
    required this.title,
    this.aiSummary,
    required this.details,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  static const List<String> _shortMonths = [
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

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  int get dayNumber => createdAt.toLocal().day;
  bool get isDeleted => deletedAt != null;

  bool get canEdit {
    final localCreated = createdAt.toLocal();
    final now = AppClock.now();
    return localCreated.year == now.year &&
        localCreated.month == now.month &&
        localCreated.day == now.day;
  }

  bool get isCurrentMonth {
    final localCreated = createdAt.toLocal();
    final now = AppClock.now();
    return localCreated.year == now.year && localCreated.month == now.month;
  }

  String get monthYearKey {
    final local = createdAt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    return '${local.year}-$month';
  }

  String get formattedShortMonthYear {
    final local = createdAt.toLocal();
    return '${_shortMonths[local.month - 1]} ${local.year}';
  }

  String get formattedFullMonthYear {
    final local = createdAt.toLocal();
    return '${_fullMonths[local.month - 1]} ${local.year}';
  }

  static String get currentMonthYearLabel {
    final now = AppClock.now();
    return '${_fullMonths[now.month - 1]} ${now.year}';
  }

  String get formattedCreatedDate => _formatIndoDate(createdAt.toLocal());
  String get formattedUpdatedDate => _formatIndoDate(updatedAt.toLocal());

  static String _formatIndoDate(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String generateDiaryId({
    required String userId,
    required DateTime date,
    required int dailyIndex,
  }) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final seq = dailyIndex.toString().padLeft(3, '0');
    return '$userId$day$month$year$seq';
  }

  Diary copyWith({
    String? diaryId,
    String? userId,
    String? title,
    String? aiSummary,
    List<DiaryDetail>? details,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Diary(
      diaryId: diaryId ?? this.diaryId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      aiSummary: aiSummary ?? this.aiSummary,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory Diary.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at']?.toString() ?? '';
    final rawDetails =
        (json['diary_details'] ?? json['details']) as List<dynamic>? ?? [];

    return Diary(
      diaryId:
          json['diary_id']?.toString() ??
          (rawCreatedAt.isNotEmpty
              ? rawCreatedAt
              : AppClock.now().toIso8601String()),
      userId:
          (json['user_data_id'] ?? json['profile_id'] ?? json['user_id'] ?? '')
              .toString(),
      title: json['title']?.toString() ?? '',
      aiSummary: json['ai_summary']?.toString(),
      details: rawDetails
          .whereType<Map<String, dynamic>>()
          .map(DiaryDetail.fromJson)
          .toList(),
      createdAt: rawCreatedAt.isNotEmpty
          ? DateTime.parse(rawCreatedAt)
          : AppClock.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : AppClock.now(),
      deletedAt: json['deleted_at'] != null
          ? DateTime.tryParse(json['deleted_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': diaryId,
      'user_data_id': userId,
      'title': title,
      'ai_summary': aiSummary,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
