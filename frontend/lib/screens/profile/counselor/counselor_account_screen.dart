/// Halaman profil akun konselor bergaya seragam dengan [ProfileScreen] klien,
/// menggunakan [UserProfile] + [CounselorDetail] dari [ProfileService].
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counselor_review.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/card_tile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import '../about_teduh_screen.dart';
import '../change_password_screen.dart';
import '../edit_profile_screen.dart';
import '../widgets/avatar_preset_selector.dart';
import '../widgets/profile_menu_card.dart';
import 'counselor_settings_screen.dart';
import 'widgets/counselor_account_hero_backdrop.dart';
import 'widgets/counselor_identity_section.dart';
import 'widgets/counselor_reviews_sheet.dart';

class CounselorAccountScreen extends StatefulWidget {
  final String counselorId;
  final ProfileService? profileService;

  const CounselorAccountScreen({
    super.key,
    this.counselorId = '',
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
  List<CounselorReview> _reviews = [];
  double _averageRating = 0.0;
  int _reviewCount = 0;
  double _scrollOffset = 0.0;
  bool _isLoading = true;
  bool _hasError = false;

  String get _effectiveCounselorId {
    final authId = SupabaseConfig.client.auth.currentUser?.id;
    if (authId != null && authId.isNotEmpty) return authId;
    return widget.counselorId.trim();
  }

  @override
  void initState() {
    super.initState();
    _profileService = widget.profileService ?? SupabaseProfileService();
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

  Future<({double rating, int reviewCount, List<CounselorReview> reviews})>
  _fetchRatingsAndReviews(String counselorId) async {
    final client = SupabaseConfig.client;
    final (ratingRow, reviewRows) = await (
      client
          .from('counselor_ratings_view')
          .select('average_rating, total_reviews')
          .eq('counselor_user_data_id', counselorId)
          .maybeSingle(),
      client
          .from('counseling_sessions')
          .select(
            'id, user_rating, user_review, updated_at, '
            'client:user_data!counseling_sessions_client_user_data_id_fkey(full_name)',
          )
          .eq('counselor_user_data_id', counselorId)
          .eq('status', 'completed')
          .not('user_rating', 'is', null)
          .order('updated_at', ascending: false),
    ).wait;

    final parsedReviews = <CounselorReview>[];
    for (final raw in (reviewRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final clientMap = raw['client'] is Map<String, dynamic>
          ? raw['client'] as Map<String, dynamic>
          : null;
      final comment = raw['user_review']?.toString().trim() ?? '';
      if (comment.isEmpty) continue;

      parsedReviews.add(
        CounselorReview(
          id: raw['id']?.toString() ?? '',
          reviewerName:
              clientMap?['full_name']?.toString() ??
              AppI18n.t('konselor_klien_label'),
          rating: (raw['user_rating'] as num?)?.toInt() ?? 5,
          comment: comment,
          createdAt:
              DateTime.tryParse(raw['updated_at']?.toString() ?? '')
                  ?.toLocal() ??
              DateTime.now(),
        ),
      );
    }

    final avg = (ratingRow?['average_rating'] as num?)?.toDouble() ?? 0.0;
    final total =
        (ratingRow?['total_reviews'] as num?)?.toInt() ?? parsedReviews.length;
    return (rating: avg, reviewCount: total, reviews: parsedReviews);
  }

  Future<void> _loadProfile({bool showFullLoader = true}) async {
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

      final loaded = await _profileService.getProfile(targetId);

      double rating = loaded.counselorDetail?.rating ?? 0.0;
      int reviewCount = loaded.counselorDetail?.reviewCount ?? 0;
      List<CounselorReview> reviews = loaded.counselorDetail?.reviews ?? [];

      if (_profileService is SupabaseProfileService) {
        try {
          final live = await _fetchRatingsAndReviews(targetId);
          rating = live.rating;
          reviewCount = live.reviewCount;
          reviews = live.reviews;
        } catch (e) {
          debugPrint('CounselorAccountScreen reviews load error: $e');
        }
      }

      if (!mounted) return;
      AppNavigator.setActiveCounselor(
        counselorId: loaded.id,
        fullname: loaded.fullName,
        avatarAsset: loaded.avatarAsset,
      );
      setState(() {
        _profile = loaded;
        _averageRating = rating;
        _reviewCount = reviewCount;
        _reviews = reviews;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorAccountScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _changeProfilePhoto() async {
    if (_profile == null) return;
    await showAvatarPhotoSourceSheet(
      context,
      onPhotoSelected: (newAsset) async {
        try {
          final updated = await _profileService.updateProfile(
            _profile!.copyWith(avatarAsset: newAsset),
          );
          if (!mounted) return;
          AppNavigator.setActiveCounselor(
            counselorId: updated.id,
            fullname: updated.fullName,
            avatarAsset: updated.avatarAsset,
          );
          setState(() => _profile = updated);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('profil_foto_sukses')),
              backgroundColor: AppColors.forestGreen,
            ),
          );
        } catch (e) {
          debugPrint('CounselorAccountScreen update avatar error: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('profil_galat_simpan')),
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
      await _loadProfile(showFullLoader: false);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('konselor_keluar_judul'),
      message: context.tr('konselor_keluar_pesan'),
      confirmLabel: context.tr('profil_tombol_keluar'),
      isDestructive: true,
    );
    if (confirmed && mounted) {
      AppNavigator.logout(context);
    }
  }

  Widget _buildErrorState(TextTheme textTheme) {
    return ColoredBox(
      color: AppColors.warmIvory,
      child: Center(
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
                context.tr('profil_gagal_muat'),
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _loadProfile(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(context.tr('umum_muat_ulang')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewSummaryCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: DefaultCard(
        backgroundColor: AppColors.pureWhite,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        onTap: () => showCounselorReviewsSheet(
          context,
          averageRating: _averageRating,
          reviewCount: _reviewCount,
          reviews: _reviews,
        ),
        child: CardTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.sand.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Color(0xFF9C7A3C),
              size: 28,
            ),
          ),
          title: context.tr('konselor_ulasan_judul'),
          subtitle: context.tr(
            'konselor_ulasan_ringkas',
            params: {
              'rating': _averageRating.toStringAsFixed(1),
              'count': _reviewCount,
            },
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: AppColors.forestGreen,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection(UserProfile profile) {
    return ProfileMenuCard(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      items: [
        ProfileMenuItemData(
          title: context.tr('profil_menu_ubah_sandi'),
          icon: Icons.lock_outline_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ChangePasswordScreen(
                  userId: profile.id,
                  profileService: _profileService,
                ),
              ),
            );
          },
        ),
        ProfileMenuItemData(
          title: context.tr('profil_menu_pengaturan'),
          icon: Icons.settings_outlined,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CounselorSettingsScreen(
                  counselorId: profile.id,
                  profileService: _profileService,
                ),
              ),
            );
          },
        ),
        ProfileMenuItemData(
          title: context.tr('profil_menu_tentang'),
          icon: Icons.info_outline_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AboutTeduhScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          onPressed: _confirmLogout,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.errorRed.withValues(alpha: 0.10),
            foregroundColor: AppColors.errorRed,
            side: const BorderSide(color: AppColors.errorRed, width: 1.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          icon: const Icon(Icons.logout_rounded, size: 19),
          label: Text(context.tr('profil_tombol_keluar')),
        ),
      ),
    );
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
        body: _isLoading
            ? const ColoredBox(
                color: AppColors.warmIvory,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.forestGreen,
                  ),
                ),
              )
            : _hasError || _profile == null
            ? _buildErrorState(textTheme)
            : LayoutBuilder(
                builder: (context, constraints) {
                  final profile = _profile!;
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
                          child: CounselorAccountHeroBackdrop(
                            topInset: topInset,
                            lockProgress: lockProgress,
                            headerTitleOpacity: headerTitleOpacity,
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
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  CounselorIdentitySection(
                                                    profile: profile,
                                                    onEditProfile:
                                                        _openEditProfile,
                                                  ),
                                                  Divider(
                                                    height: 1,
                                                    color: AppColors
                                                        .forestGreen
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                  ),
                                                  if (profile
                                                          .counselorDetail !=
                                                      null)
                                                    _buildReviewSummaryCard(),
                                                  _buildMenuSection(profile),
                                                ],
                                              ),
                                              _buildLogoutButton(),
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
