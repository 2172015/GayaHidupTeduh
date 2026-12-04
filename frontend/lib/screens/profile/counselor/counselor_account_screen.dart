/// Halaman profil akun konselor bergaya seragam dengan [ProfileScreen] klien,
/// menggunakan [UserProfile] + [CounselorDetail] dari [ProfileService].
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/mood/mood_record.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/card_tile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../about_teduh_screen.dart';
import '../change_password_screen.dart';
import '../edit_profile_screen.dart';
import '../widgets/avatar_preset_selector.dart';
import '../widgets/profile_menu_card.dart';
import 'counselor_settings_screen.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';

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

class CounselorAccountScreen extends StatefulWidget {
  final String counselorId;
  final ProfileService? profileService;

  const CounselorAccountScreen({
    super.key,
    this.counselorId = 'c2',
    this.profileService,
  });

  @override
  State<CounselorAccountScreen> createState() => _CounselorAccountScreenState();
}

class _CounselorAccountScreenState extends State<CounselorAccountScreen> {
  static const double _sheetTopRadius = 28.0;
  static const double _initialHeroHeight = 168.0;
  static const double _headerBarHeight = 64.0;
  static const double _avatarSize = 104.0;

  late final ProfileService _profileService;
  final ScrollController _scrollController = ScrollController();

  UserProfile? _profile;
  double _scrollOffset = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _profileService = widget.profileService ?? MockProfileService();
    _scrollController.addListener(_onScroll);
    _loadProfile();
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

  Future<void> _loadProfile({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() => _isLoading = true);
    }
    final loaded = await _profileService.getProfile(widget.counselorId);
    if (!mounted) return;
    AppNavigator.setActiveCounselor(
      counselorId: loaded.id,
      fullname: loaded.fullName,
    );
    setState(() {
      _profile = loaded;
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
      await _loadProfile(showFullLoader: false);
    }
  }

