/// Halaman kalender jadwal 7 hari POV Konselor dengan tombol Grup Jadwal aktif.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_schedule.dart';
import '../../../models/counseling/counselor_schedule_template.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import '../../counseling/counselor/counselor_client_detail_screen.dart';
import 'create_schedule_preset_screen.dart';
import 'widgets/saved_presets_sheet.dart';
import 'widgets/schedule_slot_detail_sheet.dart';
import 'widgets/schedule_week_grid.dart';

class CounselorScheduleScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;

  const CounselorScheduleScreen({
    super.key,
    this.counselorId = '',
    this.counselingService,
    this.profileService,
  });

  @override
  State<CounselorScheduleScreen> createState() =>
      _CounselorScheduleScreenState();
}

class _CounselorScheduleScreenState extends State<CounselorScheduleScreen> {
  static const double _sheetTopRadius = 28.0;

  late final CounselingService _counselingService;
  late final ProfileService _profileService;
  late DateTime _weekStart;

  UserProfile? _counselor;
  List<CounselingSchedule> _schedules = [];
  List<ScheduleGroupSummary> _activeGroups = [];
  bool _isLoading = true;
  bool _hasError = false;

  String get _effectiveCounselorId {
    final trimmed = widget.counselorId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return SupabaseConfig.client.auth.currentUser?.id ?? '';
  }

  @override
  void initState() {
    super.initState();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _weekStart = _sundayOfWeek(DateTime.now());
    _loadData();
  }

  DateTime _sundayOfWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return d.subtract(Duration(days: d.weekday % 7));
  }

  List<DateTime> get _weekDates =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  String _weekRangeLabel(BuildContext context) {
    final first = _weekDates.first;
    final last = _weekDates.last;
    if (first.month == last.month) {
      return '${first.day}–${last.day} '
          '${AppDateFormatter.monthShort(first.month, context: context)} '
          '${first.year}';
    }
    return '${first.day} ${AppDateFormatter.monthShort(first.month, context: context)} – '
        '${last.day} ${AppDateFormatter.monthShort(last.month, context: context)} '
        '${last.year}';
  }

  Future<void> _loadData({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final targetId = _effectiveCounselorId;
      if (targetId.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
        return;
      }

      final (counselorProfile, schedules, templates) = await (
        _profileService.getProfile(targetId),
        _counselingService.getCounselorSchedules(targetId),
        _counselingService.getAllScheduleTemplates(targetId),
      ).wait;

      final activeSchedules = schedules
          .where((s) => s.status != CounselingScheduleStatus.completed)
          .toList();

      // Hanya grup yang belum dihapus & masih punya minimal 1 slot aktif di masa depan
      final groups = <ScheduleGroupSummary>[];
      for (final tpl in templates) {
        if (tpl.isDeleted) continue;
        final groupSlots = activeSchedules
            .where((s) => s.templateId == tpl.id)
            .toList();
        if (groupSlots.isEmpty) continue;

        final openCount = groupSlots
            .where((s) => s.status == CounselingScheduleStatus.available)
            .length;
        final bookedCount = groupSlots
            .where((s) => s.status == CounselingScheduleStatus.booked)
            .length;
        final displayPrice = tpl.defaultPrice > 0
            ? tpl.defaultPrice
            : groupSlots.first.price;

        groups.add(
          ScheduleGroupSummary(
            template: tpl,
            openSlotsCount: openCount,
            bookedSlotsCount: bookedCount,
            displayPrice: displayPrice,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _counselor = counselorProfile;
        _schedules = activeSchedules;
        _activeGroups = groups;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorScheduleScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _openCreateOrEditGroup({
    CounselorScheduleTemplate? editingTemplate,
  }) async {
    if (_counselor == null) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CreateSchedulePresetScreen(
          counselor: _counselor!,
          counselingService: _counselingService,
          editingTemplate: editingTemplate,
        ),
      ),
    );
    if (changed == true) await _loadData(showFullLoader: false);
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
            profileService: _profileService,
          ),
        ),
      );
      await _loadData(showFullLoader: false);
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
    if (changed) await _loadData(showFullLoader: false);
  }

  Future<void> _openScheduleGroups() async {
    final result = await showScheduleGroupsSheet(
      context,
      groups: _activeGroups,
      counselingService: _counselingService,
    );
    if (!mounted || result == null) return;
    if (result.editTemplate != null) {
      await _openCreateOrEditGroup(editingTemplate: result.editTemplate);
      return;
    }
    if (result.deleted) {
      await _loadData(showFullLoader: false);
    }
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
                    context.tr('jadwal_judul'),
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
              trailing: TextButton.icon(
                onPressed: _openScheduleGroups,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.softMint,
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.layers_outlined, size: 18),
                label: Text(
                  context.tr(
                    'jadwal_grup_tombol',
                    params: {'count': _activeGroups.length},
                  ),
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetTopRadius),
                ),
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: _hasError
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cloud_off_rounded,
                                  size: 38,
                                  color: AppColors.forestGreen,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  context.tr('jadwal_galat_muat'),
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _loadData(),
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: Text(context.tr('umum_muat_ulang')),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: [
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
                                        _weekRangeLabel(context),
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

                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: Row(
                                children: [
                                  _LegendDot(
                                    color: AppColors.softMint,
                                    borderColor: AppColors.forestGreen,
                                    label: context.tr('jadwal_status_terbuka'),
                                  ),
                                  const SizedBox(width: 14),
                                  _LegendDot(
                                    color: AppColors.forestGreen,
                                    borderColor: AppColors.forestGreen,
                                    label: context.tr('jadwal_status_dipesan'),
                                  ),
                                  const Spacer(),
                                  ElevatedButton.icon(
                                    onPressed: () => _openCreateOrEditGroup(),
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
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      context.tr('jadwal_tombol_buat'),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Expanded(
                              child: ScheduleWeekGrid(
                                weekDates: _weekDates,
                                schedules: _schedules,
                                isLoading: _isLoading,
                                onRefresh: () =>
                                    _loadData(showFullLoader: false),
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
