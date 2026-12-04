/// Halaman daftar seluruh sesi konseling milik konselor dengan filter status.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../mailbox/mail_screen.dart';
import 'counselor_client_detail_screen.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import 'widgets/counselor_session_card.dart';

class CounselorSessionsScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;

  const CounselorSessionsScreen({
    super.key,
    this.counselorId = 'c2',
    this.counselingService,
    this.profileService,
  });

  @override
  State<CounselorSessionsScreen> createState() =>
      _CounselorSessionsScreenState();
}

class _CounselorSessionsScreenState extends State<CounselorSessionsScreen> {
  static const double _sheetTopRadius = 28.0;

  late final CounselingService _counselingService;
  late final ProfileService _profileService;

  UserProfile? _counselor;
  List<CounselingBooking> _allBookings = [];
  final Map<String, UserProfile> _clientProfiles = {};
  int _selectedFilterIndex = 0; // 0: Terjadwal, 1: Selesai, 2: Semua
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _profileService = widget.profileService ?? MockProfileService();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    final counselors = _counselingService.getCounselors();
    final matched =
        counselors.where((c) => c.id == widget.counselorId).firstOrNull ??
        counselors.first;

    final bookings = await _counselingService.getCounselorBookings(matched.id);
    for (final b in bookings) {
      if (!_clientProfiles.containsKey(b.userId)) {
        _clientProfiles[b.userId] = await _profileService.getProfile(b.userId);
      }
    }

    if (!mounted) return;
    setState(() {
      _counselor = matched;
      _allBookings = bookings;
      _isLoading = false;
    });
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
        ),
      ),
    );
    await _loadSessions();
  }

  Future<void> _openMail(CounselingBooking booking) async {
    if (_counselor == null) return;
    final client = _clientProfiles[booking.userId];
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MailScreen(
          booking: booking,
          currentUserId: _counselor!.id,
          currentUserName: _counselor!.fullName,
          currentUserAvatarAsset: _counselor!.avatarAsset,
          peerName: client?.fullName ?? 'Klien #${booking.userId}',
          peerSubtitle: 'Klien • ${booking.sessionId}',
          peerAvatarAsset:
              client?.avatarAsset ?? 'assets/images/profilepicture/male_1.jpg',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredBookings;
    const filterLabels = ['Terjadwal', 'Selesai', 'Semua'];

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
                    'Sesi Konseling Klien',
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
                            : filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'Tidak ada sesi pada kategori ini.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                color: AppColors.forestGreen,
                                backgroundColor: AppColors.warmIvory,
                                onRefresh: _loadSessions,
                                child: ListView.separated(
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
