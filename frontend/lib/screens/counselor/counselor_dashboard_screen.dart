/// Halaman beranda utama POV Counselor.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling_booking.dart';
import '../../models/counseling_session_status.dart';
import '../../models/counselor.dart';
import '../../models/user_profile.dart';
import '../../services/counseling_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/common/teduh_page_header.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/sections/default_section.dart';
import '../mailbox/mail_screen.dart';
import 'counselor_client_detail_screen.dart';
import 'widgets/counselor_bottom_nav.dart';
import 'widgets/counselor_session_card.dart';

class CounselorDashboardScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;

  const CounselorDashboardScreen({
    super.key,
    this.counselorId = 'c2',
    this.counselingService,
    this.profileService,
  });

  @override
  State<CounselorDashboardScreen> createState() =>
      _CounselorDashboardScreenState();
}

class _CounselorDashboardScreenState extends State<CounselorDashboardScreen> {
  static const double _sheetTopRadius = 28.0;

  late final CounselingService _counselingService;
  late final ProfileService _profileService;

  Counselor? _counselor;
  List<CounselingBooking> _bookings = [];
  final Map<String, UserProfile> _clientProfiles = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _profileService = widget.profileService ?? MockProfileService();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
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
      _bookings = bookings;
      _isLoading = false;
    });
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
    await _loadDashboard();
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
          currentUserName: _counselor!.name,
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

    final scheduledSessions = _bookings
        .where((b) => b.status == CounselingSessionStatus.scheduled)
        .toList();
    final completedCount = _bookings
        .where((b) => b.status == CounselingSessionStatus.completed)
        .length;
    final uniqueClientCount = _bookings.map((b) => b.userId).toSet().length;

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
          currentIndex: 0,
          onTap: (index) => AppNavigator.onCounselorBottomNavTapped(
            context,
            currentIndex: 0,
            targetIndex: index,
          ),
        ),
        body: Column(
          children: [
            TeduhPageHeader(
              backgroundColor: AppColors.forestGreen,
              padding: EdgeInsets.fromLTRB(24, topInset + 10, 24, 12),
              leading: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Portal Konselor',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.softMint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _counselor?.name ?? 'Konselor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ],
              ),
              showProfilePicture: true,
              avatarAsset:
                  _counselor?.avatarAsset ??
                  'assets/images/profilepicture/pp2.png',
              avatarSize: 44,
              avatarBorderColor: AppColors.sageGreen,
              onProfileTap: () => AppNavigator.toCounselorProfile(context),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetTopRadius),
                ),
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.forestGreen,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.forestGreen,
                          backgroundColor: AppColors.warmIvory,
                          onRefresh: _loadDashboard,
                          child: ListView(
                            padding: const EdgeInsets.only(top: 20, bottom: 32),
                            children: [
                              // Ringkasan Statistik Konselor
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _StatBox(
                                        label: 'Sesi Aktif',
                                        value: '${scheduledSessions.length}',
                                        icon: Icons.event_available_rounded,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _StatBox(
                                        label: 'Sesi Selesai',
                                        value: '$completedCount',
                                        icon:
                                            Icons.check_circle_outline_rounded,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _StatBox(
                                        label: 'Total Klien',
                                        value: '$uniqueClientCount',
                                        icon: Icons.people_outline_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              DefaultSection(
                                title: 'Sesi Terjadwal Mendatang',
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  22,
                                  24,
                                  12,
                                ),
                                headerSpacing: 4,
                                trailing: TextButton(
                                  onPressed: () =>
                                      AppNavigator.toCounselorSessions(context),
                                  child: const Text(
                                    'Semua Sesi',
                                    style: TextStyle(
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ketuk kartu untuk melihat profil, diary, dan mood klien',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (scheduledSessions.isEmpty)
                                      DefaultCard(
                                        backgroundColor: AppColors.pureWhite,
                                        child: Text(
                                          'Belum ada jadwal sesi aktif saat ini.',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      )
                                    else
                                      ...scheduledSessions.map((b) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: CounselorSessionCard(
                                            booking: b,
                                            clientProfile:
                                                _clientProfiles[b.userId],
                                            onTapDetail: () =>
                                                _openClientDetail(b),
                                            onTapMail: () => _openMail(b),
                                          ),
                                        );
                                      }),
                                  ],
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
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.forestGreen),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.forestGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}
