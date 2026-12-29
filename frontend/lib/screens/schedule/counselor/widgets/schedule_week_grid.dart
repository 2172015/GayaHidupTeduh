/// Grid kalender 7 hari dengan scroll jam vertikal dan kartu slot jadwal konselor.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_schedule.dart';
import '../../../../models/counseling/counselor_detail.dart';

class ScheduleWeekGrid extends StatelessWidget {
  static const int startHour = 6;
  static const int endHour = 22;
  static const double _hourHeight = 56.0;
  static const double _timeColumnWidth = 50.0;

  final List<DateTime> weekDates;
  final List<CounselingSchedule> schedules;
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final ValueChanged<CounselingSchedule> onScheduleTap;

  const ScheduleWeekGrid({
    super.key,
    required this.weekDates,
    required this.schedules,
    required this.isLoading,
    required this.onRefresh,
    required this.onScheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    final totalHours = endHour - startHour + 1;
    final gridTotalHeight = totalHours * _hourHeight;

    return Column(
      children: [
        // Header 7 Hari (Min – Sab / Sun – Sat) via AppDateFormatter
        Container(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            border: Border(
              top: BorderSide(
                color: AppColors.forestGreen.withValues(alpha: 0.16),
              ),
              bottom: BorderSide(
                color: AppColors.forestGreen.withValues(alpha: 0.24),
              ),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: _timeColumnWidth,
                child: Center(
                  child: Text(
                    'WIB',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestGreen.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
              ...List.generate(7, (i) {
                final d = weekDates[i];
                final isToday =
                    d.year == today.year &&
                    d.month == today.month &&
                    d.day == today.day;

                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppDateFormatter.weekdayShort(
                          d.weekday,
                          context: context,
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10.5,
                          color: isToday
                              ? AppColors.forestGreen
                              : AppColors.mutedText,
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isToday
                              ? AppColors.forestGreen
                              : Colors.transparent,
                        ),
                        child: Text(
                          '${d.day}',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isToday
                                ? AppColors.pureWhite
                                : AppColors.forestGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        // Grid Jam Vertikal 7 Hari
        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.forestGreen,
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.forestGreen,
                  onRefresh: onRefresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    child: SizedBox(
                      height: gridTotalHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: _timeColumnWidth,
                            color: AppColors.warmIvory,
                            child: Column(
                              children: List.generate(totalHours, (idx) {
                                final hour = startHour + idx;
                                return SizedBox(
                                  height: _hourHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        '${hour.toString().padLeft(2, '0')}:00',
                                        style: textTheme.labelSmall?.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.forestGreen
                                              .withValues(alpha: 0.78),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          ...List.generate(7, (dayIdx) {
                            final dayKey = CounselorDetail.dateKey(
                              weekDates[dayIdx],
                            );
                            final daySchedules = schedules
                                .where(
                                  (s) =>
                                      CounselorDetail.dateKey(s.startAt) ==
                                      dayKey,
                                )
                                .toList();

                            return _DayScheduleColumn(
                              totalHours: totalHours,
                              gridTotalHeight: gridTotalHeight,
                              daySchedules: daySchedules,
                              onScheduleTap: onScheduleTap,
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _DayScheduleColumn extends StatelessWidget {
  final int totalHours;
  final double gridTotalHeight;
  final List<CounselingSchedule> daySchedules;
  final ValueChanged<CounselingSchedule> onScheduleTap;

  const _DayScheduleColumn({
    required this.totalHours,
    required this.gridTotalHeight,
    required this.daySchedules,
    required this.onScheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    final bookedLabel = context.tr('jadwal_grid_sesi');
    final openLabel = context.tr('jadwal_grid_buka');

    return Expanded(
      child: Container(
        height: gridTotalHeight,
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          border: Border(
            left: BorderSide(
              color: AppColors.forestGreen.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: List.generate(
                totalHours,
                (_) => Container(
                  height: ScheduleWeekGrid._hourHeight,
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: AppColors.forestGreen.withValues(alpha: 0.18),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ...daySchedules.map((s) {
              final startMin =
                  (s.startAt.hour - ScheduleWeekGrid.startHour) * 60 +
                  s.startAt.minute;
              final top = (startMin / 60.0) * ScheduleWeekGrid._hourHeight;
              final height =
                  ((s.durationMinutes / 60.0) * ScheduleWeekGrid._hourHeight)
                      .clamp(24.0, gridTotalHeight);
              final isBooked = s.status == CounselingScheduleStatus.booked;

              return Positioned(
                top: top + 1,
                left: 2,
                right: 2,
                height: height - 2,
                child: GestureDetector(
                  onTap: () => onScheduleTap(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isBooked
                          ? AppColors.forestGreen
                          : AppColors.softMint,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: isBooked
                            ? AppColors.forestGreen
                            : AppColors.forestGreen.withValues(alpha: 0.55),
                        width: 1.1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isBooked ? bookedLabel : openLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: isBooked
                                ? AppColors.pureWhite
                                : AppColors.forestGreen,
                          ),
                        ),
                        if (height >= 40)
                          Text(
                            '${s.durationMinutes}m',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.5,
                              color: isBooked
                                  ? AppColors.softMint
                                  : AppColors.forestGreen.withValues(
                                      alpha: 0.78,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
