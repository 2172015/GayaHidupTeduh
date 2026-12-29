/// Strip kalender harian bergulir yang dapat digunakan lintas fitur.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_date_formatter.dart';
import '../../core/l10n/app_i18n.dart';
import '../../core/l10n/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_clock.dart';

class WeekCalendarStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final bool showMonthYearTitle;
  final TextStyle? titleStyle;
  final VoidCallback? onCalendarPickerPressed;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool allowFutureDates;
  final bool allowPastDates;
  final int visibleDays;
  final EdgeInsetsGeometry padding;

  const WeekCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.showMonthYearTitle = true,
    this.titleStyle,
    this.onCalendarPickerPressed,
    this.minDate,
    this.maxDate,
    this.allowFutureDates = true,
    this.allowPastDates = true,
    this.visibleDays = 5,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  static const List<String> _fullMonthsId = [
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

  static const List<String> _fullMonthsEn = [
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
    if (minDate != null && day.isBefore(_normalize(minDate!))) return false;
    if (maxDate != null && day.isAfter(_normalize(maxDate!))) return false;
    return true;
  }

  String _formatMonthYear(DateTime date) {
    final months = LocaleController.instance.isEnglish
        ? _fullMonthsEn
        : _fullMonthsId;
    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: AppClock.instance,
      builder: (context, _) {
        final today = _normalize(AppClock.now());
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
                  padding: const EdgeInsets.fromLTRB(12, 0, 8, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatMonthYear(normalizedSelected),
                          style: titleStyle ?? textTheme.titleMedium,
                        ),
                      ),
                      if (onCalendarPickerPressed != null)
                        InkWell(
                          onTap: onCalendarPickerPressed,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pureWhite,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.forestGreen.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 16,
                                  color: AppColors.forestGreen,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  context.tr('kalender_tombol'),
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: context.tr('kalender_hari_sebelumnya'),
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
                              AppDateFormatter.weekdayShort(
                                day.weekday,
                                context: context,
                              ),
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
                    tooltip: context.tr('kalender_hari_berikutnya'),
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
      },
    );
  }
}
