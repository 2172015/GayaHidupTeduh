/// Halaman kalender jadwal 7 hari POV Konselor (gaya Google Calendar Mobile).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_schedule.dart';
import '../../../models/counseling/counselor_schedule_template.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../counseling/counselor/counselor_client_detail_screen.dart';
import 'create_schedule_preset_screen.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import 'widgets/saved_presets_sheet.dart';
import 'widgets/schedule_slot_detail_sheet.dart';
import 'widgets/schedule_week_grid.dart';

class CounselorScheduleScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;

  const CounselorScheduleScreen({
    super.key,
    this.counselorId = 'c2',
    this.counselingService,
  });

  @override
  State<CounselorScheduleScreen> createState() =>
      _CounselorScheduleScreenState();
}

class _CounselorScheduleScreenState extends State<CounselorScheduleScreen> {
  static const double _sheetTopRadius = 28.0;
  static const List<String> _months = [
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

  late final CounselingService _counselingService;
  late DateTime _weekStart;

  UserProfile? _counselor;
  List<CounselingSchedule> _schedules = [];
  List<CounselorScheduleTemplate> _savedTemplates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _weekStart = _sundayOfWeek(DateTime.now());
    _loadData();
  }

  DateTime _sundayOfWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return d.subtract(Duration(days: d.weekday % 7));
  }

  List<DateTime> get _weekDates =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  String get _weekRangeLabel {
    final first = _weekDates.first;
    final last = _weekDates.last;
    if (first.month == last.month) {
      return '${first.day}–${last.day} ${_months[first.month - 1]} ${first.year}';
    }
    return '${first.day} ${_months[first.month - 1]} – ${last.day} ${_months[last.month - 1]} ${last.year}';
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final counselors = _counselingService.getCounselors();
    final matched =
        counselors.where((c) => c.id == widget.counselorId).firstOrNull ??
        counselors.first;

    final schedules = await _counselingService.getCounselorSchedules(
      matched.id,
    );
    final templates = await _counselingService.getSavedScheduleTemplates(
      matched.id,
    );

    if (!mounted) return;
    setState(() {
      _counselor = matched;
      _schedules = schedules
          .where((s) => s.status != CounselingScheduleStatus.completed)
          .toList();
      _savedTemplates = templates;
      _isLoading = false;
    });
  }

  Future<void> _openCreatePreset() async {
    if (_counselor == null) return;
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CreateSchedulePresetScreen(
          counselor: _counselor!,
          counselingService: _counselingService,
        ),
      ),
    );
    if (created == true) await _loadData();
  }

  Future<void> _onScheduleCardTapped(CounselingSchedule schedule) async {
    if (schedule.status == CounselingScheduleStatus.booked) {
      if (schedule.bookingSessionId == null || _counselor == null) return;
      final booking = await _counselingService.getBookingBySessionId(
        schedule.bookingSessionId!,
      );
      if (!mounted || booking == null) return;

      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CounselorClientDetailScreen(
            booking: booking,
            counselor: _counselor!,
            counselingService: _counselingService,
          ),
        ),
      );
      await _loadData();
      return;
    }

    final template = await _counselingService.getTemplateById(
      schedule.templateId,
    );
    if (!mounted) return;

    final changed = await showScheduleSlotDetailSheet(
      context,
      schedule: schedule,
      counselingService: _counselingService,
      template: template,
    );
    if (changed) await _loadData();
  }

  Future<void> _openSavedPresets() async {
    final changed = await showSavedPresetsSheet(
      context,
      templates: _savedTemplates,
      counselingService: _counselingService,
    );
    if (changed) await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomNavigationBar: CounselorBottomNav(
          currentIndex: 1,
          onTap: (index) => AppNavigator.onCounselorBottomNavTapped(
            context,
            currentIndex: 1,
            targetIndex: index,
          ),
        ),
        body: Column(
          children: [
            TeduhPageHeader(
              backgroundColor: AppColors.forestGreen,
              padding: EdgeInsets.fromLTRB(24, topInset + 10, 16, 10),
              leading: SizedBox(
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Jadwal Praktik',
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
              trailing: TextButton.icon(
                onPressed: _openSavedPresets,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.softMint,
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.bookmarks_outlined, size: 18),
                label: Text('Preset (${_savedTemplates.length})'),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetTopRadius),
                ),
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: Column(
                    children: [
                      // Navigasi Minggu
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                        child: Row(
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(
                                () => _weekStart = _weekStart.subtract(
                                  const Duration(days: 7),
                                ),
                              ),
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                                color: AppColors.forestGreen,
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _weekStart = _sundayOfWeek(
                                    DateTime.now(),
                                  ),
                                ),
                                child: Text(
                                  _weekRangeLabel,
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(
                                () => _weekStart = _weekStart.add(
                                  const Duration(days: 7),
                                ),
                              ),
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Legenda Warna + Tombol Buat Jadwal
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: Row(
                          children: [
                            const _LegendDot(
                              color: AppColors.softMint,
                              borderColor: AppColors.forestGreen,
                              label: 'Terbuka',
                            ),
                            const SizedBox(width: 14),
                            const _LegendDot(
                              color: AppColors.forestGreen,
                              borderColor: AppColors.forestGreen,
                              label: 'Dipesan',
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: _openCreatePreset,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.forestGreen,
                                foregroundColor: AppColors.pureWhite,
                                elevation: 0,
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 16),
                              label: const Text('Buat Jadwal'),
                            ),
                          ],
                        ),
                      ),

                      // Grid Kalender 7 Hari
                      Expanded(
                        child: ScheduleWeekGrid(
                          weekDates: _weekDates,
                          schedules: _schedules,
                          isLoading: _isLoading,
                          onRefresh: _loadData,
                          onScheduleTap: _onScheduleCardTapped,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final Color borderColor;
  final String label;

  const _LegendDot({
    required this.color,
    required this.borderColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.forestGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
