/// Halaman riwayat suasana hati harian dan progres streak Pohon Kehidupan.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_clock.dart';
import '../../../models/mood/mood_level.dart';
import '../../../models/mood/mood_record.dart';
import '../../../services/mood_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/week_calendar_strip.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import 'widgets/mood_analysis_card.dart';
import 'widgets/mood_emotion_breakdown_card.dart';
import 'widgets/mood_streak_card.dart';

class MoodHistoryScreen extends StatefulWidget {
  final String userId;
  final MoodService? moodService;

  const MoodHistoryScreen({
    super.key,
    this.userId = '278392',
    this.moodService,
  });

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  static const double _collapseDistance = 135.0;
  static const double _sheetTopRadius = 28.0;

  late final MoodService _moodService;
  final ScrollController _scrollController = ScrollController();

  DateTime _selectedDate = AppClock.today();
  DateTime _lastClockDay = AppClock.today();
  MoodRecord? _currentRecord;
  int _streakDays = 0;
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _scrollController.addListener(_onScroll);
    AppClock.instance.addListener(_onClockChanged);
    _loadData();
  }

  void _onClockChanged() {
    if (!mounted) return;
    final currentDay = AppClock.today();
    if (currentDay.year != _lastClockDay.year ||
        currentDay.month != _lastClockDay.month ||
        currentDay.day != _lastClockDay.day) {
      _lastClockDay = currentDay;
      _selectedDate = currentDay;
      _loadData();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nextProgress = (_scrollController.offset / _collapseDistance).clamp(
      0.0,
      1.0,
    );
    if ((nextProgress - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = nextProgress);
    }
  }

  @override
  void dispose() {
    AppClock.instance.removeListener(_onClockChanged);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  String _localizedMoodLevel(BuildContext context, MoodLevel level) {
    return switch (level) {
      MoodLevel.veryLow => context.tr('mood_level_sangat_rendah'),
      MoodLevel.low => context.tr('mood_level_rendah'),
      MoodLevel.balance => context.tr('mood_level_seimbang'),
      MoodLevel.high => context.tr('mood_level_baik'),
      MoodLevel.veryHigh => context.tr('mood_level_sangat_baik'),
    };
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final now = AppClock.now();
      _lastClockDay = DateTime(now.year, now.month, now.day);
      final (record, streak) = await (
        _moodService.getRecordByDate(widget.userId, _selectedDate),
        _moodService.getCurrentStreak(widget.userId),
      ).wait;
      if (!mounted) return;
      setState(() {
        _currentRecord = record;
        _streakDays = streak;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('MoodHistoryScreen load error: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('mood_riwayat_judul'),
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),

          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_sheetTopRadius),
              ),
              child: ColoredBox(
                color: AppColors.forestGreen,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return RefreshIndicator(
                      color: AppColors.forestGreen,
                      backgroundColor: AppColors.warmIvory,
                      displacement: 18,
                      onRefresh: _loadData,
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: ClampingScrollPhysics(),
                        ),
                        slivers: [
                          // Zona 1 (Forest Green): DefaultHeroSection
                          SliverToBoxAdapter(
                            child: ColoredBox(
                              color: AppColors.forestGreen,
                              child: TeduhScrollFadeSection(
                                scrollProgress: _scrollProgress,
                                child: DefaultHeroSection(
                                  backgroundColor: AppColors.forestGreen,
                                  title: context.tr('mood_riwayat_judul'),
                                  titleStyle: textTheme.displaySmall,
                                  subtitle: context.tr(
                                    'mood_riwayat_subjudul',
                                  ),
                                  statusPills: [
                                    if (_currentRecord != null)
                                      Pill(
                                        icon: Icons.favorite_outline_rounded,
                                        label: context.tr(
                                          'mood_pill_status',
                                          params: {
                                            'level': _localizedMoodLevel(
                                              context,
                                              _currentRecord!.overallLevel,
                                            ),
                                          },
                                        ),
                                        backgroundColor: _currentRecord!
                                            .overallLevel
                                            .activeColor,
                                        foregroundColor:
                                            _currentRecord!
                                                .overallLevel
                                                .useLightForeground
                                            ? AppColors.pureWhite
                                            : AppColors.bodyText,
                                        fontWeight: FontWeight.w700,
                                      )
                                    else
                                      Pill(
                                        icon: Icons.event_busy_outlined,
                                        label: context.tr(
                                          'mood_belum_checkin_pill',
                                        ),
                                        backgroundColor: AppColors.pureWhite
                                            .withValues(alpha: 0.16),
                                        foregroundColor: AppColors.offWhite,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    
                          // Zona 2 (Warm Ivory Surface Sheet)
                          SliverToBoxAdapter(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: DefaultSurfaceSheet(
                                backgroundColor: AppColors.warmIvory,
                                topRadius: _sheetTopRadius,
                                padding: EdgeInsets.only(
                                  top: 16,
                                  bottom: 28 + bottomInset,
                                ),
                                includeBottomSafeArea: false,
                                showTopBorder: false,
                                showTopShadow: false,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    WeekCalendarStrip(
                                      selectedDate: _selectedDate,
                                      allowFutureDates: false,
                                      onDateSelected: (newDate) {
                                        setState(
                                          () => _selectedDate = newDate,
                                        );
                                        _loadData();
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.forestGreen.withValues(
                                        alpha: 0.12,
                                      ),
                                    ),
                                    if (_isLoading)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 64,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.forestGreen,
                                          ),
                                        ),
                                      )
                                    else ...[
                                      MoodStreakCard(streakDays: _streakDays),
                                      if (_currentRecord != null) ...[
                                        MoodAnalysisCard(
                                          record: _currentRecord!,
                                        ),
                                        MoodEmotionBreakdownCard(
                                          record: _currentRecord!,
                                        ),
                                      ] else
                                        _buildEmptyDaySection(
                                          context,
                                          textTheme,
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDaySection(BuildContext context, TextTheme textTheme) {
    return DefaultSection(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
      child: Row(
        children: [
          Image.asset(
            'assets/images/homepage/Streak1-png.png',
            width: 80,
            height: 92,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('mood_belum_checkin_judul'),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('mood_belum_checkin_desc'),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
