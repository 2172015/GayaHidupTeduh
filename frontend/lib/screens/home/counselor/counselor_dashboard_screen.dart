/// Halaman beranda utama POV Counselor yang menampilkan daftar pengingat tindak lanjut.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/mailbox_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/sections/default_section.dart';
import '../../mailbox/mail_screen.dart';
import '../../counseling/counselor/counselor_client_detail_screen.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import '../../counseling/counselor/widgets/counselor_session_card.dart';

class CounselorDashboardScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;
  final MailboxService? mailboxService;

  const CounselorDashboardScreen({
    super.key,
    this.counselorId = 'c2',
    this.counselingService,
    this.profileService,
    this.mailboxService,
  });

  @override
  State<CounselorDashboardScreen> createState() =>
      _CounselorDashboardScreenState();
}

class _CounselorDashboardScreenState extends State<CounselorDashboardScreen> {
  static const double _sheetTopRadius = 28.0;

  late final CounselingService _counselingService;
  late final ProfileService _profileService;
  late final MailboxService _mailboxService;

  UserProfile? _counselor;
  List<_ReminderEntry> _reminderEntries = [];
  final Map<String, UserProfile> _clientProfiles = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _profileService = widget.profileService ?? MockProfileService();
    _mailboxService = widget.mailboxService ?? MockMailboxService();
    _loadDashboard();
  }

  DateTime? _parseSessionStart(CounselingBooking booking) {
    final slot = booking.primaryItem;
    final parts = slot.timeSlot.split('-');
    if (parts.isEmpty) return null;
    final hm = parts.first.trim().split(':');
    if (hm.length < 2) return null;
    final hour = int.tryParse(hm[0]);
    final minute = int.tryParse(hm[1]);
    if (hour == null || minute == null) return null;
    return DateTime(
      slot.date.year,
      slot.date.month,
      slot.date.day,
      hour,
      minute,
    );
  }

  DateTime? _parseSessionEnd(CounselingBooking booking) {
    final slot = booking.primaryItem;
    final parts = slot.timeSlot.split('-');
    if (parts.length < 2) return null;
    final hm = parts[1].trim().split(':');
    if (hm.length < 2) return null;
    final hour = int.tryParse(hm[0]);
    final minute = int.tryParse(hm[1]);
    if (hour == null || minute == null) return null;
    return DateTime(
      slot.date.year,
      slot.date.month,
      slot.date.day,
      hour,
      minute,
    );
  }

  String _formatCountdown(Duration diff) {
    final totalMinutes = diff.inMinutes;
    if (totalMinutes <= 1) return '1 menit lagi';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return '$hours jam $minutes menit lagi';
    }
    if (hours > 0) {
      return '$hours jam lagi';
    }
    return '$minutes menit lagi';
  }

  Future<List<CounselorSessionReminder>> _evaluateReminders(
    CounselingBooking booking,
    String counselorId,
  ) async {
    final list = <CounselorSessionReminder>[];
    final now = DateTime.now();

    // 1. Sesi akan dimulai dalam rentang <= 2 jam (atau sedang berlangsung)
    if (booking.status == CounselingSessionStatus.scheduled) {
      final start = _parseSessionStart(booking);
      final end = _parseSessionEnd(booking);
      if (start != null) {
        final diff = start.difference(now);
        if (diff.inSeconds > 0 && diff.inMinutes <= 120) {
          list.add(
            CounselorSessionReminder(
              icon: Icons.alarm_rounded,
              label: 'Sesi dimulai dalam ${_formatCountdown(diff)}',
              backgroundColor: const Color(0xFFF5DFB5),
              foregroundColor: const Color(0xFF7D4B16),
            ),
          );
        } else if (diff.inSeconds <= 0 && (end == null || end.isAfter(now))) {
          list.add(
            const CounselorSessionReminder(
              icon: Icons.videocam_rounded,
              label: 'Sesi sedang berlangsung sekarang',
              backgroundColor: AppColors.softMint,
              foregroundColor: AppColors.forestGreen,
            ),
          );
        }
      }
    }

    // 2. Mail klien yang belum dibalas / belum terbaca konselor
    if (booking.status == CounselingSessionStatus.scheduled ||
        booking.status == CounselingSessionStatus.completed) {
      final messages = await _mailboxService.getMessagesForSession(booking);
      int unreadClientMessages = 0;
      for (int i = messages.length - 1; i >= 0; i--) {
        if (messages[i].senderId == counselorId) break;
        unreadClientMessages++;
      }
      if (unreadClientMessages > 0) {
        list.add(
          CounselorSessionReminder(
            icon: Icons.mark_email_unread_outlined,
            label: '$unreadClientMessages pesan mail klien belum terbaca',
            backgroundColor: const Color(0xFFE8F4FD),
            foregroundColor: const Color(0xFF1565C0),
          ),
        );
      }
    }

    // 3. Catatan konselor belum diisi pada sesi yang sudah selesai
    if (booking.status == CounselingSessionStatus.completed &&
        booking.notes.isEmpty) {
      list.add(
        CounselorSessionReminder(
          icon: Icons.edit_note_rounded,
          label: 'Catatan konselor belum diberikan',
          backgroundColor: AppColors.errorRed.withValues(alpha: 0.12),
          foregroundColor: AppColors.errorRed,
        ),
      );
    }

    return list;
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    final counselors = _counselingService.getCounselors();
    final matched =
        counselors.where((c) => c.id == widget.counselorId).firstOrNull ??
        counselors.first;

    final bookings = await _counselingService.getCounselorBookings(matched.id);
    final entries = <_ReminderEntry>[];

    for (final b in bookings) {
      if (!_clientProfiles.containsKey(b.userId)) {
        _clientProfiles[b.userId] = await _profileService.getProfile(b.userId);
      }
      final reminders = await _evaluateReminders(b, matched.id);
      if (reminders.isNotEmpty) {
        entries.add(_ReminderEntry(booking: b, reminders: reminders));
      }
    }

    if (!mounted) return;
    setState(() {
      _counselor = matched;
      _reminderEntries = entries;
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
          currentUserName: _counselor!.fullName,
          currentUserAvatarAsset: _counselor!.avatarAsset,
          peerName: client?.fullName ?? 'Klien #${booking.userId}',
          peerSubtitle: 'Klien • ${booking.sessionId}',
          peerAvatarAsset:
              client?.avatarAsset ?? 'assets/images/profilepicture/male_1.jpg',
          mailboxService: _mailboxService,
        ),
      ),
    );
    await _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;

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
              padding: EdgeInsets.fromLTRB(24, topInset + 8, 24, 8),
              leading: SizedBox(
                height: 48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Portal Konselor',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.softMint,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _counselor?.fullName ?? 'Konselor',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.pureWhite,
                              height: 1.15,
                            ),
                          ),
                        ),
                        if (_counselor?.isVerifiedCounselor ?? false) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: Color(0xFF4FB3FF),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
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
                            padding: const EdgeInsets.only(top: 18, bottom: 32),
                            children: [
                              DefaultSection(
                                title: 'Pengingat',
                                titleStyle: textTheme.titleMedium?.copyWith(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forestGreen,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                headerSpacing: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sesi yang segera dimulai, pesan belum dibaca, atau catatan tertunda',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    if (_reminderEntries.isEmpty)
                                      DefaultCard(
                                        backgroundColor: AppColors.pureWhite,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 22,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: const BoxDecoration(
                                                color: AppColors.softMint,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .check_circle_outline_rounded,
                                                color: AppColors.forestGreen,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Semua pengingat beres',
                                                    style: textTheme.titleSmall
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .forestGreen,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Tidak ada sesi mendesak, pesan tertunda, maupun catatan yang belum diisi.',
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .mutedText,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      ..._reminderEntries.map((entry) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: CounselorSessionCard(
                                            booking: entry.booking,
                                            clientProfile:
                                                _clientProfiles[entry
                                                    .booking
                                                    .userId],
                                            reminders: entry.reminders,
                                            onTapDetail: () =>
                                                _openClientDetail(
                                                  entry.booking,
                                                ),
                                            onTapMail: () =>
                                                _openMail(entry.booking),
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

class _ReminderEntry {
  final CounselingBooking booking;
  final List<CounselorSessionReminder> reminders;

  const _ReminderEntry({required this.booking, required this.reminders});
}
