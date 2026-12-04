/// Model template/preset jadwal konselor (`counselor_schedule_templates`).
library;

enum ScheduleRepeatType {
  none('Tidak berulang'),
  untilDate('Sampai tanggal tertentu'),
  weeklyForever('Mingguan selamanya');

  final String label;
  const ScheduleRepeatType(this.label);
}

/// Rentang jam ketersediaan dalam satu hari (disimpan dalam menit sejak 00:00,
/// kelipatan 30 menit).
class ScheduleTimeWindow {
  final int startMinutes;
  final int endMinutes;

  const ScheduleTimeWindow({
    required this.startMinutes,
    required this.endMinutes,
  });

  bool get isValid => endMinutes > startMinutes;

  String get formattedStart => formatMinutes(startMinutes);
  String get formattedEnd => formatMinutes(endMinutes);

  ScheduleTimeWindow copyWith({int? startMinutes, int? endMinutes}) {
    return ScheduleTimeWindow(
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
    'start_minutes': startMinutes,
    'end_minutes': endMinutes,
  };

  factory ScheduleTimeWindow.fromJson(Map<String, dynamic> json) {
    return ScheduleTimeWindow(
      startMinutes: (json['start_minutes'] as num?)?.toInt() ?? 540,
      endMinutes: (json['end_minutes'] as num?)?.toInt() ?? 720,
    );
  }

  static String formatMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

/// Aturan pembuatan jadwal konselor (mendukung soft-delete via [deletedAt]).
class CounselorScheduleTemplate {
  static const List<int> durationStepOptions = [30, 60, 90, 120];
  static const int rollingForeverWeeks = 12;

  final String id;
  final String counselorId;
  final String title;
  final int durationMinutes;
  final int defaultPrice;
  final ScheduleRepeatType repeatType;
  final DateTime startDate;
  final DateTime? endDate;

  /// Aturan mingguan: key = `DateTime.weekday` (`1` = Senin .. `7` = Minggu).
  final Map<int, List<ScheduleTimeWindow>> weeklyRules;

  /// `true` jika konselor ingin menyimpan preset ke daftar Preset Tersimpan.
  final bool isSaved;

  /// Soft-delete timestamp agar sesi `booked` tetap memiliki referensi konselor.
  final DateTime? deletedAt;

  const CounselorScheduleTemplate({
    required this.id,
    required this.counselorId,
    required this.title,
    required this.durationMinutes,
    required this.defaultPrice,
    required this.repeatType,
    required this.startDate,
    this.endDate,
    required this.weeklyRules,
    this.isSaved = true,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  CounselorScheduleTemplate copyWith({
    String? id,
    String? counselorId,
    String? title,
    int? durationMinutes,
    int? defaultPrice,
    ScheduleRepeatType? repeatType,
    DateTime? startDate,
    DateTime? endDate,
    Map<int, List<ScheduleTimeWindow>>? weeklyRules,
    bool? isSaved,
    DateTime? deletedAt,
  }) {
    return CounselorScheduleTemplate(
      id: id ?? this.id,
      counselorId: counselorId ?? this.counselorId,
      title: title ?? this.title,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      repeatType: repeatType ?? this.repeatType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      weeklyRules: weeklyRules ?? this.weeklyRules,
      isSaved: isSaved ?? this.isSaved,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
