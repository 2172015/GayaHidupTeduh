/// Strip kalender harian bergulir yang dapat digunakan lintas fitur.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Strip pemilih tanggal 5 hari berurutan dengan judul bulan-tahun serta
/// tombol navigasi kiri-kanan.
///
/// Mendukung pembatasan tanggal lampau ([allowPastDates]) maupun tanggal
/// mendatang ([allowFutureDates]) sehingga dapat digunakan baik pada
/// **Riwayat Mood** maupun **Penjadwalan Konseling**.
class WeekCalendarStrip extends StatelessWidget {
  /// Tanggal yang sedang dipilih pengguna.
  final DateTime selectedDate;

  /// Callback saat pengguna memilih tanggal yang valid.
  final ValueChanged<DateTime> onDateSelected;

  /// Menampilkan judul bulan dan tahun di atas deretan tanggal (default `true`).
  final bool showMonthYearTitle;

  /// Gaya teks kustom untuk judul bulan dan tahun (default `textTheme.titleMedium`).
  final TextStyle? titleStyle;

  /// Mengizinkan pemilihan tanggal setelah hari ini (default `true`).
  final bool allowFutureDates;

  /// Mengizinkan pemilihan tanggal sebelum hari ini (default `true`).
  final bool allowPastDates;

  /// Jumlah hari yang ditampilkan dalam satu baris (default `5`).
  final int visibleDays;

  /// Padding horizontal di sekeliling strip kalender (default `12`).
  final EdgeInsetsGeometry padding;

  const WeekCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.showMonthYearTitle = true,
    this.titleStyle,
    this.allowFutureDates = true,
    this.allowPastDates = true,
    this.visibleDays = 5,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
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

  DateTime _normalize(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final normA = _normalize(a);
    final normB = _normalize(b);
    return normA.year == normB.year &&
        normA.month == normB.month &&
        normA.day == normB.day;
  }

  bool _isDateEnabled(DateTime day, DateTime today) {
    if (!allowFutureDates && day.isAfter(today)) return false;
    if (!allowPastDates && day.isBefore(today)) return false;
    return true;
  }

  String _formatMonthYear(DateTime date) {
    return '${_fullMonths[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = _normalize(DateTime.now());
    final normalizedSelected = _normalize(selectedDate);
    final prevDay = normalizedSelected.subtract(const Duration(days: 1));
    final nextDay = normalizedSelected.add(const Duration(days: 1));

    final canGoPrev = _isDateEnabled(prevDay, today);
    final canGoNext = _isDateEnabled(nextDay, today);

    final halfSpan = visibleDays ~/ 2;
    final days = List.generate(
      visibleDays,
      (i) => normalizedSelected.add(Duration(days: i - halfSpan)),
    );

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showMonthYearTitle)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
              child: Text(
                _formatMonthYear(normalizedSelected),
                style: titleStyle ?? textTheme.titleMedium,
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Hari Sebelumnya',
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: canGoPrev
                      ? AppColors.forestGreen.withValues(alpha: 0.72)
                      : AppColors.forestGreen.withValues(alpha: 0.2),
                ),
                onPressed: canGoPrev ? () => onDateSelected(prevDay) : null,
              ),
              ...days.map((day) {
                final isEnabled = _isDateEnabled(day, today);
                final isSelected = _isSameDay(day, normalizedSelected);

                return GestureDetector(
                  onTap: isEnabled ? () => onDateSelected(day) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.sageGreen
                          : Colors.transparent,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _shortWeekdays[day.weekday - 1],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.forestGreen
                                : !isEnabled
                                ? const Color(0xFFBDBDBD)
                                      .withValues(alpha: 0.55)
                                : const Color(0xFF7A7A7A),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 18.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.forestGreen
                                : !isEnabled
                                ? const Color(0xFFBDBDBD)
                                      .withValues(alpha: 0.55)
                                : const Color(0xFF7A7A7A),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              IconButton(
                tooltip: 'Hari Berikutnya',
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: canGoNext
                      ? AppColors.forestGreen.withValues(alpha: 0.72)
                      : AppColors.forestGreen.withValues(alpha: 0.2),
                ),
                onPressed: canGoNext ? () => onDateSelected(nextDay) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
