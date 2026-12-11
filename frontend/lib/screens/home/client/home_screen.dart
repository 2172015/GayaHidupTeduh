/// Halaman beranda utama aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/app_notification.dart';
import '../../../models/diary/diary.dart';
import '../../../models/mood/mood_dimension.dart';
import '../../../models/mood/mood_record.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_analysis_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import '../../mailbox/mail_screen.dart';
import '../../profile/client/voucher_list_screen.dart';
import 'notification_screen.dart';
import 'widgets/diary_ai_summary_section.dart';
import 'widgets/home_counseling_strip.dart';
import 'widgets/home_hero_section.dart';
import 'widgets/home_mood_checkin_section.dart';
import 'widgets/notification_card.dart';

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

class HomeScreen extends StatefulWidget {
  final String fullname;
  final MoodService? moodService;
  final NotificationService? notificationService;
  final ProfileService? profileService;
  final DiaryService? diaryService;
  final CounselingService? counselingService;

  const HomeScreen({
    super.key,
    this.fullname = 'User',
    this.moodService,
    this.notificationService,
    this.profileService,
    this.diaryService,
    this.counselingService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _sheetTopRadius = 28.0;

  late final MoodService _moodService;
  late final NotificationService _notificationService;
  late final ProfileService _profileService;
  late final DiaryService _diaryService;
  late final CounselingService _counselingService;
  final RuleBasedDiaryAnalysisService _diaryAnalysisService =
      const RuleBasedDiaryAnalysisService();

  // State Mood & Gamifikasi
  int _streakDays = 0;
  bool _hasCheckedInToday = false;
  MoodRecord? _todayMoodRecord;
  List<bool> _weeklyCheckIns = List<bool>.filled(7, false);

  // State Inline Mood Check-In (saat belum check-in hari ini)
  List<MoodDimension> _moodDimensions = [];
  final Map<String, int> _moodScores = {};
  int _moodStepIndex = 0;
  bool _isSavingMood = false;
  bool _isLoadingHome = true;

  // State Diary, Profil & Notifikasi
  Diary? _todayDiary;
  bool _isNotificationOverlayOpen = false;
  String _avatarAsset = 'assets/images/profilepicture/male_1.jpg';
  List<AppNotification> _unreadNotifications = [];
  DiaryAnalysisResult _diaryAnalysis = const RuleBasedDiaryAnalysisService()
      .analyzeDiaries([]);

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _notificationService =
        widget.notificationService ?? MockNotificationService();
    _profileService = widget.profileService ?? MockProfileService();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _counselingService = widget.counselingService ?? MockCounselingService();

    if (AppNavigator.currentUser == null) {
      AppNavigator.setActiveUser(fullname: widget.fullname);
    }

    _refreshHomeData();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  Future<List<bool>> _loadWeeklyCheckIns(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));

    final checkedDates = await _moodService.getCheckedInDatesInRange(
      userId,
      monday,
      sunday,
    );

    return List.generate(7, (index) {
      final day = monday.add(Duration(days: index));
      return checkedDates.contains(day);
    });
  }

  Future<void> _refreshHomeData() async {
    final userId = AppNavigator.currentUserId;
    if (userId.isEmpty) {
      if (mounted) setState(() => _isLoadingHome = false);
      return;
    }

    try {
      final now = DateTime.now();
      final streak = await _moodService.getCurrentStreak(userId);
      final checkedInToday = await _moodService.hasCheckedInToday(userId);
      final todayRecord = checkedInToday
          ? await _moodService.getRecordByDate(userId, now)
          : null;
      final weekly = await _loadWeeklyCheckIns(userId);

      List<MoodDimension> dimensions = _moodDimensions;
      if (!checkedInToday && dimensions.isEmpty) {
        dimensions = await _moodService.getFormDimensions();
        for (final dim in dimensions) {
          _moodScores.putIfAbsent(dim.dimensionId, () => 3);
        }
      }

      final unread = await _notificationService.getUnreadNotifications(userId);
      final diaries = await _diaryService.getDiaries(userId);
      final sessionAvatar = AppNavigator.currentUser?.profilePicture;
      final fallbackProfile = (sessionAvatar == null || sessionAvatar.isEmpty)
          ? await _profileService.getProfile(userId)
          : null;

      final todayDiaries =
          diaries.where((d) => _isSameDay(d.createdAt, now)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (!mounted) return;
      setState(() {
        _isLoadingHome = false;
        _streakDays = streak;
        _hasCheckedInToday = checkedInToday;
        _todayMoodRecord = todayRecord;
        _weeklyCheckIns = weekly;
        _moodDimensions = dimensions;
        _unreadNotifications = unread;
        if (unread.isEmpty) {
          _isNotificationOverlayOpen = false;
        }
        _avatarAsset = (sessionAvatar != null && sessionAvatar.isNotEmpty)
            ? sessionAvatar
            : (fallbackProfile?.avatarAsset ?? _avatarAsset);
        _todayDiary = todayDiaries.firstOrNull;
        _diaryAnalysis = _diaryAnalysisService.analyzeDiaries(diaries);
      });
    } catch (e) {
      debugPrint('HomeScreen refresh error: $e');
      if (mounted) {
        setState(() => _isLoadingHome = false);
      }
    }
  }

  Future<void> _handleMoodNextOrSave() async {
    if (_moodDimensions.isEmpty) return;
    final isLastStep = _moodStepIndex == _moodDimensions.length - 1;

    if (!isLastStep) {
      setState(() => _moodStepIndex += 1);
      return;
    }

    setState(() => _isSavingMood = true);
    try {
      await _moodService.saveCheckIn(
        userId: AppNavigator.currentUserId,
        dimensions: _moodDimensions,
        scoresByDimensionId: _moodScores,
      );
      if (!mounted) return;
      setState(() {
        _isSavingMood = false;
        _moodStepIndex = 0;
      });
      await _refreshHomeData();
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isSavingMood = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.errorRed),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSavingMood = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _openMoodHistory() async {
    if (_isNotificationOverlayOpen) {
      setState(() => _isNotificationOverlayOpen = false);
      return;
    }
    await AppNavigator.toMoodHistory(context);
    await _refreshHomeData();
  }

  void _handleNotificationTriggerTap() {
    if (_unreadNotifications.isEmpty) {
      _openNotificationScreen();
      return;
    }
    setState(() {
      _isNotificationOverlayOpen = !_isNotificationOverlayOpen;
    });
  }

  Future<void> _openNotificationScreen() async {
    setState(() => _isNotificationOverlayOpen = false);
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NotificationScreen(
          userId: AppNavigator.currentUserId,
          notificationService: _notificationService,
          counselingService: _counselingService,
          profileService: _profileService,
        ),
      ),
    );
    await _refreshHomeData();
  }

