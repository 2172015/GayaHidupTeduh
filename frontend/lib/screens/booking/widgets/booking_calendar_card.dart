/// Widget kalender bulanan untuk memilih tanggal sesi pada modal kalender.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';

class BookingCalendarCard extends StatefulWidget {
  final DateTime selectedDate;
  final DateTime? minDate;
  final ValueChanged<DateTime> onDateSelected;

  const BookingCalendarCard({
    super.key,
    required this.selectedDate,
    this.minDate,
    required this.onDateSelected,
  });

  @override
  State<BookingCalendarCard> createState() => _BookingCalendarCardState();
}

class _BookingCalendarCardState extends State<BookingCalendarCard> {
  late int _displayedYear;
  late int _displayedMonth;

  static const List<String> _monthsId = [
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

  static const List<String> _monthsEn = [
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

  // Urutan header: Minggu (7), Senin (1) .. Sabtu (6)
  static const List<int> _weekdayOrder = [7, 1, 2, 3, 4, 5, 6];

  DateTime _normalize(DateTime d) {
    final local = d.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  @override
  void initState() {
    super.initState();
    _displayedYear = widget.selectedDate.year;
    _displayedMonth = widget.selectedDate.month;
  }

  bool _isDateEnabled(DateTime cellDate) {
    if (widget.minDate == null) return true;
    return !cellDate.isBefore(_normalize(widget.minDate!));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final months = LocaleController.instance.isEnglish ? _monthsEn : _monthsId;
    final firstDayOfMonth = DateTime(_displayedYear, _displayedMonth, 1);
    final leadingEmptyCells = firstDayOfMonth.weekday % 7;
    final daysInMonth = DateTime(_displayedYear, _displayedMonth + 1, 0).day;
    final totalCells = leadingEmptyCells + daysInMonth;

    final minNorm = widget.minDate != null ? _normalize(widget.minDate!) : null;
    final canGoPrevMonth =
        minNorm == null ||
        DateTime(
          _displayedYear,
          _displayedMonth,
        ).isAfter(DateTime(minNorm.year, minNorm.month));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.forestGreen.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: context.tr('kalender_bulan_sebelumnya'),
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: canGoPrevMonth
                      ? AppColors.forestGreen
                      : AppColors.forestGreen.withValues(alpha: 0.22),
                ),
                onPressed: canGoPrevMonth
                    ? () {
                        setState(() {
                          if (_displayedMonth == 1) {
                            _displayedMonth = 12;
                            _displayedYear -= 1;
                          } else {
                            _displayedMonth -= 1;
                          }
                        });
                      }
                    : null,
              ),
              Text(
                '${months[_displayedMonth - 1]} $_displayedYear',
                style: textTheme.titleMedium,
              ),
              IconButton(
                tooltip: context.tr('kalender_bulan_berikutnya'),
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.forestGreen,
                ),
                onPressed: () {
                  setState(() {
                    if (_displayedMonth == 12) {
                      _displayedMonth = 1;
                      _displayedYear += 1;
                    } else {
                      _displayedMonth += 1;
                    }
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: _weekdayOrder
                .map(
                  (wd) => Expanded(
                    child: Center(
                      child: Text(
                        AppDateFormatter.weekdayShort(wd, context: context),
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.forestGreen.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmptyCells) {
                return const SizedBox.shrink();
              }
              final day = index - leadingEmptyCells + 1;
              final cellDate = DateTime(_displayedYear, _displayedMonth, day);
              final isEnabled = _isDateEnabled(cellDate);
              final isSelected =
                  cellDate.year == widget.selectedDate.year &&
                  cellDate.month == widget.selectedDate.month &&
                  cellDate.day == widget.selectedDate.day;

              return GestureDetector(
                onTap: isEnabled ? () => widget.onDateSelected(cellDate) : null,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.sageGreen
                        : Colors.transparent,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: isSelected
                          ? AppColors.forestGreen
                          : !isEnabled
                          ? const Color(0xFFBDBDBD).withValues(alpha: 0.55)
                          : AppColors.bodyText,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
