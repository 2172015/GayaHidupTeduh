/// Halaman utama profil pengguna dengan hero section yang menyusut ke ukuran header,
/// lengkungan sheet warm ivory yang bertahan di bawah header (curved-out),
/// serta animasi fade-out avatar saat di-scroll.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/profile_service.dart';
import '../../../services/voucher_service.dart';
import '../../../widgets/cards/card_tile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_surface_sheet.dart';
import '../about_teduh_screen.dart';
import '../change_password_screen.dart';
import '../edit_profile_screen.dart';
import 'settings_screen.dart';
import 'voucher_list_screen.dart';
import '../widgets/avatar_preset_selector.dart';
import 'widgets/profile_header_card.dart';
import '../widgets/profile_menu_card.dart';
import 'widgets/wellness_journey_card.dart';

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

/// Layar tab keempat yang menampilkan profil terpusat, perjalanan teduh,
/// voucher tersedia, serta menu pengaturan akun.
class ProfileScreen extends StatefulWidget {
  final String userId;
  final ProfileService? profileService;
  final VoucherService? voucherService;
  final MoodService? moodService;
  final DiaryService? diaryService;
  final CounselingService? counselingService;

  const ProfileScreen({
    super.key,
    this.userId = '278392',
    this.profileService,
    this.voucherService,
    this.moodService,
    this.diaryService,
    this.counselingService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const double _sheetTopRadius = 28.0;
  static const double _initialHeroHeight = 168.0;
  static const double _headerBarHeight = 56.0;
  static const double _avatarSize = 104.0;

  late final ProfileService _profileService;
  late final VoucherService _voucherService;
  late final MoodService _moodService;
  late final DiaryService _diaryService;
  late final CounselingService _counselingService;
  final ScrollController _scrollController = ScrollController();

  UserProfile? _profile;
  int _streakDays = 0;
  int _diaryCount = 0;
  int _checkInCount = 0;
  int _completedSessionsCount = 0;
  int _availableVoucherCount = 0;
  double _scrollOffset = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _profileService = widget.profileService ?? MockProfileService();
    _voucherService = widget.voucherService ?? MockVoucherService();
    _moodService = widget.moodService ?? MockMoodService();
    _diaryService = widget.diaryService ?? MockDiaryService();
    _counselingService = widget.counselingService ?? MockCounselingService();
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

    final profile = await _profileService.getProfile(widget.userId);
    final streak = await _moodService.getCurrentStreak(widget.userId);
    final moodHistory = await _moodService.getHistory(widget.userId);
    final diaries = await _diaryService.getDiaries(widget.userId);
    final bookings = await _counselingService.getUserBookings(widget.userId);
    final vouchers = await _voucherService.getUserVouchers(widget.userId);

    if (!mounted) return;
    AppNavigator.setActiveUser(userId: profile.id, fullname: profile.fullName);

    setState(() {
      _profile = profile;
      _streakDays = streak;
      _checkInCount = moodHistory.length;
      _diaryCount = diaries.length;
      _completedSessionsCount = bookings
          .where((b) => b.status == CounselingSessionStatus.completed)
          .length;
      _availableVoucherCount = vouchers.where((v) => v.isAvailable).length;
      _isLoading = false;
    });
  }

  Future<void> _changeProfilePhoto() async {
    if (_profile == null) return;
    await showAvatarPhotoSourceSheet(
      context,
      onPhotoSelected: (newAsset) async {
        final updated = await _profileService.updateProfile(
          _profile!.copyWith(avatarAsset: newAsset),
        );
        if (!mounted) return;
        setState(() => _profile = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diperbarui.'),
            backgroundColor: AppColors.forestGreen,
          ),
        );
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

  Future<void> _openVouchers() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VoucherListScreen(
          userId: widget.userId,
          voucherService: _voucherService,
        ),
      ),
    );
    await _loadProfileData(showFullLoader: false);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Keluar dari Akun?',
      message: 'Kamu akan keluar dari sesi Gaya Hidup Teduh saat ini dan perlu masuk kembali.',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      AppNavigator.toLogin(context);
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
        body: _isLoading || _profile == null
            ? const ColoredBox(
                color: AppColors.warmIvory,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.forestGreen,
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
                        // 1. Hero/Header di Lapisan Belakang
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
                                          'Profil',
                                          style: textTheme.titleLarge?.copyWith(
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

                        // 2. Curved Viewport untuk Sheet Warm Ivory
                        Positioned(
                          top: currentHeroHeight,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(_sheetTopRadius),
                            ),
                            child: ScrollConfiguration(
                              behavior: const _NoStretchScrollBehavior(),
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
                                          backgroundColor: AppColors.warmIvory,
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
                                                    checkInCount: _checkInCount,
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
                                                    onTap: _openVouchers,
                                                    child: CardTile(
                                                      leading: Container(
                                                        width: 48,
                                                        height: 48,
                                                        decoration: BoxDecoration(
                                                          color: AppColors.sand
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
                                                      title: 'Voucher Saya',
                                                      subtitle:
                                                          '$_availableVoucherCount voucher tersedia',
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
                                                      title: 'Ubah Kata Sandi',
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
                                                                  userId: widget
                                                                      .userId,
                                                                  profileService:
                                                                      _profileService,
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    ProfileMenuItemData(
                                                      title: 'Pengaturan',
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
                                                                  userId: widget
                                                                      .userId,
                                                                  profileService:
                                                                      _profileService,
                                                                ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    ProfileMenuItemData(
                                                      title: 'Tentang Gaya Hidup Teduh',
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
                                                      onPressed: _confirmLogout,
                                                      style: OutlinedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors.errorRed
                                                                .withValues(
                                                                  alpha: 0.10,
                                                                ),
                                                        foregroundColor:
                                                            AppColors.errorRed,
                                                        side: const BorderSide(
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
                                                      label: const Text(
                                                        'Keluar',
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
                        ),

                        // 3. Avatar Terpusat di Lapisan Atas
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
                                      borderWidth: 4,
                                      badge: const AvatarCameraBadge(size: 32),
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
    );
  }
}
