import 'package:flutter/material.dart';

import 'locale_controller.dart';

/// Helper terpusat untuk format hari, bulan, tanggal, dan waktu
/// yang otomatis menyesuaikan bahasa aktif aplikasi (ID / EN).
class AppDateFormatter {
  AppDateFormatter._();

  static const Map<int, String> _weekdaysShortId = {
    1: 'Sen',
    2: 'Sel',
    3: 'Rab',
    4: 'Kam',
    5: 'Jum',
    6: 'Sab',
    7: 'Min',
  };

  static const Map<int, String> _weekdaysShortEn = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  static const Map<int, String> _weekdaysFullId = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  static const Map<int, String> _weekdaysFullEn = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  static const List<String> _monthsShortId = [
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

  static const List<String> _monthsShortEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsFullId = [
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

  static const List<String> _monthsFullEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static bool _isEn(BuildContext? context) {
    if (context != null) {
      return Localizations.localeOf(context).languageCode == 'en';
    }
    return LocaleController.instance.isEnglish;
  }

  /// Nama hari singkat (Sen / Mon). [weekday] mengikuti `DateTime.weekday` (1..7).
  static String weekdayShort(int weekday, {BuildContext? context}) {
    final map = _isEn(context) ? _weekdaysShortEn : _weekdaysShortId;
    return map[weekday] ?? '';
  }

  /// Nama hari lengkap (Senin / Monday).
  static String weekdayFull(int weekday, {BuildContext? context}) {
    final map = _isEn(context) ? _weekdaysFullEn : _weekdaysFullId;
    return map[weekday] ?? '';
  }

  /// Nama bulan singkat (Des / Dec). [month] mengikuti `DateTime.month` (1..12).
  static String monthShort(int month, {BuildContext? context}) {
    if (month < 1 || month > 12) return '';
    final list = _isEn(context) ? _monthsShortEn : _monthsShortId;
    return list[month - 1];
  }

  /// Nama bulan lengkap (Desember / December).
  static String monthFull(int month, {BuildContext? context}) {
    if (month < 1 || month > 12) return '';
    final list = _isEn(context) ? _monthsFullEn : _monthsFullId;
    return list[month - 1];
  }

  /// Contoh: `11 Des 2026` / `11 Dec 2026`.
  static String formatShortDate(DateTime date, {BuildContext? context}) {
    return '${date.day} ${monthShort(date.month, context: context)} ${date.year}';
  }

  /// Contoh: `11 Desember 2026` / `11 December 2026`.
  static String formatLongDate(DateTime date, {BuildContext? context}) {
    return '${date.day} ${monthFull(date.month, context: context)} ${date.year}';
  }

  /// Contoh: `Jumat, 11 Des 2026` / `Friday, 11 Dec 2026`.
  static String formatWeekdayDate(DateTime date, {BuildContext? context}) {
    return '${weekdayFull(date.weekday, context: context)}, '
        '${formatShortDate(date, context: context)}';
  }

  /// Contoh: `Desember 2026` / `December 2026`.
  static String formatMonthYear(DateTime date, {BuildContext? context}) {
    return '${monthFull(date.month, context: context)} ${date.year}';
  }

  /// Contoh: `19:33`.
  static String formatTime(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Contoh: `Hari ini` / `Today`, `Kemarin` / `Yesterday`, `Besok` / `Tomorrow`,
  /// atau tanggal singkat jika di luar rentang ±1 hari.
  static String formatRelativeDay(DateTime date, {BuildContext? context}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    final en = _isEn(context);

    if (diff == 0) return en ? 'Today' : 'Hari ini';
    if (diff == -1) return en ? 'Yesterday' : 'Kemarin';
    if (diff == 1) return en ? 'Tomorrow' : 'Besok';
    return formatShortDate(date, context: context);
  }
}