  Future<void> _handleBannerNotificationTap(AppNotification item) async {
    setState(() => _isNotificationOverlayOpen = false);
    await _notificationService.markAsRead(item.id);
    if (!mounted) return;

    switch (item.category) {
      case NotificationCategory.mail:
        final userId = AppNavigator.currentUserId;
        final bookings = await _counselingService.getUserBookings(userId);
        if (!mounted) return;

        final matched =
            bookings
                .where(
                  (b) =>
                      b.sessionId == item.referenceId ||
                      b.primaryItem.counselor.id == item.referenceId,
                )
                .firstOrNull ??
            bookings.where((b) => b.status.isOngoing).firstOrNull ??
            bookings.firstOrNull;

        if (matched != null) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => MailScreen(
                booking: matched,
                currentUserId: userId,
                currentUserName: AppNavigator.currentFullname,
                currentUserAvatarAsset: _avatarAsset,
              ),
            ),
          );
        } else {
          AppNavigator.toCounseling(context);
          return;
        }
        break;
      case NotificationCategory.counseling:
        AppNavigator.toCounseling(context);
        return;
      case NotificationCategory.voucher:
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                VoucherListScreen(userId: AppNavigator.currentUserId),
          ),
        );
        break;
      case NotificationCategory.streak:
        await AppNavigator.toMoodHistory(context);
        break;
    }

    await _refreshHomeData();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final showInlineMoodForm =
        !_isLoadingHome && !_hasCheckedInToday && _moodDimensions.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: TeduhLoadingOverlay(
        isLoading: _isSavingMood,
        message: context.tr('home_mood_menyimpan'),
        child: TeduhScaffold(
          backgroundColor: AppColors.forestGreen,
          useGradient: false,
          safeAreaTop: false,
          bottomNavigationBar: TeduhBottomNav(
            currentIndex: 0,
            onTap: (index) => AppNavigator.onBottomNavTapped(
              context,
              currentIndex: 0,
              targetIndex: index,
            ),
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  TeduhPageHeader(
                    backgroundColor: AppColors.forestGreen,
                    padding: EdgeInsets.fromLTRB(24, topInset + 8, 24, 10),
                    leading: Align(
                      alignment: Alignment.centerRight,
                      child: HomeNotificationTrigger(
                        unreadCount: _unreadNotifications.length,
                        isExpanded: _isNotificationOverlayOpen,
                        onTap: _handleNotificationTriggerTap,
                      ),
                    ),
                    showProfilePicture: true,
                    avatarAsset: _avatarAsset,
                    avatarBorderColor: AppColors.sageGreen,
                    onProfileTap: () {
                      if (_isNotificationOverlayOpen) {
                        setState(() => _isNotificationOverlayOpen = false);
                      }
                      AppNavigator.toProfile(context);
                    },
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
                            return ScrollConfiguration(
                              behavior: const _NoStretchScrollBehavior(),
                              child: RefreshIndicator(
                                color: AppColors.forestGreen,
                                backgroundColor: AppColors.warmIvory,
                                displacement: 18,
                                onRefresh: _refreshHomeData,
                                child: CustomScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: ClampingScrollPhysics(),
                                  ),
                                  slivers: [
                                    SliverToBoxAdapter(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Zona 1 (Forest Green): Loading / Pohon Kehidupan / Inline Check-In / Empty Guard
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 280,
                                            ),
                                            child: _isLoadingHome
                                                ? const SizedBox(
                                                    key: ValueKey(
                                                      'home_mood_hero_loading',
                                                    ),
                                                    height: 160,
                                                    child: Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                            color: AppColors
                                                                .sageGreen,
                                                          ),
                                                    ),
                                                  )
                                                : _hasCheckedInToday
                                                ? HomeHeroSection(
                                                    key: const ValueKey(
                                                      'home_mood_hero_tree',
                                                    ),
                                                    streakDays: _streakDays,
                                                    todayRecord:
                                                        _todayMoodRecord,
                                                    weeklyCheckIns:
                                                        _weeklyCheckIns,
                                                    onTap: _openMoodHistory,
                                                  )
                                                : showInlineMoodForm
                                                ? HomeMoodCheckInHero(
                                                    key: const ValueKey(
                                                      'home_mood_hero_checkin',
                                                    ),
                                                    dimension:
                                                        _moodDimensions[_moodStepIndex],
                                                    currentStep:
                                                        _moodStepIndex + 1,
                                                    totalSteps:
                                                        _moodDimensions.length,
                                                  )
                                                : Padding(
                                                    key: const ValueKey(
                                                      'home_mood_hero_empty',
                                                    ),
                                                    padding:
                                                        const EdgeInsets.fromLTRB(
                                                          24,
                                                          16,
                                                          24,
                                                          24,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .cloud_off_rounded,
                                                          color: AppColors
                                                              .softMint,
                                                          size: 32,
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          context.tr(
                                                            'home_mood_data_kosong',
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                    color: AppColors
                                                                        .pureWhite,
                                                                  ),
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        OutlinedButton.icon(
                                                          onPressed: () {
                                                            setState(
                                                              () =>
                                                                  _isLoadingHome =
                                                                      true,
                                                            );
                                                            _refreshHomeData();
                                                          },
                                                          style: OutlinedButton.styleFrom(
                                                            foregroundColor:
                                                                AppColors
                                                                    .pureWhite,
                                                            side: const BorderSide(
                                                              color: AppColors
                                                                  .sageGreen,
                                                            ),
                                                          ),
                                                          icon: const Icon(
                                                            Icons
                                                                .refresh_rounded,
                                                            size: 18,
                                                          ),
                                                          label: Text(
                                                            context.tr(
                                                              'umum_muat_ulang',
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                          ),

                                          // Zona 2 (Warm Ivory Sheet)
                                          ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minHeight: constraints.maxHeight,
                                            ),
                                            child: DefaultSurfaceSheet(
                                              backgroundColor:
                                                  AppColors.warmIvory,
                                              topRadius: _sheetTopRadius,
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                                bottom: 28,
                                              ),
                                              includeBottomSafeArea: false,
                                              showTopBorder: false,
                                              showTopShadow: false,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (showInlineMoodForm)
                                                    HomeMoodCheckInPanel(
                                                      dimensions:
                                                          _moodDimensions,
                                                      currentStepIndex:
                                                          _moodStepIndex,
                                                      scoresByDimensionId:
                                                          _moodScores,
                                                      isSaving: _isSavingMood,
                                                      onScoreChanged: (score) {
                                                        final dimId =
                                                            _moodDimensions[_moodStepIndex]
                                                                .dimensionId;
                                                        setState(() {
                                                          _moodScores[dimId] =
                                                              score;
                                                        });
                                                      },
                                                      onPrevious: () {
                                                        if (_moodStepIndex >
                                                            0) {
                                                          setState(
                                                            () =>
                                                                _moodStepIndex -=
                                                                    1,
                                                          );
                                                        }
                                                      },
                                                      onNextOrSave:
                                                          _handleMoodNextOrSave,
                                                    ),

                                                  DiaryAiSummarySection(
                                                    analysis: _diaryAnalysis,
                                                    todayDiary: _todayDiary,
                                                    onWriteTodayTap: () =>
                                                        AppNavigator.toDiary(
                                                          context,
                                                        ),
                                                    onEditTodayTap: () =>
                                                        AppNavigator.toDiary(
                                                          context,
                                                        ),
                                                  ),

                                                  HomeCounselingStrip(
                                                    onTap: () =>
                                                        AppNavigator.toBookSession(
                                                          context,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_isNotificationOverlayOpen && _unreadNotifications.isNotEmpty)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () =>
                        setState(() => _isNotificationOverlayOpen = false),
                    child: Container(
                      color: AppColors.black.withValues(alpha: 0.16),
                    ),
                  ),
                ),
              Positioned(
                top: topInset + 62,
                left: 24,
                right: 24,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.94,
                          end: 1.0,
                        ).animate(animation),
                        alignment: Alignment.topRight,
                        child: child,
                      ),
                    );
                  },
                  child:
                      (_isNotificationOverlayOpen &&
                          _unreadNotifications.isNotEmpty)
                      ? NotificationCard(
                          key: const ValueKey('notif_dropdown_open'),
                          unreadNotifications: _unreadNotifications,
                          onNotificationTap: _handleBannerNotificationTap,
                          onSeeAllPressed: _openNotificationScreen,
                        )
                      : const SizedBox.shrink(
                          key: ValueKey('notif_dropdown_closed'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
