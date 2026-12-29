/// Model grup/preset jadwal konselor (`schedule_templates`).
library;

import 'package:flutter/widgets.dart';

import '../../core/l10n/app_i18n.dart';

enum ScheduleRepeatType {
  none('Tidak berulang'),
  untilDate('Sampai tanggal tertentu'),
  weeklyForever('Mingguan selamanya');

  final String label;
  const ScheduleRepeatType(this.label);

  String localizedLabel(BuildContext context) {
    switch (this) {
      case ScheduleRepeatType.none:
        return context.tr('jadwal_ulang_tidak');
      case ScheduleRepeatType.untilDate:
        return context.tr('jadwal_ulang_sampai');
      case ScheduleRepeatType.weeklyForever:
        return context.tr('jadwal_ulang_selamanya');
    }
  }

  static ScheduleRepeatType fromName(String? raw) {
    switch (raw?.trim()) {
      case 'none':
        return ScheduleRepeatType.none;
      case 'untilDate':
        return ScheduleRepeatType.untilDate;
      case 'weeklyForever':
        return ScheduleRepeatType.weeklyForever;
      default:
        return ScheduleRepeatType.none;
    }
  }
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

/// Aturan grup & preset jadwal konselor (mendukung soft-delete via [deletedAt]).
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

  /// `true` jika disimpan ke pilihan cepat "Preset Tersimpan" saat buat jadwal.
  final bool isSaved;

  /// Soft-delete timestamp agar sesi `booked` tetap memiliki referensi template.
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

  static String _formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Map<String, dynamic> toSlotsJson() => {
    'duration_minutes': durationMinutes,
    'default_price': defaultPrice,
    'repeat_type': repeatType.name,
    'start_date': _formatIsoDate(startDate),
    'end_date': endDate != null ? _formatIsoDate(endDate!) : null,
    'is_saved': isSaved,
    'weekly_rules': {
      for (final entry in weeklyRules.entries)
        if (entry.value.isNotEmpty)
          entry.key.toString(): entry.value.map((w) => w.toJson()).toList(),
    },
  };

  factory CounselorScheduleTemplate.fromDbRow(Map<String, dynamic> row) {
    final createdAt =
        DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
        DateTime.now();
    final deletedAt = DateTime.tryParse(row['deleted_at']?.toString() ?? '')
        ?.toLocal();

    final rawSlots = row['slots_json'];
    if (rawSlots is Map<String, dynamic>) {
      final rawRules = rawSlots['weekly_rules'];
      final parsedRules = <int, List<ScheduleTimeWindow>>{};
      if (rawRules is Map) {
        for (final entry in rawRules.entries) {
          final wd = int.tryParse(entry.key.toString());
          if (wd == null || wd < 1 || wd > 7) continue;
          if (entry.value is List) {
            parsedRules[wd] =
                (entry.value as List<dynamic>).whereType <Map<String, dynamic>>
                ().map(ScheduleTimeWindow.fromJson).toList();
          }
        }
      }

      return CounselorScheduleTemplate(
        id: row['id']?.toString() ?? '',
        counselorId: row['user_data_id']?.toString() ?? '',
        title: row['name']?.toString() ?? '',
        durationMinutes: (rawSlots['duration_minutes'] as num?)?.toInt() ?? 60,
        defaultPrice: (rawSlots['default_price'] as num?)?.toInt() ?? 0,
        repeatType: ScheduleRepeatType.fromName(
          rawSlots['repeat_type']?.toString(),
        ),
        startDate:
            DateTime.tryParse(rawSlots['start_date']?.toString() ?? '') ??
            DateTime(createdAt.year, createdAt.month, createdAt.day),
        endDate: DateTime.tryParse(rawSlots['end_date']?.toString() ?? ''),
        weeklyRules: parsedRules,
        isSaved: rawSlots['is_saved'] as bool? ?? false,
        deletedAt: deletedAt,
      );
    }

    // Fallback untuk baris seeder lama yang slots_json-nya berupa JSON Array
    return CounselorScheduleTemplate(
      id: row['id']?.toString() ?? '',
      counselorId: row['user_data_id']?.toString() ?? '',
      title: row['name']?.toString() ?? '',
      durationMinutes: 60,
      defaultPrice: 0,
      repeatType: ScheduleRepeatType.weeklyForever,
      startDate: DateTime(createdAt.year, createdAt.month, createdAt.day),
      weeklyRules: const {},
      isSaved: false,
      deletedAt: deletedAt,
    );
  }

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
