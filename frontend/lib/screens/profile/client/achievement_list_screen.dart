/// Halaman daftar pencapaian (gamifikasi) pengguna sisi Client.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gaya_hidup_teduh/services/notification_service.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user/achievement.dart';
import '../../../services/achievement_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import 'widgets/achievement_badge_card.dart';

class AchievementListScreen extends StatefulWidget {
  final String userId;
  final int? initialStreakDays;
  final int? initialDiaryCount;
  final AchievementService? achievementService;
  final MoodService? moodService;
  final DiaryService? diaryService;

  const AchievementListScreen({
    super.key,
    required this.userId,
    this.initialStreakDays,
    this.initialDiaryCount,
    this.achievementService,
    this.moodService,
    this.diaryService,
  });

  @override
  State<AchievementListScreen> createState() => _AchievementListScreenState();
}

class _AchievementListScreenState extends State<AchievementListScreen> {
  static const double _collapseDistance = 135.0;

  late final AchievementService _achievementService;
  late final MoodService _moodService;
  late final DiaryService _diaryService;
  final ScrollController _scrollController = ScrollController();

  List<Achievement> _achievements = [];
  AchievementRuleType? _selectedFilter;
  int _streakDays = 0;
  int _diaryCount = 0;
  double _scrollProgress = 0.0;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _achievementService =
        widget.achievementService ?? SupabaseAchievementService();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _streakDays = widget.initialStreakDays ?? 0;
    _diaryCount = widget.initialDiaryCount ?? 0;
    _scrollController.addListener(_onScroll);
    _loadData();
    unawaited(
      SupabaseNotificationService().markAsReadByType(
        userId: widget.userId,
        types: const ['achievement'],
      ),
    );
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

  Future<void> _loadData({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      final (achievements, streak, diaries) = await (
        _achievementService.getUserAchievements(widget.userId),
        _moodService.getCurrentStreak(widget.userId),
        _diaryService.getDiaries(widget.userId),
      ).wait;

      if (!mounted) return;
      setState(() {
        _achievements = achievements;
        _streakDays = streak;
        _diaryCount = diaries.length;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('AchievementListScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  int _progressFor(Achievement ach) {
    switch (ach.ruleType) {
      case AchievementRuleType.moodStreak:
        return _streakDays;
      case AchievementRuleType.diaryCount:
        return _diaryCount;
      case AchievementRuleType.other:
        return ach.isUnlocked ? ach.ruleValue : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
    final totalCount = _achievements.length;
    final overallRatio = totalCount == 0 ? 0.0 : unlockedCount / totalCount;

    final filtered = _selectedFilter == null
        ? _achievements
        : _achievements.where((a) => a.ruleType == _selectedFilter).toList();

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('ach_judul'),
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return RefreshIndicator(
                  color: AppColors.forestGreen,
                  backgroundColor: AppColors.warmIvory,
                  displacement: 18,
                  onRefresh: () => _loadData(showLoader: false),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: TeduhScrollFadeSection(
                            scrollProgress: _scrollProgress,
                            child: DefaultHeroSection(
                              backgroundColor: AppColors.forestGreen,
                              title: context.tr('ach_judul'),
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('ach_subjudul'),
                              extraContent: totalCount > 0
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.tr(
                                              'ach_progres_label',
                                              params: {
                                                'unlocked': unlockedCount,
                                                'total': totalCount,
                                              },
                                            ),
                                            style: textTheme.labelMedium
                                                ?.copyWith(
                                                  color: AppColors.softMint,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: LinearProgressIndicator(
                                              value: overallRatio,
                                              minHeight: 7,
                                              backgroundColor: AppColors
                                                  .pureWhite
                                                  .withValues(alpha: 0.18),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                    Color
                                                  >(AppColors.sageGreen),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            color: AppColors.warmIvory,
                            padding: EdgeInsets.only(
                              top: 18,
                              bottom: 24 + bottomInset,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    0,
                                    24,
                                    18,
                                  ),
                                  child: Row(
                                    children: [
                                      _buildFilterPill(
                                        label: context.tr('ach_filter_semua'),
                                        type: null,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildFilterPill(
                                        label: context.tr('ach_filter_mood'),
                                        type: AchievementRuleType.moodStreak,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildFilterPill(
                                        label: context.tr('ach_filter_diary'),
                                        type: AchievementRuleType.diaryCount,
                                      ),
                                    ],
                                  ),
                                ),

                                if (_isLoading)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 64),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  )
                                else if (_hasError)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
                                    child: Center(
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
                                            context.tr('ach_galat_muat'),
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          OutlinedButton.icon(
                                            onPressed: _loadData,
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                              size: 18,
                                            ),
                                            label: Text(
                                              context.tr('umum_muat_ulang'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else if (filtered.isEmpty)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.emoji_events_outlined,
                                            size: 42,
                                            color: AppColors.forestGreen,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            context.tr('ach_kosong_judul'),
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            context.tr('ach_kosong_desc'),
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: Column(
                                      children: filtered.asMap().entries.map((
                                        entry,
                                      ) {
                                        final isLast =
                                            entry.key == filtered.length - 1;
                                        final ach = entry.value;
                                        return AchievementBadgeCard(
                                          achievement: ach,
                                          currentProgress: _progressFor(ach),
                                          margin: EdgeInsets.only(
                                            bottom: isLast ? 0 : 12,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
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
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required AchievementRuleType? type,
  }) {
    final isSelected = _selectedFilter == type;
    return Pill(
      label: label,
      backgroundColor: isSelected ? AppColors.forestGreen : AppColors.pureWhite,
      foregroundColor: isSelected ? AppColors.pureWhite : AppColors.forestGreen,
      borderColor: isSelected
          ? AppColors.forestGreen
          : AppColors.forestGreen.withValues(alpha: 0.25),
      borderRadius: 18,
      fontSize: 13,
      animate: true,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      onTap: () => setState(() => _selectedFilter = type),
    );
  }
}
