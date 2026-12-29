/// Halaman utama profil pengguna dengan hero section yang menyusut ke ukuran header,
/// lengkungan sheet warm ivory yang bertahan di bawah header (curved-out),
/// serta animasi fade-out avatar saat di-scroll.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/achievement_service.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/profile_service.dart';
import '../../../services/voucher_service.dart';
import '../../../widgets/cards/card_tile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import '../about_teduh_screen.dart';
import '../change_password_screen.dart';
import '../edit_profile_screen.dart';
import '../widgets/avatar_preset_selector.dart';
import '../widgets/profile_menu_card.dart';
import 'achievement_list_screen.dart';
import 'settings_screen.dart';
import 'voucher_list_screen.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/wellness_journey_card.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final ProfileService? profileService;
  final VoucherService? voucherService;
  final MoodService? moodService;
  final DiaryService? diaryService;
  final CounselingService? counselingService;
  final AchievementService? achievementService;

  const ProfileScreen({
    super.key,
    this.userId = '278392',
    this.profileService,
    this.voucherService,
    this.moodService,
    this.diaryService,
    this.counselingService,
    this.achievementService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const double _sheetTopRadius = 28.0;
  static const double _initialHeroHeight = 140.0; //168.00
  static const double _headerBarHeight = 56.0;
  static const double _avatarSize = 110.0; //104.0

  late final ProfileService _profileService;
  late final VoucherService _voucherService;
  late final MoodService _moodService;
  late final DiaryService _diaryService;
  late final CounselingService _counselingService;
  late final AchievementService _achievementService;
  final ScrollController _scrollController = ScrollController();

  UserProfile? _profile;
  int _streakDays = 0;
  int _diaryCount = 0;
  int _checkInCount = 0;
  int _completedSessionsCount = 0;
  int _availableVoucherCount = 0;
  int _unlockedAchievementCount = 0;
  int _totalAchievementCount = 0;
  double _scrollOffset = 0.0;
  bool _isLoading = true;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _voucherService = widget.voucherService ?? SupabaseVoucherService();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();
    _achievementService =
        widget.achievementService ?? SupabaseAchievementService();
    _scrollController.addListener(_onScroll);
    _loadProfileData();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nextOffset = _scrollController.offset.clamp(0.0, double.infinity);
    if ((nextOffset - _scrollOffset).abs() > 0.5) {
      setState(() => _scrollOffset = nextOffset);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() => _isLoading = true);
    }

    try {
      final profile = await _profileService.getProfile(widget.userId);
      final (
        streak,
        moodHistory,
        diaries,
        bookings,
        vouchers,
        achievements,
      ) = await (
        _moodService.getCurrentStreak(profile.id),
        _moodService.getHistory(profile.id),
        _diaryService.getDiaries(profile.id),
        _counselingService.getUserBookings(profile.id),
        _voucherService.getUserVouchers(profile.id),
        _achievementService.getUserAchievements(profile.id),
      ).wait;

      if (!mounted) return;
      AppNavigator.setActiveUser(
        userId: profile.id,
        fullname: profile.fullName,
        avatarAsset: profile.avatarAsset,
      );

      setState(() {
        _profile = profile;
        _streakDays = streak;
        _checkInCount = moodHistory.length;
        _diaryCount = diaries.length;
        _completedSessionsCount = bookings
            .where((b) => b.status == CounselingSessionStatus.completed)
            .length;
        _availableVoucherCount = vouchers.where((v) => v.isAvailable).length;
        _unlockedAchievementCount = achievements
            .where((a) => a.isUnlocked)
            .length;
        _totalAchievementCount = achievements.length;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('ProfileScreen load error: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changeProfilePhoto() async {
    if (_profile == null) return;
    await showAvatarPhotoSourceSheet(
      context,
      onPhotoPicked: (picked) async {
        if (!mounted) return;
        setState(() => _isUploadingAvatar = true);
        try {
          final uploadedUrl = await _profileService.uploadAvatar(
            userId: _profile!.id,
            bytes: picked.bytes,
            fileExt: picked.fileExt,
          );
          final updated = await _profileService.updateProfile(
            _profile!.copyWith(avatarAsset: uploadedUrl),
          );
          AppNavigator.setActiveUser(
            userId: updated.id,
            fullname: updated.fullName,
            avatarAsset: updated.avatarAsset,
          );
          if (!mounted) return;
          setState(() {
            _profile = updated;
            _isUploadingAvatar = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('profil_foto_sukses')),
              backgroundColor: AppColors.forestGreen,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          setState(() => _isUploadingAvatar = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      },
    );
  }

  Future<void> _openEditProfile() async {
    if (_profile == null) return;
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute<UserProfile>(
        builder: (_) => EditProfileScreen(
          profile: _profile!,
          profileService: _profileService,
        ),
      ),
    );
    if (updated != null) {
      await _loadProfileData(showFullLoader: false);
    }
  }

  Future<void> _openAchievements() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AchievementListScreen(
          userId: _profile?.id ?? widget.userId,
          initialStreakDays: _streakDays,
          initialDiaryCount: _diaryCount,
          achievementService: _achievementService,
          moodService: _moodService,
          diaryService: _diaryService,
        ),
      ),
    );
    await _loadProfileData(showFullLoader: false);
  }

  Future<void> _openVouchers() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VoucherListScreen(
          userId: _profile?.id ?? widget.userId,
          voucherService: _voucherService,
        ),
      ),
    );
    await _loadProfileData(showFullLoader: false);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('profil_keluar_judul'),
      message: context.tr('profil_keluar_pesan'),
      confirmLabel: context.tr('profil_tombol_keluar'),
      isDestructive: true,
    );
    if (confirmed && mounted) {
      AppNavigator.logout(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;

    final pinnedHeaderHeight = topInset + _headerBarHeight;
    final maxHeroHeight = topInset + _initialHeroHeight;
    final collapseTravel = (maxHeroHeight - pinnedHeaderHeight).clamp(
      1.0,
      double.infinity,
    );

    final currentHeroHeight = (maxHeroHeight - _scrollOffset).clamp(
      pinnedHeaderHeight,
      maxHeroHeight,
    );
    final lockProgress =
        (1.0 - ((currentHeroHeight - pinnedHeaderHeight) / collapseTravel))
            .clamp(0.0, 1.0);

    final sheetTopInScroll = maxHeroHeight - _scrollOffset;
    final avatarTopInScroll = sheetTopInScroll - (_avatarSize / 2);

    final avatarFadeProgress = (_scrollOffset / (collapseTravel * 0.65)).clamp(
      0.0,
      1.0,
    );
    final avatarOpacity = (1.0 - avatarFadeProgress).clamp(0.0, 1.0);
    final avatarScale = 1.0 - (0.12 * avatarFadeProgress);

    final headerTitleOpacity = ((lockProgress - 0.5) / 0.5).clamp(0.0, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: TeduhLoadingOverlay(
        isLoading: _isUploadingAvatar,
        message: context.tr('avatar_mengunggah'),
        child: TeduhScaffold(
          backgroundColor: AppColors.warmIvory,
          useGradient: false,
          safeAreaTop: false,
          bottomNavigationBar: TeduhBottomNav(
            currentIndex: 3,
            onTap: (index) => AppNavigator.onBottomNavTapped(
              context,
              currentIndex: 3,
              targetIndex: index,
            ),
          ),
          body: _isLoading
              ? const ColoredBox(
                  color: AppColors.warmIvory,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.forestGreen,
                    ),
                  ),
                )
              : _profile == null
              ? ColoredBox(
                  color: AppColors.warmIvory,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_off_outlined,
                            size: 42,
                            color: AppColors.forestGreen,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.tr('profil_gagal_muat'),
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _loadProfileData,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(context.tr('umum_muat_ulang')),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final availableViewportHeight =
                        (constraints.maxHeight - pinnedHeaderHeight).clamp(
                          0.0,
                          double.infinity,
                        );

                    return ColoredBox(
                      color: AppColors.warmIvory,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: currentHeroHeight + _sheetTopRadius,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/images/background/tree_bg2.jpg',
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  errorBuilder: (_, _, _) => const ColoredBox(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const [0.0, 0.55, 1.0],
                                      colors: [
                                        AppColors.forestGreen.withValues(
                                          alpha: 0.72,
                                        ),
                                        AppColors.forestGreen.withValues(
                                          alpha: 0.45,
                                        ),
                                        AppColors.forestGreen.withValues(
                                          alpha: 0.35 + (0.45 * lockProgress),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (headerTitleOpacity > 0.02)
                                  Positioned(
                                    top: topInset,
                                    left: 24,
                                    right: 24,
                                    height: _headerBarHeight,
                                    child: IgnorePointer(
                                      ignoring: headerTitleOpacity < 0.2,
                                      child: Opacity(
                                        opacity: headerTitleOpacity,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            context.tr('profil_judul'),
                                            style: textTheme.titleLarge
                                                ?.copyWith(
                                                  color: AppColors.pureWhite,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          Positioned(
                            top: currentHeroHeight,
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(_sheetTopRadius),
                              ),
                              child: RefreshIndicator(
                                color: AppColors.forestGreen,
                                backgroundColor: AppColors.warmIvory,
                                displacement: 18,
                                onRefresh: () =>
                                    _loadProfileData(showFullLoader: false),
                                child: CustomScrollView(
                                  controller: _scrollController,
                                  physics: const ClampingScrollPhysics(),
                                  slivers: [
                                    SliverToBoxAdapter(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: availableViewportHeight,
                                        ),
                                        child: DefaultSurfaceSheet(
                                          backgroundColor:
                                              AppColors.warmIvory,
                                          topRadius: _sheetTopRadius,
                                          padding: const EdgeInsets.only(
                                            top: (_avatarSize / 2) + 12,
                                            bottom: 24,
                                          ),
                                          includeBottomSafeArea: false,
                                          showTopBorder: false,
                                          showTopShadow: false,
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: ProfileHeaderCard(
                                                    profile: _profile!,
                                                    onEditPressed:
                                                        _openEditProfile,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: WellnessJourneyCard(
                                                    streakDays: _streakDays,
                                                    diaryCount: _diaryCount,
                                                    checkInCount:
                                                        _checkInCount,
                                                    completedSessionsCount:
                                                        _completedSessionsCount,
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        20,
                                                        24,
                                                        0,
                                                      ),
                                                  child: DefaultCard(
                                                    backgroundColor:
                                                        AppColors.pureWhite,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 18,
                                                          vertical: 16,
                                                        ),
                                                    onTap: _openAchievements,
                                                    child: CardTile(
                                                      leading: Container(
                                                        width: 48,
                                                        height: 48,
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .softMint
                                                              .withValues(
                                                                alpha: 0.75,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                14,
                                                              ),
                                                        ),
                                                        child: const Icon(
                                                          Icons
                                                              .emoji_events_rounded,
                                                          color: AppColors
                                                              .forestGreen,
                                                          size: 26,
                                                        ),
                                                      ),
                                                      title: context.tr(
                                                        'profil_pencapaian_judul',
                                                      ),
                                                      subtitle: context.tr(
                                                        'profil_pencapaian_ringkas',
                                                        params: {
                                                          'unlocked':
                                                              _unlockedAchievementCount,
                                                          'total':
                                                              _totalAchievementCount,
                                                        },
                                                      ),
                                                      trailing: const Icon(
                                                        Icons
                                                            .chevron_right_rounded,
                                                        size: 22,
                                                        color: AppColors
                                                            .forestGreen,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        12,
                                                        24,
                                                        0,
                                                      ),
                                                  child: DefaultCard(
                                                    backgroundColor:
                                                        AppColors.pureWhite,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 18,
                                                          vertical: 16,
                                                        ),
                                                    onTap: _openVouchers,
                                                    child: CardTile(
                                                      leading: Container(
                                                        width: 48,
                                                        height: 48,
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .sand
                                                              .withValues(
                                                                alpha: 0.45,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                14,
                                                              ),
                                                        ),
                                                        child: const Icon(
                                                          Icons
                                                              .confirmation_number_rounded,
                                                          color: Color(
                                                            0xFF9C7A3C,
                                                          ),
                                                          size: 26,
                                                        ),
                                                      ),
                                                      title: context.tr(
                                                        'profil_voucher_judul',
                                                      ),
                                                      subtitle: context.tr(
                                                        'profil_voucher_tersedia',
                                                        params: {
                                                          'count':
                                                              _availableVoucherCount,
                                                        },
                                                      ),
                                                      trailing: const Icon(
                                                        Icons
                                                            .chevron_right_rounded,
                                                        size: 22,
                                                        color: AppColors
                                                            .forestGreen,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                ProfileMenuCard(
                                                  margin:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        16,
                                                        24,
                                                        0,
                                                      ),
                                                  items: [
                                                    ProfileMenuItemData(
                                                      title: context.tr(
                                                        'profil_menu_ubah_sandi',
                                                      ),
                                                      icon: Icons
                                                          .lock_outline_rounded,
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute<
                                                            void
                                                          >(
                                                            builder: (_) =>
                                                                ChangePasswordScreen(
                                                                  userId:
                                                                      _profile!
                                                                          .id,
                                                                  profileService:
                                                                      _profileService,
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    ProfileMenuItemData(
                                                      title: context.tr(
                                                        'profil_menu_pengaturan',
                                                      ),
                                                      icon: Icons
                                                          .settings_outlined,
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute<
                                                            void
                                                          >(
                                                            builder: (_) =>
                                                                SettingsScreen(
                                                                  userId:
                                                                      _profile!
                                                                          .id,
                                                                  profileService:
                                                                      _profileService,
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    ProfileMenuItemData(
                                                      title: context.tr(
                                                        'profil_menu_tentang',
                                                      ),
                                                      icon: Icons
                                                          .info_outline_rounded,
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute<
                                                            void
                                                          >(
                                                            builder: (_) =>
                                                                const AboutTeduhScreen(),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ],
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        22,
                                                        24,
                                                        0,
                                                      ),
                                                  child: SizedBox(
                                                    width: double.infinity,
                                                    height: 48,
                                                    child: OutlinedButton.icon(
                                                      onPressed:
                                                          _confirmLogout,
                                                      style: OutlinedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors.errorRed
                                                                .withValues(
                                                                  alpha: 0.10,
                                                                ),
                                                        foregroundColor:
                                                            AppColors
                                                                .errorRed,
                                                        side:
                                                            const BorderSide(
                                                              color: AppColors
                                                                  .errorRed,
                                                              width: 1.4,
                                                            ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                        ),
                                                      ),
                                                      icon: const Icon(
                                                        Icons.logout_rounded,
                                                        size: 19,
                                                      ),
                                                      label: Text(
                                                        context.tr(
                                                          'profil_tombol_keluar',
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          if (avatarOpacity > 0.01)
                            Positioned(
                              top: avatarTopInScroll,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: IgnorePointer(
                                  ignoring: avatarOpacity < 0.2,
                                  child: Opacity(
                                    opacity: avatarOpacity,
                                    child: Transform.scale(
                                      scale: avatarScale,
                                      child: ProfileAvatar(
                                        avatarAsset: _profile!.avatarAsset,
                                        size: _avatarSize,
                                        borderColor: AppColors.warmIvory,
                                        borderWidth: 2.2,
                                        badge: const AvatarCameraBadge(
                                          size: 32,
                                        ),
                                        onTap: _changeProfilePhoto,
                                      ),
                                    ),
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
    );
  }
}