  Future<void> _showReviewsSheet() async {
    final detail = _profile?.counselorDetail;
    if (detail == null) return;
    final reviews = detail.reviews;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final textTheme = Theme.of(sheetCtx).textTheme;
        return SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (_, scrollCtrl) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ulasan Klien', style: textTheme.titleLarge),
                        Pill(
                          icon: Icons.star_rounded,
                          label: '${detail.rating} (${detail.reviewCount})',
                          backgroundColor: AppColors.softMint,
                          foregroundColor: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Masukan dari klien yang telah menyelesaikan sesi bersamamu.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: reviews.isEmpty
                          ? Center(
                              child: Text(
                                'Belum ada ulasan dari klien.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.mutedText,
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollCtrl,
                              itemCount: reviews.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, idx) {
                                final review = reviews[idx];
                                return DefaultCard(
                                  backgroundColor: AppColors.pureWhite,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              review.reviewerName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.forestGreen,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            MoodRecord.formatIndoDate(
                                              review.createdAt,
                                            ),
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  color: AppColors.mutedText,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: List.generate(5, (starIdx) {
                                          final filled =
                                              starIdx < review.rating;
                                          return Icon(
                                            filled
                                                ? Icons.star_rounded
                                                : Icons.star_border_rounded,
                                            size: 16,
                                            color: filled
                                                ? const Color(0xFFD99B26)
                                                : AppColors.mutedText
                                                      .withValues(alpha: 0.4),
                                          );
                                        }),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        review.comment,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppColors.bodyText,
                                          height: 1.45,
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
            },
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Keluar dari Akun Konselor?',
      message: 'Kamu akan keluar dari portal konselor Gaya Hidup Teduh.',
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
    final avatarTopInScroll =
        sheetTopInScroll - (_avatarSize / 2) - (_scrollOffset * 0.55);

    // Avatar langsung memudar sebelum teks di bawahnya menyentuh batas bawah avatar
    final avatarFadeProgress = (_scrollOffset / 36.0).clamp(0.0, 1.0);
    final avatarOpacity = (1.0 - avatarFadeProgress).clamp(0.0, 1.0);
    final avatarScale = 1.0 - (0.14 * avatarFadeProgress);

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
        bottomNavigationBar: CounselorBottomNav(
          currentIndex: 3,
          onTap: (index) => AppNavigator.onCounselorBottomNavTapped(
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
                  final profile = _profile!;
                  final detail = profile.counselorDetail;
                  final availableViewportHeight =
                      (constraints.maxHeight - pinnedHeaderHeight).clamp(
                        0.0,
                        double.infinity,
                      );

                  return ColoredBox(
                    color: AppColors.warmIvory,
                    child: Stack(
                      children: [
                        // 1. Hero/Header di Lapisan Belakang (Tinggi terkunci sama dengan tab lain)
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
                                  top: topInset + 10,
                                  left: 24,
                                  right: 24,
                                  height: 44,
                                  child: IgnorePointer(
                                    ignoring: headerTitleOpacity < 0.2,
                                    child: Opacity(
                                      opacity: headerTitleOpacity,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Profil Konselor',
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
                                    _loadProfile(showFullLoader: false),
                                child: CustomScrollView(
                                  controller: _scrollController,
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: ClampingScrollPhysics(),
                                  ),
                                  slivers: [
                                    SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: availableViewportHeight,
                                        ),
                                        child: IntrinsicHeight(
                                          child: Container(
                                            width: double.infinity,
                                            color: AppColors.warmIvory,
                                            padding: const EdgeInsets.only(
                                              top: (_avatarSize / 2) + 12,
                                              bottom: 24,
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                // Konten Utama (Otomatis expand di atas tombol Keluar)
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.fromLTRB(
                                                            24,
                                                            4,
                                                            24,
                                                            20,
                                                          ),
                                                      child: Column(
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  profile
                                                                      .fullName,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style: textTheme
                                                                      .headlineMedium,
                                                                ),
                                                              ),
                                                              if (profile
                                                                  .isVerifiedCounselor) ...[
                                                                const SizedBox(
                                                                  width: 6,
                                                                ),
                                                                const Icon(
                                                                  Icons
                                                                      .verified_rounded,
                                                                  size: 22,
                                                                  color: Color(
                                                                    0xFF1D9BF0,
                                                                  ),
                                                                ),
                                                              ],
                                                            ],
                                                          ),
                                                          if (detail !=
                                                              null) ...[
                                                            const SizedBox(
                                                              height: 4,
                                                            ),
                                                            Text(
                                                              '${detail.professionTitle} • ${detail.specialty}',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                    color: AppColors
                                                                        .mutedText,
                                                                  ),
                                                            ),
                                                          ],
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Wrap(
                                                            alignment:
                                                                WrapAlignment
                                                                    .center,
                                                            spacing: 8,
                                                            runSpacing: 6,
                                                            children: [
                                                              Pill(
                                                                label:
                                                                    '@${profile.username}',
                                                                backgroundColor:
                                                                    AppColors
                                                                        .softMint,
                                                                foregroundColor:
                                                                    AppColors
                                                                        .forestGreen,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontSize: 12,
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          4,
                                                                    ),
                                                              ),
                                                              Pill(
                                                                icon: Icons
                                                                    .mail_outline_rounded,
                                                                label: profile
                                                                    .email,
                                                                backgroundColor:
                                                                    AppColors
                                                                        .pureWhite,
                                                                foregroundColor:
                                                                    AppColors
                                                                        .mutedText,
                                                                borderColor: AppColors
                                                                    .forestGreen
                                                                    .withValues(
                                                                      alpha:
                                                                          0.2,
                                                                    ),
                                                                fontSize: 12,
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          4,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          if (detail != null &&
                                                              detail.bio
                                                                  .trim()
                                                                  .isNotEmpty) ...[
                                                            const SizedBox(
                                                              height: 12,
                                                            ),
                                                            Text(
                                                              detail.bio,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                    color: AppColors
                                                                        .bodyText,
                                                                    height:
                                                                        1.45,
                                                                  ),
                                                            ),
                                                          ],
                                                          const SizedBox(
                                                            height: 16,
                                                          ),
                                                          OutlinedButton.icon(
                                                            onPressed:
                                                                _openEditProfile,
                                                            style: OutlinedButton.styleFrom(
                                                              backgroundColor:
                                                                  AppColors
                                                                      .pureWhite,
                                                              foregroundColor:
                                                                  AppColors
                                                                      .forestGreen,
                                                              minimumSize:
                                                                  const Size(
                                                                    180,
                                                                    42,
                                                                  ),
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        24,
                                                                  ),
                                                              side: const BorderSide(
                                                                color: AppColors
                                                                    .forestGreen,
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
                                                              Icons
                                                                  .edit_outlined,
                                                              size: 17,
                                                            ),
                                                            label: const Text(
                                                              'Ubah Profil',
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    Divider(
                                                      height: 1,
                                                      color: AppColors
                                                          .forestGreen
                                                          .withValues(
                                                            alpha: 0.14,
                                                          ),
                                                    ),

                                                    if (detail != null)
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
                                                              AppColors
                                                                  .pureWhite,
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 18,
                                                                vertical: 16,
                                                              ),
                                                          onTap:
                                                              _showReviewsSheet,
                                                          child: CardTile(
                                                            leading: Container(
                                                              width: 48,
                                                              height: 48,
                                                              decoration: BoxDecoration(
                                                                color: AppColors
                                                                    .sand
                                                                    .withValues(
                                                                      alpha:
                                                                          0.45,
                                                                    ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      14,
                                                                    ),
                                                              ),
                                                              child: const Icon(
                                                                Icons
                                                                    .star_rounded,
                                                                color: Color(
                                                                  0xFF9C7A3C,
                                                                ),
                                                                size: 28,
                                                              ),
                                                            ),
                                                            title:
                                                                'Ulasan Klien',
                                                            subtitle:
                                                                'Rating ${detail.rating} • ${detail.reviewCount} ulasan',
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
                                                          title:
                                                              'Ubah Kata Sandi',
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
                                                                          profile
                                                                              .id,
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
                                                                builder: (_) => CounselorSettingsScreen(
                                                                  counselorId:
                                                                      profile
                                                                          .id,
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
                                                  ],
                                                ),

                                                // Tombol Keluar (Selalu stay di paling bawah)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        24,
                                                        24,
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
                                      avatarAsset: profile.avatarAsset,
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
