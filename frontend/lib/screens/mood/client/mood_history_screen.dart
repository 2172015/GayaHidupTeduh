/// Halaman riwayat suasana hati harian dan progres streak Pohon Kehidupan.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/mood/mood_record.dart';
import '../../../services/mood_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/display/week_calendar_strip.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import 'widgets/mood_analysis_card.dart';
import 'widgets/mood_emotion_breakdown_card.dart';
import 'widgets/mood_streak_card.dart';

class _NoStretchScrollBehavior extends ScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Layar riwayat check-in mood harian dengan header [TeduhScrollHeader],
/// [DefaultHeroSection], [WeekCalendarStrip], kartu progres [MoodStreakCard],
/// serta analisis keseluruhan dan per dimensi.
class MoodHistoryScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data mood.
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

  DateTime _selectedDate = DateTime.now();
  MoodRecord? _currentRecord;
  int _streakDays = 0;
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _scrollController.addListener(_onScroll);
    _loadData();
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final record = await _moodService.getRecordByDate(
      widget.userId,
      _selectedDate,
    );
    final streak = await _moodService.getCurrentStreak(widget.userId);
    if (!mounted) return;
    setState(() {
      _currentRecord = record;
      _streakDays = streak;
      _isLoading = false;
    });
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
          // 1. Pinned Top Header Forest Green
          TeduhScrollHeader(
            title: 'Riwayat Mood',
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),

          // 2. Curved Viewport (Sudut melengkung atas bertahan saat di-scroll)
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_sheetTopRadius),
              ),
              child: ColoredBox(
                color: AppColors.forestGreen,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ScrollConfiguration(
                      behavior: const _NoStretchScrollBehavior(),
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const ClampingScrollPhysics(),
                        slivers: [
                          // Zona 1 (Forest Green): DefaultHeroSection
                          SliverToBoxAdapter(
                            child: ColoredBox(
                              color: AppColors.forestGreen,
                              child: TeduhScrollFadeSection(
                                scrollProgress: _scrollProgress,
                                child: DefaultHeroSection(
                                  backgroundColor: AppColors.forestGreen,
                                  title: 'Riwayat Mood',
                                  titleStyle: textTheme.displaySmall,
                                  subtitle: 'Telusuri jejak suasana hati dan perkembangan harianmu',
                                  statusPills: [
                                    if (_currentRecord != null)
                                      Pill(
                                        icon: Icons.favorite_outline_rounded,
                                        label:
                                            'Mood: ${_currentRecord!.overallLevel.label}',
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
                                        label: 'Belum Check-In',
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    WeekCalendarStrip(
                                      selectedDate: _selectedDate,
                                      allowFutureDates: false,
                                      onDateSelected: (newDate) {
                                        setState(() => _selectedDate = newDate);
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
                                        _buildEmptyDaySection(textTheme),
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

  Widget _buildEmptyDaySection(TextTheme textTheme) {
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
                Text('Belum ada Check-In', style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Tidak ada catatan suasana hati yang tersimpan pada tanggal ini.',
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
