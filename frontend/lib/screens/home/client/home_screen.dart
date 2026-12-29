/// Halaman beranda utama aplikasi Gaya Hidup Teduh.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_clock.dart';
import '../../../core/utils/diary_draft_storage.dart';
import '../../../models/common/app_notification.dart';
import '../../../models/diary/diary.dart';
import '../../../models/diary/diary_aspect.dart';
import '../../../models/mood/mood_dimension.dart';
import '../../../models/mood/mood_record.dart';
import '../../../services/ai_summary_service.dart';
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
import 'widgets/home_hero_section.dart';
import 'widgets/home_mood_checkin_section.dart';
import 'widgets/notification_card.dart';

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

  VoidCallback? _unsubscribeNotifications;
  StreamSubscription<AiSummaryUpdateEvent>? _aiSummarySub;
  Timer? _notifDebounce;
  Timer? _draftSaveDebounce;

  // State Mood & Gamifikasi
  int _streakDays = 0;
  bool _hasCheckedInToday = false;
  MoodRecord? _todayMoodRecord;

  // State Inline Mood Check-In (saat belum check-in hari ini)
  List<MoodDimension> _moodDimensions = [];
  final Map<String, int> _moodScores = {};
  int _moodStepIndex = 0;
  bool _isSavingMood = false;
  bool _isLoadingHome = true;

  // State Diary Inline & Auto-Save Draf
  Diary? _todayDiary;
  List<DiaryAspect> _diaryAspects = [];
  final TextEditingController _diaryTitleController = TextEditingController();
  final Map<String, TextEditingController> _diaryAspectControllers = {};
  final Set<String> _draftedAspectIds = {};
  int _homeDiaryAspectIndex = 0;
  bool _isSavingDiary = false;
  bool _hasDiaryDraft = false;
  bool _suppressDraftListeners = false;

  // State Profil & Notifikasi
  DateTime _lastClockDay = AppClock.today();
  bool _isNotificationOverlayOpen = false;
  String? _avatarAsset;
  List<AppNotification> _unreadNotifications = [];
  DiaryAnalysisResult _diaryAnalysis = const RuleBasedDiaryAnalysisService()
      .analyzeDiaries([]);

  List<DiaryAspect> get _unfilledDiaryAspects {
    final diary = _todayDiary;
    if (diary == null) return _diaryAspects;
    return diary.details
        .where((detail) => (detail.content?.trim() ?? '').isEmpty)
        .map((detail) => detail.aspect)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _notificationService =
        widget.notificationService ?? SupabaseNotificationService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();

    if (AppNavigator.currentUser == null) {
      AppNavigator.setActiveUser(fullname: widget.fullname);
    }

    _avatarAsset = AppNavigator.currentAvatarAsset;
    _diaryTitleController.addListener(_onInlineDiaryFieldChanged);

    AppClock.instance.addListener(_onClockChanged);
    _refreshHomeData(forceResetDiaryDraft: true);
    _unsubscribeNotifications = _notificationService.subscribeToNotifications(
      userId: AppNavigator.currentUserId,
      onChanged: _scheduleUnreadNotificationRefresh,
    );

    _aiSummarySub = AiSummaryService.onSummaryUpdated.listen((_) {
      if (mounted) _refreshHomeData();
    });
  }

  void _onClockChanged() {
    if (!mounted) return;
    final currentDay = AppClock.today();
    if (!_isSameDay(currentDay, _lastClockDay)) {
      _lastClockDay = currentDay;
      setState(() {
        _isLoadingHome = true;
        _moodStepIndex = 0;
        _moodScores.clear();
        _homeDiaryAspectIndex = 0;
      });
      _refreshHomeData(forceResetDiaryDraft: true);
    }
  }

  @override
  void dispose() {
    AppClock.instance.removeListener(_onClockChanged);
    _notifDebounce?.cancel();
    _draftSaveDebounce?.cancel();
    _unsubscribeNotifications?.call();
    _aiSummarySub?.cancel();
    _diaryTitleController.removeListener(_onInlineDiaryFieldChanged);
    _diaryTitleController.dispose();
    for (final ctrl in _diaryAspectControllers.values) {
      ctrl.dispose();
    }
    _diaryAspectControllers.clear();
    super.dispose();
  }

  void _onInlineDiaryFieldChanged() {
    if (_suppressDraftListeners) return;

    final nextDraftedIds = <String>{};
    _diaryAspectControllers.forEach((aspectId, ctrl) {
      if (ctrl.text.trim().isNotEmpty) {
        nextDraftedIds.add(aspectId);
      }
    });

    final titleHasDraft =
        _todayDiary == null && _diaryTitleController.text.trim().isNotEmpty;
    final nextHasDraft = nextDraftedIds.isNotEmpty || titleHasDraft;

    final idsChanged =
        nextDraftedIds.length != _draftedAspectIds.length ||
        !nextDraftedIds.containsAll(_draftedAspectIds);

    if ((idsChanged || nextHasDraft != _hasDiaryDraft) && mounted) {
      setState(() {
        _draftedAspectIds
          ..clear()
          ..addAll(nextDraftedIds);
        _hasDiaryDraft = nextHasDraft;
      });
    }

    _scheduleHomeDiaryDraftSave();
  }

  void _scheduleHomeDiaryDraftSave() {
    _draftSaveDebounce?.cancel();
    _draftSaveDebounce = Timer(const Duration(milliseconds: 400), () {
      _persistHomeDiaryDraftNow();
    });
  }

  Future<void> _persistHomeDiaryDraftNow() async {
    _draftSaveDebounce?.cancel();
    final userId = AppNavigator.currentUserId;
    if (userId.isEmpty) return;

    final draftMap = <String, String>{};
    _diaryAspectControllers.forEach((aspectId, ctrl) {
      if (ctrl.text.trim().isNotEmpty) {
        draftMap[aspectId] = ctrl.text;
      }
    });

    final draftTitle = _todayDiary == null ? _diaryTitleController.text : '';
    if (draftTitle.trim().isEmpty && draftMap.isEmpty) {
      await DiaryDraftStorage.clear(userId, AppClock.today());
      return;
    }

    await DiaryDraftStorage.save(
      userId: userId,
      date: AppClock.today(),
      title: draftTitle,
      aspectContents: draftMap,
    );
  }

  void _syncInlineDiaryControllers({
    required Diary? todayDiary,
    required List<DiaryAspect> aspects,
    required DiaryDraft? draft,
    required bool forceReset,
  }) {
    _suppressDraftListeners = true;

    final unfilled = todayDiary == null
        ? aspects
        : todayDiary.details
              .where((d) => (d.content?.trim() ?? '').isEmpty)
              .map((d) => d.aspect)
              .toList();
    final unfilledIds = unfilled.map((a) => a.aspectId).toSet();

    // Hapus controller aspek yang sudah terisi / tidak lagi aktif
    final toRemove = _diaryAspectControllers.keys
        .where((id) => !unfilledIds.contains(id))
        .toList();
    for (final id in toRemove) {
      _diaryAspectControllers.remove(id)?.dispose();
    }

    // Sinkronkan judul
    if (todayDiary != null) {
      _diaryTitleController.text = todayDiary.title;
    } else if (forceReset || _diaryTitleController.text.isEmpty) {
      _diaryTitleController.text = draft?.title ?? '';
    }

    // Sinkronkan controller untuk setiap aspek yang belum terisi
    for (final aspect in unfilled) {
      final existingCtrl = _diaryAspectControllers[aspect.aspectId];
      final draftText = draft?.aspectContents[aspect.aspectId] ?? '';
      if (existingCtrl == null) {
        final ctrl = TextEditingController(text: draftText);
        ctrl.addListener(_onInlineDiaryFieldChanged);
        _diaryAspectControllers[aspect.aspectId] = ctrl;
      } else if (forceReset) {
        existingCtrl.text = draftText;
      }
    }

    _draftedAspectIds
      ..clear()
      ..addAll(
        _diaryAspectControllers.entries
            .where((e) => e.value.text.trim().isNotEmpty)
            .map((e) => e.key),
      );

    _hasDiaryDraft =
        _draftedAspectIds.isNotEmpty ||
        (todayDiary == null && _diaryTitleController.text.trim().isNotEmpty);

    if (unfilled.isEmpty) {
      _homeDiaryAspectIndex = 0;
    } else if (_homeDiaryAspectIndex >= unfilled.length) {
      _homeDiaryAspectIndex = unfilled.length - 1;
    }

    _suppressDraftListeners = false;
  }

  Future<void> _handleDiaryPreviousAspect() async {
    if (_homeDiaryAspectIndex <= 0) return;
    await _persistHomeDiaryDraftNow();
    if (!mounted) return;
    setState(() => _homeDiaryAspectIndex -= 1);
  }

  Future<void> _handleDiaryNextAspect() async {
    final unfilled = _unfilledDiaryAspects;
    if (_homeDiaryAspectIndex >= unfilled.length - 1) return;
    await _persistHomeDiaryDraftNow();
    if (!mounted) return;
    setState(() => _homeDiaryAspectIndex += 1);
  }

  Future<void> _openFullDiaryTab() async {
    await _persistHomeDiaryDraftNow();
    if (!mounted) return;
    AppNavigator.toDiary(context);
  }

  Future<void> _handleSaveInlineDiary() async {
    FocusScope.of(context).unfocus();
    final userId = AppNavigator.currentUserId;
    if (userId.isEmpty) return;

    final unfilled = _unfilledDiaryAspects;
    if (unfilled.isEmpty) return;

    final minChars = DiaryService.minCharsPerAspect;
    final title = _todayDiary == null
        ? _diaryTitleController.text.trim()
        : _todayDiary!.title.trim();

    if (_todayDiary == null && title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('diary_galat_judul_kosong')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Guard minimal karakter per aspek yang mulai diisi
    int newlyFilledValidCount = 0;
    for (int i = 0; i < unfilled.length; i++) {
      final aspect = unfilled[i];
      final trimmed =
          _diaryAspectControllers[aspect.aspectId]?.text.trim() ?? '';
      if (trimmed.isEmpty) continue;
      if (trimmed.length < minChars) {
        if (_homeDiaryAspectIndex != i) {
          setState(() => _homeDiaryAspectIndex = i);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'diary_guard_galat_simpan',
                params: {'aspect': aspect.title, 'min': minChars},
              ),
            ),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
      newlyFilledValidCount += 1;
    }

    if (newlyFilledValidCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('diary_guard_kosong_simpan', params: {'min': minChars}),
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSavingDiary = true);
    try {
      int totalFilledAfterSave = newlyFilledValidCount;

      if (_todayDiary == null) {
        final contentMap = <String, String>{
          for (final aspect in _diaryAspects)
            aspect.aspectId:
                _diaryAspectControllers[aspect.aspectId]?.text.trim() ?? '',
        };
        await _diaryService.createDiary(
          userId: userId,
          title: title,
          aspects: _diaryAspects,
          aspectContents: contentMap,
        );
      } else {
        final existing = _todayDiary!;
        final now = AppClock.now();
        final updatedDetails = existing.details.map((detail) {
          final ctrl = _diaryAspectControllers[detail.aspectId];
          if (ctrl == null) return detail;
          final trimmed = ctrl.text.trim();
          if (trimmed.isEmpty) return detail;
          return detail.copyWith(
            content: trimmed,
            clearContent: false,
            updatedAt: now,
          );
        }).toList();

        totalFilledAfterSave = updatedDetails.where((d) => d.isFilled).length;
        await _diaryService.updateDiary(
          existing.copyWith(details: updatedDetails, updatedAt: now),
        );
      }

      await DiaryDraftStorage.clear(userId, AppClock.today());
      if (!mounted) return;
      setState(() {
        _isSavingDiary = false;
        _homeDiaryAspectIndex = 0;
      });
      await _refreshHomeData(forceResetDiaryDraft: true);

      if (!mounted) return;
      final snackKey =
          totalFilledAfterSave >= DiaryService.minAspectsForAiSummary
          ? 'diary_sukses_simpan'
          : 'diary_sukses_simpan_min_aspek';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(snackKey)),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSavingDiary = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  void _scheduleUnreadNotificationRefresh() {
    _notifDebounce?.cancel();
    _notifDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _refreshUnreadNotificationsOnly();
    });
  }

  Future<void> _refreshUnreadNotificationsOnly() async {
    final userId = AppNavigator.currentUserId;
    if (userId.isEmpty) return;
    try {
      final unread = await _notificationService.getUnreadNotifications(userId);
      if (!mounted) return;
      setState(() {
        _unreadNotifications = unread;
        if (unread.isEmpty) {
          _isNotificationOverlayOpen = false;
        }
      });
    } catch (e) {
      debugPrint('HomeScreen realtime notification refresh error: $e');
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  Future<void> _refreshHomeData({bool forceResetDiaryDraft = false}) async {
    final userId = AppNavigator.currentUserId;
    if (userId.isEmpty) {
      if (mounted) setState(() => _isLoadingHome = false);
      return;
    }

    try {
      final now = AppClock.now();
      _lastClockDay = DateTime(now.year, now.month, now.day);

      final (streak, checkedInToday, unread, profile, diaries, draft) = await (
        _moodService.getCurrentStreak(userId),
        _moodService.hasCheckedInToday(userId),
        _notificationService.getUnreadNotifications(userId),
        _profileService.getProfile(userId),
        _diaryService.getDiaries(userId),
        DiaryDraftStorage.load(userId, now),
      ).wait;

      MoodRecord? todayRecord;
      List<MoodDimension> dimensions = _moodDimensions;

      if (checkedInToday) {
        todayRecord = await _moodService.getRecordByDate(userId, now);
      } else if (dimensions.isEmpty) {
        dimensions = await _moodService.getFormDimensions();
      }

      final todayDiaries =
          diaries.where((d) => _isSameDay(d.createdAt, now)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final todayDiary = todayDiaries.firstOrNull;

      List<DiaryAspect> diaryAspects = todayDiary != null
          ? todayDiary.details.map((d) => d.aspect).toList()
          : _diaryAspects;
      if (diaryAspects.isEmpty) {
        diaryAspects = await _diaryService.getFormAspects();
      }

      AppNavigator.setActiveUser(
        userId: profile.id,
        fullname: profile.fullName,
        avatarAsset: profile.avatarAsset,
      );

      if (!mounted) return;
      _syncInlineDiaryControllers(
        todayDiary: todayDiary,
        aspects: diaryAspects,
        draft: draft,
        forceReset: forceResetDiaryDraft,
      );

      setState(() {
        _isLoadingHome = false;
        _streakDays = streak;
        _hasCheckedInToday = checkedInToday;
        _todayMoodRecord = todayRecord;
        _moodDimensions = dimensions;
        if (_moodStepIndex >= dimensions.length) {
          _moodStepIndex = 0;
        }
        _unreadNotifications = unread;
        if (unread.isEmpty) {
          _isNotificationOverlayOpen = false;
        }
        _avatarAsset = profile.avatarAsset;
        _todayDiary = todayDiary;
        _diaryAspects = diaryAspects;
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

    final currentDimension = _moodDimensions[_moodStepIndex];
    if (_moodScores[currentDimension.dimensionId] == null) return;

    final isLastStep = _moodStepIndex == _moodDimensions.length - 1;
    if (!isLastStep) {
      setState(() => _moodStepIndex += 1);
      return;
    }

    final hasUnanswered = _moodDimensions.any(
      (dim) => _moodScores[dim.dimensionId] == null,
    );
    if (hasUnanswered) return;

    setState(() => _isSavingMood = true);
    try {
      await _moodService.saveCheckIn(
        userId: AppNavigator.currentUserId,
        dimensions: _moodDimensions,
        scoresByDimensionId: Map<String, int>.from(_moodScores),
      );
      if (!mounted) return;
      setState(() {
        _isSavingMood = false;
        _moodStepIndex = 0;
        _moodScores.clear();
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
                currentUserAvatarAsset: _avatarAsset ?? '',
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

  Widget _buildSheetSkeleton() {
    Widget bar({double? width, double height = 14, double radius = 8}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.forestGreen.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              bar(width: 34, height: 34, radius: 17),
              const SizedBox(width: 12),
              bar(width: 180, height: 18),
            ],
          ),
          const SizedBox(height: 18),
          bar(width: 220, height: 16),
          const SizedBox(height: 10),
          bar(width: double.infinity, height: 13),
          const SizedBox(height: 6),
          bar(width: 240, height: 13),
          const SizedBox(height: 18),
          bar(width: double.infinity, height: 46, radius: 23),
          const SizedBox(height: 28),
          Divider(
            height: 1,
            color: AppColors.forestGreen.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 20),
          bar(width: double.infinity, height: 68, radius: 18),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final showInlineMoodForm =
        !_isLoadingHome && !_hasCheckedInToday && _moodDimensions.isNotEmpty;

    final unfilledAspects = _unfilledDiaryAspects;
    final safeAspectIndex = unfilledAspects.isEmpty
        ? 0
        : _homeDiaryAspectIndex.clamp(0, unfilledAspects.length - 1);
    final currentAspectController = unfilledAspects.isEmpty
        ? null
        : _diaryAspectControllers[unfilledAspects[safeAspectIndex].aspectId];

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
            onTap: (index) async {
              if (index != 0) {
                await _persistHomeDiaryDraftNow();
              }
              if (!context.mounted) return;
              AppNavigator.onBottomNavTapped(
                context,
                currentIndex: 0,
                targetIndex: index,
              );
            },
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
                    isAvatarLoading: _isLoadingHome,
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
                            return RefreshIndicator(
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
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 280,
                                          ),
                                          child: _isLoadingHome
                                              ? const SizedBox(
                                                  key: ValueKey(
                                                    'home_mood_hero_loading',
                                                  ),
                                                  height: 168,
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
                                                  todayRecord: _todayMoodRecord,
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
                                                        Icons.cloud_off_rounded,
                                                        color:
                                                            AppColors.softMint,
                                                        size: 32,
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        context.tr(
                                                          'home_mood_data_kosong',
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: Theme.of(context)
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
                                                          side:
                                                              const BorderSide(
                                                                color: AppColors
                                                                    .sageGreen,
                                                              ),
                                                        ),
                                                        icon: const Icon(
                                                          Icons.refresh_rounded,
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
                                            child: _isLoadingHome
                                                ? _buildSheetSkeleton()
                                                : Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      if (showInlineMoodForm)
                                                        HomeMoodCheckInPanel(
                                                          dimensions:
                                                              _moodDimensions,
                                                          currentStepIndex:
                                                              _moodStepIndex,
                                                          scoresByDimensionId:
                                                              _moodScores,
                                                          isSaving:
                                                              _isSavingMood,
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
                                                        analysis:
                                                            _diaryAnalysis,
                                                        todayDiary: _todayDiary,
                                                        allAspects:
                                                            _diaryAspects,
                                                        currentAspectIndex:
                                                            safeAspectIndex,
                                                        titleController:
                                                            _diaryTitleController,
                                                        currentAspectController:
                                                            currentAspectController,
                                                        draftedAspectIds:
                                                            _draftedAspectIds,
                                                        hasDraft:
                                                            _hasDiaryDraft,
                                                        isSavingDiary:
                                                            _isSavingDiary,
                                                        onPreviousAspect:
                                                            _handleDiaryPreviousAspect,
                                                        onNextAspect:
                                                            _handleDiaryNextAspect,
                                                        onSaveDiary:
                                                            _handleSaveInlineDiary,
                                                        onOpenFullDiary:
                                                            _openFullDiaryTab,
                                                      ),

                                                      // HomeCounselingStrip(
                                                      //   onTap: () =>
                                                      //       AppNavigator.toBookSession(
                                                      //         context,
                                                      //       ),
                                                      // ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ],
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
