/// Halaman daftar seluruh sesi konseling milik konselor dengan filter status.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/mailbox_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import '../../mailbox/mail_screen.dart';
import 'counselor_client_detail_screen.dart';
import 'widgets/counselor_session_card.dart';

class CounselorSessionsScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;
  final MailboxService? mailboxService;

  const CounselorSessionsScreen({
    super.key,
    this.counselorId = '',
    this.counselingService,
    this.profileService,
    this.mailboxService,
  });

  @override
  State<CounselorSessionsScreen> createState() =>
      _CounselorSessionsScreenState();
}

class _CounselorSessionsScreenState extends State<CounselorSessionsScreen> {
  static const double _sheetTopRadius = 28.0;

  late final CounselingService _counselingService;
  late final ProfileService _profileService;
  late final MailboxService _mailboxService;

  UserProfile? _counselor;
  List<CounselingBooking> _allBookings = [];
  final Map<String, UserProfile> _clientProfiles = {};
  Map<String, int> _unreadCountsBySession = {};
  int _selectedFilterIndex = 0; // 0: Terjadwal, 1: Selesai, 2: Semua
  bool _isLoading = true;
  bool _hasError = false;

  String get _effectiveCounselorId {
    final trimmed = widget.counselorId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return SupabaseConfig.client.auth.currentUser?.id ?? '';
  }

  @override
  void initState() {
    super.initState();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _mailboxService = widget.mailboxService ?? SupabaseMailboxService();
    _loadSessions();
  }

  Future<void> _loadSessions({bool showFullLoader = true}) async {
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

      final (counselorProfile, bookings) = await (
        _profileService.getProfile(targetId),
        _counselingService.getCounselorBookings(targetId),
      ).wait;

      final uniqueClientIds = bookings
          .map((b) => b.userId)
          .where((id) => id.isNotEmpty && !_clientProfiles.containsKey(id))
          .toSet()
          .toList();

      final mailSessionIds = bookings
          .where(
            (b) =>
                b.status == CounselingSessionStatus.scheduled ||
                b.status == CounselingSessionStatus.completed,
          )
          .map((b) => b.sessionId)
          .toList();

      final (fetchedProfiles, unreadMap) = await (
        Future.wait(
          uniqueClientIds.map((cid) async {
            try {
              return MapEntry(cid, await _profileService.getProfile(cid));
            } catch (_) {
              return null;
            }
          }),
        ),
        mailSessionIds.isEmpty
            ? Future.value(<String, int>{})
            : _mailboxService
                  .getUnreadCountsForSessions(mailSessionIds)
                  .catchError((_) => <String, int>{}),
      ).wait;

      for (final entry in fetchedProfiles) {
        if (entry != null) {
          _clientProfiles[entry.key] = entry.value;
        }
      }

      if (!mounted) return;
      setState(() {
        _counselor = counselorProfile;
        _allBookings = bookings;
        _unreadCountsBySession = unreadMap;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorSessionsScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  List<CounselingBooking> get _filteredBookings {
    switch (_selectedFilterIndex) {
      case 0:
        return _allBookings
            .where((b) => b.status == CounselingSessionStatus.scheduled)
            .toList();
      case 1:
        return _allBookings
            .where((b) => b.status == CounselingSessionStatus.completed)
            .toList();
      default:
        return _allBookings;
    }
  }

  Future<void> _openClientDetail(CounselingBooking booking) async {
    if (_counselor == null) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorClientDetailScreen(
          booking: booking,
          counselor: _counselor!,
          counselingService: _counselingService,
          profileService: _profileService,
          mailboxService: _mailboxService,
        ),
      ),
    );
    await _loadSessions(showFullLoader: false);
  }

  Future<void> _openMail(CounselingBooking booking) async {
    if (_counselor == null) return;
    final client = _clientProfiles[booking.userId];
    final clientLabel = context.tr('konselor_klien_label');
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MailScreen(
          booking: booking,
          currentUserId: _counselor!.id,
          currentUserName: _counselor!.fullName,
          currentUserAvatarAsset: _counselor!.avatarAsset,
          peerName: client?.fullName ?? '$clientLabel #${booking.userId}',
          peerSubtitle: '$clientLabel • ${booking.sessionId}',
          peerAvatarAsset:
              client?.avatarAsset ?? 'assets/images/profilepicture/male_1.jpg',
          mailboxService: _mailboxService,
        ),
      ),
    );
    await _loadSessions(showFullLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredBookings;
    final filterLabels = [
      context.tr('konselor_filter_terjadwal'),
      context.tr('konselor_filter_selesai'),
      context.tr('konselor_filter_semua'),
    ];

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
        bottomNavigationBar: CounselorBottomNav(
          currentIndex: 2,
          onTap: (index) => AppNavigator.onCounselorBottomNavTapped(
            context,
            currentIndex: 2,
            targetIndex: index,
          ),
        ),
        body: Column(
          children: [
            TeduhPageHeader(
              backgroundColor: AppColors.forestGreen,
              padding: EdgeInsets.fromLTRB(24, topInset + 10, 24, 10),
              leading: SizedBox(
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.tr('konselor_sesi_judul'),
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetTopRadius),
                ),
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: List.generate(filterLabels.length, (i) {
                            final isSelected = _selectedFilterIndex == i;
                            return Padding(
                              padding: EdgeInsets.only(
                                right: i == filterLabels.length - 1 ? 0 : 10,
                              ),
                              child: Pill(
                                label: filterLabels[i],
                                backgroundColor: isSelected
                                    ? AppColors.forestGreen
                                    : AppColors.pureWhite,
                                foregroundColor: isSelected
                                    ? AppColors.pureWhite
                                    : AppColors.forestGreen,
                                borderColor: isSelected
                                    ? AppColors.forestGreen
                                    : AppColors.forestGreen.withValues(
                                        alpha: 0.25,
                                      ),
                                borderRadius: 18,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                animate: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                onTap: () =>
                                    setState(() => _selectedFilterIndex = i),
                              ),
                            );
                          }),
                        ),
                      ),
                      Expanded(
                        child: _isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.forestGreen,
                                ),
                              )
                            : _hasError
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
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
                                        context.tr('konselor_galat_muat_sesi'),
                                        textAlign: TextAlign.center,
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton.icon(
                                        onPressed: () => _loadSessions(),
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
                            : filtered.isEmpty
                            ? Center(
                                child: Text(
                                  context.tr('konselor_sesi_kosong'),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                color: AppColors.forestGreen,
                                backgroundColor: AppColors.warmIvory,
                                onRefresh: () =>
                                    _loadSessions(showFullLoader: false),
                                child: ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    6,
                                    24,
                                    28,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) {
                                    final booking = filtered[index];
                                    return CounselorSessionCard(
                                      booking: booking,
                                      clientProfile:
                                          _clientProfiles[booking.userId],
                                      unreadMailCount:
                                          _unreadCountsBySession[booking
                                              .sessionId] ??
                                          0,
                                      onTapDetail: () =>
                                          _openClientDetail(booking),
                                      onTapMail: () => _openMail(booking),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
