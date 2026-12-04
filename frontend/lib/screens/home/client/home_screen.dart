/// Halaman beranda utama aplikasi Gaya Hidup Teduh.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/app_notification.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_analysis_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import '../../diary/client/diary_form_screen.dart';
import '../../mailbox/mail_screen.dart';
import '../../profile/client/voucher_list_screen.dart';
import 'notification_screen.dart';
import 'widgets/counselor_recommendation_card.dart';
import 'widgets/diary_ai_summary_section.dart';
import 'widgets/home_hero_section.dart';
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

  int _streakDays = 0;
  bool _hasCheckedInToday = false;
  bool _isNotificationOverlayOpen = false;
  String _avatarAsset = 'assets/images/profilepicture/male_1.jpg';
  List<AppNotification> _unreadNotifications = [];
  List<UserProfile> _recommendedCounselors = [];
  DiaryAnalysisResult _diaryAnalysis = const RuleBasedDiaryAnalysisService()
      .analyzeDiaries([]);

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? MockMoodService();
    _notificationService =
        widget.notificationService ?? MockNotificationService();
    _profileService = widget.profileService ?? MockProfileService();
    _diaryService = widget.diaryService ?? MockDiaryService();
    _counselingService = widget.counselingService ?? MockCounselingService();
    AppNavigator.setActiveUser(fullname: widget.fullname);
    _pickRandomCounselors();
    _refreshHomeData();
  }

  void _pickRandomCounselors() {
    final all = List<UserProfile>.from(_counselingService.getCounselors());
    all.shuffle(Random());
    _recommendedCounselors = all.take(2).toList();
  }

  Future<void> _refreshHomeData() async {
    final userId = AppNavigator.currentUserId;
    final streak = await _moodService.getCurrentStreak(userId);
    final checkedInToday = await _moodService.hasCheckedInToday(userId);
    final unread = await _notificationService.getUnreadNotifications(userId);
    final profile = await _profileService.getProfile(userId);
    final diaries = await _diaryService.getDiaries(userId);
    if (!mounted) return;
    setState(() {
      _streakDays = streak;
      _hasCheckedInToday = checkedInToday;
      _unreadNotifications = unread;
      if (unread.isEmpty) {
        _isNotificationOverlayOpen = false;
      }
      _avatarAsset = profile.avatarAsset;
      _diaryAnalysis = _diaryAnalysisService.analyzeDiaries(diaries);
    });
  }

  Future<void> _handleTreeTap() async {
    if (_isNotificationOverlayOpen) {
      setState(() => _isNotificationOverlayOpen = false);
      return;
    }

    if (_hasCheckedInToday) {
      await AppNavigator.toMoodHistory(context);
      await _refreshHomeData();
      return;
    }

    final savedRecord = await AppNavigator.toMoodTracker(
      context,
      moodService: _moodService,
    );
    if (savedRecord != null) {
      await _refreshHomeData();
    }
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

  Future<void> _openCreateNewDiary() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => DiaryFormScreen(
          userId: AppNavigator.currentUserId,
          diaryService: _diaryService,
        ),
      ),
    );
    if (created == true) {
      await _refreshHomeData();
    }
  }

  Future<void> _openRecommendedCounselor(UserProfile counselor) async {
    await AppNavigator.toCounselorProfileFromHome(
      context,
      counselor: counselor,
      counselingService: _counselingService,
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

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
                              onRefresh: () async {
                                _pickRandomCounselors();
                                await _refreshHomeData();
                              },
                              child: CustomScrollView(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: ClampingScrollPhysics(),
                                ),
                                slivers: [
                                  SliverToBoxAdapter(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        HomeHeroSection(
                                          streakDays: _streakDays,
                                          hasCheckedInToday: _hasCheckedInToday,
                                          onTap: _handleTreeTap,
                                        ),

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
                                                DiaryAiSummarySection(
                                                  analysis: _diaryAnalysis,
                                                  onWriteTodayTap:
                                                      _openCreateNewDiary,
                                                ),

                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        20,
                                                        24,
                                                        0,
                                                      ),
                                                  child: CounselorRecommendationCard(
                                                    counselors:
                                                        _recommendedCounselors,
                                                    onCounselorTap:
                                                        _openRecommendedCounselor,
                                                    onSeeAllTap: () =>
                                                        AppNavigator.toBookSession(
                                                          context,
                                                        ),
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
    );
  }
}
