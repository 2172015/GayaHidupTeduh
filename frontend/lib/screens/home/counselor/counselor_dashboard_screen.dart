/// Halaman beranda utama POV Counselor:
/// 1) Banner jadwal kosong/segera habis (kondisional),
/// 2) Window pengingat ringkas tanpa judul (kondisional),
/// 3) Daftar sesi terjadwal terdekat dalam 7 hari ke depan.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counseling_schedule.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/mailbox_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/layout/teduh_page_header.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/navigation/counselor_bottom_nav.dart';
import '../../../widgets/sections/default_section.dart';
import '../../counseling/counselor/counselor_client_detail_screen.dart';
import '../../counseling/counselor/widgets/counselor_session_card.dart';
import '../../mailbox/mail_screen.dart';
import '../../schedule/counselor/create_schedule_preset_screen.dart';

enum _ScheduleHealthState { healthy, expiringSoon, empty }

class CounselorDashboardScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;
  final ProfileService? profileService;
  final MailboxService? mailboxService;

  const CounselorDashboardScreen({
    super.key,
    this.counselorId = '',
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
  _ScheduleHealthState _scheduleHealth = _ScheduleHealthState.healthy;
  DateTime? _lastAvailableScheduleDate;
  List<_QuickReminderItem> _quickReminders = [];
  List<CounselingBooking> _upcomingSessions = [];
  final Map<String, UserProfile> _clientProfiles = {};
  Map<String, int> _unreadCountsBySession = {};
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
    if (totalMinutes <= 1) return AppI18n.t('konselor_countdown_1_menit');
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return AppI18n.t(
        'konselor_countdown_jam_menit',
        params: {'hours': hours, 'minutes': minutes},
      );
    }
    if (hours > 0) {
      return AppI18n.t('konselor_countdown_jam', params: {'hours': hours});
    }
    return AppI18n.t('konselor_countdown_menit', params: {'minutes': minutes});
  }

  List<CounselorSessionReminder> _buildUpcomingInlineReminders(
    CounselingBooking booking,
  ) {
    final list = <CounselorSessionReminder>[];
    final now = DateTime.now();
    final start = _parseSessionStart(booking);
    final end = _parseSessionEnd(booking);

    if (start != null) {
      final diff = start.difference(now);
      if (diff.inSeconds > 0 && diff.inMinutes <= 120) {
        list.add(
          CounselorSessionReminder(
            icon: Icons.alarm_rounded,
            label: AppI18n.t(
              'konselor_pengingat_mulai',
              params: {'time': _formatCountdown(diff)},
            ),
            backgroundColor: const Color(0xFFF5DFB5),
            foregroundColor: const Color(0xFF7D4B16),
          ),
        );
      } else if (diff.inSeconds <= 0 && (end == null || end.isAfter(now))) {
        list.add(
          CounselorSessionReminder(
            icon: Icons.videocam_rounded,
            label: AppI18n.t('konselor_pengingat_berlangsung'),
            backgroundColor: AppColors.softMint,
            foregroundColor: AppColors.forestGreen,
          ),
        );
      }
    }
    return list;
  }

  Future<void> _loadDashboard({bool showFullLoader = true}) async {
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

      final (counselorProfile, bookings, schedules) = await (
        _profileService.getProfile(targetId),
        _counselingService.getCounselorBookings(targetId),
        _counselingService.getCounselorSchedules(targetId),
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

      // 1. Evaluasi kesehatan jadwal praktik (kosong / <= 3 hari lagi habis)
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final futureAvailable =
          schedules
              .where(
                (s) =>
                    s.status == CounselingScheduleStatus.available &&
                    s.endAt.isAfter(now),
              )
              .toList()
            ..sort((a, b) => a.startAt.compareTo(b.startAt));

      _ScheduleHealthState health;
      DateTime? lastDate;
      if (futureAvailable.isEmpty) {
        health = _ScheduleHealthState.empty;
      } else {
        lastDate = futureAvailable.last.startAt;
        final daysRemaining = DateTime(
          lastDate.year,
          lastDate.month,
          lastDate.day,
        ).difference(todayStart).inDays;
        health = daysRemaining <= 3
            ? _ScheduleHealthState.expiringSoon
            : _ScheduleHealthState.healthy;
      }

      // 2. Kumpulkan pengingat ringkas (pesan belum dibaca & catatan tertunda)
      final reminders = <_QuickReminderItem>[];
      for (final b in bookings) {
        final clientName =
            _clientProfiles[b.userId]?.fullName ??
            '${AppI18n.t('konselor_klien_label')} #${b.userId}';
        final unread = unreadMap[b.sessionId] ?? 0;

        if ((b.status == CounselingSessionStatus.scheduled ||
                b.status == CounselingSessionStatus.completed) &&
            unread > 0) {
          reminders.add(
            _QuickReminderItem(
              booking: b,
              icon: Icons.mark_email_unread_outlined,
              accentColor: const Color(0xFF1565C0),
              backgroundColor: const Color(0xFFE8F4FD),
              label: AppI18n.t(
                'konselor_home_pengingat_mail_item',
                params: {
                  'name': clientName,
                  'count': MailboxService.formatUnreadBadge(unread),
                },
              ),
              openMailOnTap: true,
            ),
          );
        }

        if (b.status == CounselingSessionStatus.completed && b.notes.isEmpty) {
          reminders.add(
            _QuickReminderItem(
              booking: b,
              icon: Icons.edit_note_rounded,
              accentColor: AppColors.errorRed,
              backgroundColor: AppColors.errorRed.withValues(alpha: 0.12),
              label: AppI18n.t(
                'konselor_home_pengingat_catatan_item',
                params: {'name': clientName},
              ),
              openMailOnTap: false,
            ),
          );
        }
      }

      // 3. Filter sesi terjadwal terdekat dalam 7 hari ke depan (terurut paling dekat)
      final sevenDaysLimit = todayStart.add(const Duration(days: 8));
      final upcoming =
          bookings.where((b) {
            if (b.status != CounselingSessionStatus.scheduled) return false;
            final start = _parseSessionStart(b) ?? b.primaryItem.date;
            final end =
                _parseSessionEnd(b) ?? start.add(const Duration(hours: 1));
            return end.isAfter(now) && start.isBefore(sevenDaysLimit);
          }).toList()..sort((a, b) {
            final aStart = _parseSessionStart(a) ?? a.primaryItem.date;
            final bStart = _parseSessionStart(b) ?? b.primaryItem.date;
            return aStart.compareTo(bStart);
          });

      if (!mounted) return;
      setState(() {
        _counselor = counselorProfile;
        _scheduleHealth = health;
        _lastAvailableScheduleDate = lastDate;
        _quickReminders = reminders;
        _upcomingSessions = upcoming;
        _unreadCountsBySession = unreadMap;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorDashboardScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _openCreateSchedule() async {
    if (_counselor == null) return;
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CreateSchedulePresetScreen(
          counselor: _counselor!,
          counselingService: _counselingService,
        ),
      ),
    );
    if (created == true) {
      await _loadDashboard(showFullLoader: false);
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
    await _loadDashboard(showFullLoader: false);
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
    await _loadDashboard(showFullLoader: false);
  }

  Widget _buildScheduleAlertCard(BuildContext context, TextTheme textTheme) {
    final isEmpty = _scheduleHealth == _ScheduleHealthState.empty;
    final dateText = _lastAvailableScheduleDate != null
        ? AppDateFormatter.formatShortDate(
            _lastAvailableScheduleDate!,
            context: context,
          )
        : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: DefaultCard(
        backgroundColor: isEmpty
            ? const Color(0xFFF9EFE1)
            : const Color(0xFFF5EFE0),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7D4B16).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isEmpty
                        ? Icons.calendar_today_outlined
                        : Icons.event_busy_outlined,
                    size: 20,
                    color: const Color(0xFF7D4B16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(
                          isEmpty
                              ? 'konselor_home_jadwal_kosong_judul'
                              : 'konselor_home_jadwal_habis_judul',
                        ),
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isEmpty
                            ? context.tr('konselor_home_jadwal_kosong_desc')
                            : context.tr(
                                'konselor_home_jadwal_habis_desc',
                                params: {'date': dateText},
                              ),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.bodyText,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: _openCreateSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.forestGreen,
                  foregroundColor: AppColors.pureWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(context.tr('konselor_home_tombol_buat_jadwal')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUntitledReminderWindow(TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
      child: DefaultCard(
        backgroundColor: AppColors.pureWhite,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: _quickReminders.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final isLast = idx == _quickReminders.length - 1;

            return Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => item.openMailOnTap
                      ? _openMail(item.booking)
                      : _openClientDetail(item.booking),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.backgroundColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 18,
                            color: item.accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.bodyText,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: AppColors.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  Divider(
                    height: 1,
                    color: AppColors.forestGreen.withValues(alpha: 0.10),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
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
                      context.tr('konselor_portal'),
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
                            _counselor?.fullName ??
                                context.tr('konselor_label_default'),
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
                  AppNavigator.currentAvatarAsset ??
                  'assets/images/profilepicture/female_1.jpg',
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
                      : _hasError
                      ? Center(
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
                                  context.tr('konselor_galat_muat_dashboard'),
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _loadDashboard(),
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: Text(context.tr('umum_muat_ulang')),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.forestGreen,
                          backgroundColor: AppColors.warmIvory,
                          onRefresh: () =>
                              _loadDashboard(showFullLoader: false),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(top: 18, bottom: 32),
                            children: [
                              // Blok 1: Banner Jadwal (hanya tampil jika kosong / hampir habis)
                              if (_scheduleHealth !=
                                  _ScheduleHealthState.healthy)
                                _buildScheduleAlertCard(context, textTheme),

                              // Blok 2: Window Pengingat tanpa judul (hilang total jika kosong)
                              if (_quickReminders.isNotEmpty)
                                _buildUntitledReminderWindow(textTheme),

                              // Blok 3: Sesi Terdekat (7 Hari ke Depan)
                              DefaultSection(
                                title: context.tr(
                                  'konselor_home_sesi_terdekat_judul',
                                ),
                                titleStyle: textTheme.titleMedium?.copyWith(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forestGreen,
                                ),
                                trailing: TextButton(
                                  onPressed: () =>
                                      AppNavigator.toCounselorSessions(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.forestGreen,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    minimumSize: const Size(0, 34),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    context.tr('konselor_home_lihat_semua'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                headerSpacing: 12,
                                child: _upcomingSessions.isEmpty
                                    ? DefaultCard(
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
                                                Icons.event_available_rounded,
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
                                                    context.tr(
                                                      'konselor_home_sesi_kosong_judul',
                                                    ),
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
                                                    context.tr(
                                                      'konselor_home_sesi_kosong_desc',
                                                    ),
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
                                    : Column(
                                        children: _upcomingSessions.map((b) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: CounselorSessionCard(
                                              booking: b,
                                              clientProfile:
                                                  _clientProfiles[b.userId],
                                              unreadMailCount:
                                                  _unreadCountsBySession[b
                                                      .sessionId] ??
                                                  0,
                                              reminders:
                                                  _buildUpcomingInlineReminders(
                                                    b,
                                                  ),
                                              onTapDetail: () =>
                                                  _openClientDetail(b),
                                              onTapMail: () => _openMail(b),
                                            ),
                                          );
                                        }).toList(),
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

class _QuickReminderItem {
  final CounselingBooking booking;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final String label;
  final bool openMailOnTap;

  const _QuickReminderItem({
    required this.booking,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.label,
    required this.openMailOnTap,
  });
}
