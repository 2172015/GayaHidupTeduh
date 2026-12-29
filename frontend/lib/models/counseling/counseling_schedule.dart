/// Model 1 slot sesi konseling konkret (`counseling_schedules`).
library;

import 'package:flutter/widgets.dart';

import '../../core/l10n/app_i18n.dart';

enum CounselingScheduleStatus {
  available('Terbuka'),
  booked('Dipesan'),
  completed('Selesai');

  final String label;
  const CounselingScheduleStatus(this.label);

  String localizedLabel(BuildContext context) {
    switch (this) {
      case CounselingScheduleStatus.available:
        return context.tr('jadwal_status_terbuka');
      case CounselingScheduleStatus.booked:
        return context.tr('jadwal_status_dipesan');
      case CounselingScheduleStatus.completed:
        return context.tr('jadwal_status_selesai');
    }
  }
}

/// Menyimpan 1 slot sesi konseling yang terhubung ke [templateId]
/// (`schedule_template_id`).
class CounselingSchedule {
  final String id;
  final String templateId;
  final DateTime startAt;
  final DateTime endAt;
  final int price;
  final CounselingScheduleStatus status;

  /// Referensi ke `CounselingBooking.sessionId` jika status `booked` / `completed`.
  final String? bookingSessionId;

  const CounselingSchedule({
    required this.id,
    required this.templateId,
    required this.startAt,
    required this.endAt,
    required this.price,
    this.status = CounselingScheduleStatus.available,
    this.bookingSessionId,
  });

  int get durationMinutes => endAt.difference(startAt).inMinutes;

  String get timeSlotLabel {
    final sh = startAt.hour.toString().padLeft(2, '0');
    final sm = startAt.minute.toString().padLeft(2, '0');
    final eh = endAt.hour.toString().padLeft(2, '0');
    final em = endAt.minute.toString().padLeft(2, '0');
    return '$sh:$sm - $eh:$em';
  }

  bool get isPastEndTime => DateTime.now().isAfter(endAt);

  /// Mengecek apakah rentang waktu slot ini beririsan dengan slot lain.
  bool overlapsWith(DateTime otherStart, DateTime otherEnd) {
    return startAt.isBefore(otherEnd) && endAt.isAfter(otherStart);
  }

  CounselingSchedule copyWith({
    String? id,
    String? templateId,
    DateTime? startAt,
    DateTime? endAt,
    int? price,
    CounselingScheduleStatus? status,
    String? bookingSessionId,
  }) {
    return CounselingSchedule(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      price: price ?? this.price,
      status: status ?? this.status,
      bookingSessionId: bookingSessionId ?? this.bookingSessionId,
    );
  }
}

/// Exception yang dilempar ketika jadwal baru bentrok dengan jadwal lama.
class ScheduleOverlapException implements Exception {
  final List<CounselingSchedule> conflicts;
  final String? templateId;
  final int savedCount;

  const ScheduleOverlapException(
    this.conflicts, {
    this.templateId,
    this.savedCount = 0,
  });

  @override
  String toString() =>
      'Terdapat ${conflicts.length} jadwal yang bentrok dengan jadwal yang sudah ada.';
}
