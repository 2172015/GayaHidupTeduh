/// Strip kalender 5 hari untuk menelusuri riwayat mood harian.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Kalender gulir harian pada [MoodHistoryScreen] yang membatasi pemilihan
/// hanya pada hari ini dan tanggal-tanggal sebelumnya.
class MoodWeekCalendar extends StatelessWidget {
  /// Tanggal yang sedang dipilih pengguna.
  final DateTime selectedDate;

  /// Callback saat pengguna memilih tanggal yang valid (hari ini atau lampau).
  final ValueChanged<DateTime> onDateSelected;

  const MoodWeekCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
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

  @override
  Widget build(BuildContext context) {
    final today = _normalize(DateTime.now());
    final normalizedSelected = _normalize(selectedDate);
    final canGoNext = normalizedSelected.isBefore(today);

    final days = List.generate(
      5,
      (i) => normalizedSelected.add(Duration(days: i - 2)),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: 'Hari Sebelumnya',
          icon: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.forestGreen.withValues(alpha: 0.65),
          ),
          onPressed: () => onDateSelected(
            normalizedSelected.subtract(const Duration(days: 1)),
          ),
        ),
        ...days.map((day) {
          final isFuture = day.isAfter(today);
          final isSelected = _isSameDay(day, normalizedSelected);

          return GestureDetector(
            onTap: isFuture ? null : () => onDateSelected(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.sageGreen : Colors.transparent,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _shortWeekdays[day.weekday - 1],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppColors.bodyText
                          : isFuture
                          ? const Color(0xFFBDBDBD).withValues(alpha: 0.55)
                          : const Color(0xFF8E8E8E),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.bodyText
                          : isFuture
                          ? const Color(0xFFBDBDBD).withValues(alpha: 0.55)
                          : const Color(0xFF8E8E8E),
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
                ? AppColors.forestGreen.withValues(alpha: 0.65)
                : AppColors.forestGreen.withValues(alpha: 0.2),
          ),
          onPressed: canGoNext
              ? () => onDateSelected(
                  normalizedSelected.add(const Duration(days: 1)),
                )
              : null,
        ),
      ],
    );
  }
}
