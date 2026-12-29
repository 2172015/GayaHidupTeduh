/// Kartu pengaturan ketersediaan jam praktik mingguan (Min–Sab) beserta pemilih jam.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_schedule_template.dart';
import '../../../../widgets/cards/default_card.dart';

class WeeklyAvailabilityCard extends StatelessWidget {
  static const List<int> orderedWeekdays = [7, 1, 2, 3, 4, 5, 6]; // Min..Sab
  static final List<int> _timeStepOptions = List.generate(
    33,
    (i) => 6 * 60 + i * 30, // 06:00–22:00
  );

  final Map<int, List<ScheduleTimeWindow>> weeklyRules;
  final int durationMinutes;
  final ValueChanged<Map<int, List<ScheduleTimeWindow>>> onRulesChanged;

  const WeeklyAvailabilityCard({
    super.key,
    required this.weeklyRules,
    required this.durationMinutes,
    required this.onRulesChanged,
  });

  Map<int, List<ScheduleTimeWindow>> _cloneRules() => {
    for (final wd in orderedWeekdays)
      wd: (weeklyRules[wd] ?? const [])
          .map(
            (w) => ScheduleTimeWindow(
              startMinutes: w.startMinutes,
              endMinutes: w.endMinutes,
            ),
          )
          .toList(),
  };

  Future<int?> _pickTimeStep(
    BuildContext context, {
    required int currentMinutes,
    required int minMinutes,
  }) async {
    final options = _timeStepOptions.where((m) => m >= minMinutes).toList();
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: SizedBox(
            height: 320,
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (_, idx) {
                final m = options[idx];
                final selected = m == currentMinutes;
                return ListTile(
                  title: Text(
                    ScheduleTimeWindow.formatMinutes(m),
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.forestGreen
                          : AppColors.bodyText,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.forestGreen,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, m),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _copyDayToAll(BuildContext context, int sourceWeekday) {
    final sourceWindows = weeklyRules[sourceWeekday] ?? const [];
    final updated = {
      for (final wd in orderedWeekdays)
        wd: sourceWindows
            .map(
              (w) => ScheduleTimeWindow(
                startMinutes: w.startMinutes,
                endMinutes: w.endMinutes,
              ),
            )
            .toList(),
    };
    onRulesChanged(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            'jadwal_form_salin_sukses',
            params: {
              'day': AppDateFormatter.weekdayShort(
                sourceWeekday,
                context: context,
              ),
            },
          ),
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('jadwal_form_mingguan_judul'),
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('jadwal_form_mingguan_sub'),
            style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),
          ...orderedWeekdays.map(
            (wd) => _buildWeekdayRow(context, wd, textTheme),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayRow(
    BuildContext context,
    int weekday,
    TextTheme textTheme,
  ) {
    final windows = weeklyRules[weekday] ?? const [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                AppDateFormatter.weekdayShort(weekday, context: context),
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestGreen,
                ),
              ),
            ),
          ),
          Expanded(
            child: windows.isEmpty
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          context.tr('jadwal_form_tidak_tersedia'),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.tr('jadwal_form_aktifkan_hari'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final updated = _cloneRules();
                          updated[weekday] = [
                            const ScheduleTimeWindow(
                              startMinutes: 9 * 60,
                              endMinutes: 12 * 60,
                            ),
                          ];
                          onRulesChanged(updated);
                        },
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 20,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: List.generate(windows.length, (i) {
                      final w = windows[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == windows.length - 1 ? 0 : 6,
                        ),
                        child: Row(
                          children: [
                            _buildTimeChip(
                              label: w.formattedStart,
                              onTap: () async {
                                final picked = await _pickTimeStep(
                                  context,
                                  currentMinutes: w.startMinutes,
                                  minMinutes: 6 * 60,
                                );
                                if (picked == null) return;
                                final updated = _cloneRules();
                                final nextEnd = w.endMinutes <= picked
                                    ? (picked + durationMinutes).clamp(
                                        6 * 60,
                                        22 * 60,
                                      )
                                    : w.endMinutes;
                                updated[weekday]![i] = w.copyWith(
                                  startMinutes: picked,
                                  endMinutes: nextEnd,
                                );
                                onRulesChanged(updated);
                              },
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Text('–'),
                            ),
                            _buildTimeChip(
                              label: w.formattedEnd,
                              onTap: () async {
                                final picked = await _pickTimeStep(
                                  context,
                                  currentMinutes: w.endMinutes,
                                  minMinutes: w.startMinutes + 30,
                                );
                                if (picked == null) return;
                                final updated = _cloneRules();
                                updated[weekday]![i] = w.copyWith(
                                  endMinutes: picked,
                                );
                                onRulesChanged(updated);
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: context.tr('jadwal_form_hapus_jam'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 30,
                                minHeight: 30,
                              ),
                              onPressed: () {
                                final updated = _cloneRules();
                                updated[weekday]!.removeAt(i);
                                onRulesChanged(updated);
                              },
                              icon: const Icon(
                                Icons.block_rounded,
                                size: 18,
                                color: AppColors.mutedText,
                              ),
                            ),
                            if (i == 0) ...[
                              IconButton(
                                tooltip: context.tr('jadwal_form_tambah_jam'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onPressed: () {
                                  final updated = _cloneRules();
                                  final dayList = updated[weekday]!;
                                  final lastEnd = dayList.last.endMinutes;
                                  final nextStart = (lastEnd + 60).clamp(
                                    6 * 60,
                                    20 * 60,
                                  );
                                  final nextEnd = (nextStart + 120).clamp(
                                    nextStart + 30,
                                    22 * 60,
                                  );
                                  dayList.add(
                                    ScheduleTimeWindow(
                                      startMinutes: nextStart,
                                      endMinutes: nextEnd,
                                    ),
                                  );
                                  onRulesChanged(updated);
                                },
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 18,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              IconButton(
                                tooltip: context.tr('jadwal_form_salin_semua'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onPressed: () =>
                                    _copyDayToAll(context, weekday),
                                icon: const Icon(
                                  Icons.copy_all_rounded,
                                  size: 18,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip({required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.forestGreen.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.forestGreen,
          ),
        ),
      ),
    );
  }
}
