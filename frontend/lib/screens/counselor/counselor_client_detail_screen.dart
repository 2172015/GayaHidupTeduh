/// Halaman detail sesi & rekam jejak klien (Profil, Link Meeting, Diary, Mood, Catatan, & Mail).
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/counseling_booking.dart';
import '../../models/counseling_session_status.dart';
import '../../models/counselor.dart';
import '../../models/diary.dart';
import '../../models/mood_record.dart';
import '../../models/user_profile.dart';
import '../../services/counseling_service.dart';
import '../../services/diary_service.dart';
import '../../services/mood_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/common/pill.dart';
import '../../widgets/common/profile_avatar.dart';
import '../../widgets/common/teduh_confirm_dialog.dart';
import '../../widgets/common/teduh_input_dialog.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../diary/diary_detail_screen.dart';
import '../diary/widgets/diary_item_section.dart';
import '../mailbox/mail_screen.dart';
import 'widgets/client_mood_section.dart';

class CounselorClientDetailScreen extends StatefulWidget {
  final CounselingBooking booking;
  final Counselor counselor;
  final CounselingService? counselingService;
  final ProfileService? profileService;
  final DiaryService? diaryService;
  final MoodService? moodService;

  const CounselorClientDetailScreen({
    super.key,
    required this.booking,
    required this.counselor,
    this.counselingService,
    this.profileService,
    this.diaryService,
    this.moodService,
  });

  @override
  State<CounselorClientDetailScreen> createState() =>
      _CounselorClientDetailScreenState();
}

class _CounselorClientDetailScreenState
    extends State<CounselorClientDetailScreen>
    with SingleTickerProviderStateMixin {
  late final CounselingService _counselingService;
  late final ProfileService _profileService;
  late final DiaryService _diaryService;
  late final MoodService _moodService;
  late final TabController _tabController;

  late CounselingBooking _booking;
  UserProfile? _clientProfile;
  List<Diary> _clientDiaries = [];
  List<MoodRecord> _clientMoods = [];
  int _clientStreak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _profileService = widget.profileService ?? MockProfileService();
    _diaryService = widget.diaryService ?? MockDiaryService();
    _moodService = widget.moodService ?? MockMoodService();
    _tabController = TabController(length: 3, vsync: this);
    _booking = widget.booking;
    _loadClientData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  (String, Color, Color) _statusBadge(CounselingSessionStatus status) {
    switch (status) {
      case CounselingSessionStatus.scheduled:
        return ('Terjadwal', AppColors.softMint, AppColors.forestGreen);
      case CounselingSessionStatus.completed:
        return (
          'Selesai',
          const Color(0xFFE9D8A6).withValues(alpha: 0.55),
          const Color(0xFF7A5C22),
        );
      case CounselingSessionStatus.pendingPayment:
        return (
          'Menunggu Bayar',
          AppColors.lightGray.withValues(alpha: 0.6),
          AppColors.mutedText,
        );
      case CounselingSessionStatus.cancelled:
        return (
          'Dibatalkan',
          AppColors.errorRed.withValues(alpha: 0.12),
          AppColors.errorRed,
        );
    }
  }

  Future<void> _loadClientData() async {
    setState(() => _isLoading = true);
    final profile = await _profileService.getProfile(_booking.userId);
    final diaries = await _diaryService.getDiaries(_booking.userId);
    final moods = await _moodService.getHistory(_booking.userId);
    final streak = await _moodService.getCurrentStreak(_booking.userId);

    if (!mounted) return;
    setState(() {
      _clientProfile = profile;
      _clientDiaries = diaries;
      _clientMoods = moods;
      _clientStreak = streak;
      _isLoading = false;
    });
  }

  void _openMail() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MailScreen(
          booking: _booking,
          currentUserId: widget.counselor.id,
          currentUserName: widget.counselor.name,
          currentUserAvatarAsset: widget.counselor.avatarAsset,
          peerName: _clientProfile?.fullName ?? 'Klien #${_booking.userId}',
          peerSubtitle: 'Klien • ${_booking.sessionId}',
          peerAvatarAsset:
              _clientProfile?.avatarAsset ??
              'assets/images/profilepicture/male_1.jpg',
        ),
      ),
    );
  }

  void _openDiaryDetail(Diary diary) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DiaryDetailScreen(
          diary: diary,
          diaryService: _diaryService,
          isReadOnly: true,
        ),
      ),
    );
  }

  void _showMoodDetailSheet(MoodRecord record) {
    final textTheme = Theme.of(context).textTheme;
    final level = record.overallLevel;
    final details = record.orderedDetails;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                    Text(record.formattedDate, style: textTheme.titleLarge),
                    Pill(
                      label:
                          '${level.label} (${record.overallAverage.toStringAsFixed(1)}/${record.maxScore})',
                      backgroundColor: level.activeColor,
                      foregroundColor: level.useLightForeground
                          ? AppColors.pureWhite
                          : AppColors.bodyText,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...details.map((detail) {
                  final barColor = detail.dimension.barColorForScore(
                    detail.score,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              detail.dimension.label,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${detail.scoreLabel} (${detail.score}/${detail.dimension.maxScore})',
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: detail.score / detail.dimension.maxScore,
                            minHeight: 8,
                            backgroundColor: AppColors.lightGray.withValues(
                              alpha: 0.55,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(barColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditMeetLinkDialog() async {
    final result = await TeduhInputDialog.show(
      context,
      title: _booking.hasMeetLink ? 'Ubah Link Meeting' : 'Tambah Link Meeting',
      subtitle: 'Masukkan tautan ruang pertemuan online untuk sesi ini.',
      icon: Icons.videocam_outlined,
      initialValue: _booking.meetLink,
      hintText: 'https://meet.google.com/xxx-xxxx-xxx',
      keyboardType: TextInputType.url,
      allowEmpty: true,
    );

    if (result == null) return;

    final updated = await _counselingService.updateMeetLink(
      sessionId: _booking.sessionId,
      meetLink: result,
    );
    if (!mounted) return;
    setState(() => _booking = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated.hasMeetLink
              ? 'Link meeting berhasil disimpan.'
              : 'Link meeting dikosongkan.',
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _showAddNoteDialog() async {
    final result = await TeduhInputDialog.show(
      context,
      title: 'Tambah Catatan Konselor',
      subtitle:
          'Ringkasan atau tindak lanjut ini akan dapat dilihat oleh klien.',
      icon: Icons.assignment_outlined,
      hintText: 'Tulis ringkasan atau tindak lanjut sesi untuk klien...',
      maxLines: 4,
      emptyErrorText: 'Catatan tidak boleh kosong.',
    );

    if (result == null || result.isEmpty) return;

    final updated = await _counselingService.addCounselorNote(
      sessionId: _booking.sessionId,
      content: result,
    );
    if (!mounted) return;
    setState(() => _booking = updated);
  }

  Future<void> _markAsCompleted() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Selesaikan Sesi Konseling?',
      message: 'Status sesi ${_booking.sessionId} akan diubah menjadi Selesai.',
      confirmLabel: 'Tandai Selesai',
    );
    if (!confirmed) return;

    final updated = await _counselingService.completeSession(
      _booking.sessionId,
    );
    if (!mounted) return;
    setState(() => _booking = updated);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final slot = _booking.primaryItem;
    final client = _clientProfile;
    final (statusLabel, badgeBg, badgeFg) = _statusBadge(_booking.status);

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          const TeduhScrollHeader(
            title: 'Detail Klien & Sesi',
            scrollProgress: 1.0,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: ColoredBox(
                color: AppColors.warmIvory,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      )
                    : Column(
                        children: [
                          // Kartu Profil Singkat Klien, Jadwal & Link Meeting
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                            child: DefaultCard(
                              backgroundColor: AppColors.pureWhite,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ProfileAvatar(
                                        avatarAsset: client?.avatarAsset ?? 'assets/images/profilepicture/male_1.jpg',
                                        size: 56,
                                        borderWidth: 2,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              client?.fullName ??
                                                  'Klien #${_booking.userId}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.titleLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '@${client?.username ?? 'client'} • Streak $_clientStreak hari',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.mutedText,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Pill(
                                        label: statusLabel,
                                        backgroundColor: badgeBg,
                                        foregroundColor: badgeFg,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Pill(
                                    icon: Icons.calendar_today_rounded,
                                    label:
                                        '${slot.formattedDateOnly} •${slot.timeSlot}',
                                    backgroundColor: AppColors.softMint,
                                    foregroundColor: AppColors.forestGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  const SizedBox(height: 10),

                                  // Area Link Meeting Sesi
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warmIvory,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.forestGreen.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.videocam_outlined,
                                          size: 20,
                                          color: _booking.hasMeetLink
                                              ? AppColors.forestGreen
                                              : AppColors.mutedText,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _booking.hasMeetLink
                                                ? _booking.meetLink
                                                : 'Link belum ada',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: _booking.hasMeetLink
                                                      ? AppColors.forestGreen
                                                      : AppColors.mutedText,
                                                  fontWeight:
                                                      _booking.hasMeetLink
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        InkWell(
                                          onTap: _showEditMeetLinkDialog,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4,
                                            ),
                                            child: Text(
                                              _booking.hasMeetLink
                                                  ? 'Ubah'
                                                  : '+ Tambah',
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.forestGreen,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: _openMail,
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                AppColors.forestGreen,
                                            side: const BorderSide(
                                              color: AppColors.forestGreen,
                                            ),
                                            minimumSize: const Size(0, 42),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(21),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.mail_outline_rounded,
                                            size: 17,
                                          ),
                                          label: const Text(
                                            'Chat Klien',
                                            maxLines: 1,
                                            softWrap: false,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 13.5),
                                          ),
                                        ),
                                      ),
                                      if (_booking.status ==
                                          CounselingSessionStatus
                                              .scheduled) ...[
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: _markAsCompleted,
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(0, 42),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(21),
                                              ),
                                            ),
                                            child: const Text(
                                              'Selesaikan',
                                              maxLines: 1,
                                              softWrap: false,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(fontSize: 13.5),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Tab Navigasi Data Klien: Diary | Riwayat Mood | Catatan Sesi
                          TabBar(
                            controller: _tabController,
                            labelColor: AppColors.forestGreen,
                            unselectedLabelColor: AppColors.mutedText,
                            indicatorColor: AppColors.forestGreen,
                            tabs: [
                              Tab(text: 'Diary (${_clientDiaries.length})'),
                              Tab(text: 'Mood (${_clientMoods.length})'),
                              Tab(text: 'Catatan (${_booking.notes.length})'),
                            ],
                          ),

                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                // Tab 1: Diary Klien (Flat Section ala DiaryScreen)
                                _clientDiaries.isEmpty
                                    ? Center(
                                        child: Text(
                                          'Klien belum memiliki catatan diary.',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        padding: const EdgeInsets.only(
                                          bottom: 28,
                                        ),
                                        itemCount: _clientDiaries.length,
                                        itemBuilder: (_, idx) {
                                          final diary = _clientDiaries[idx];
                                          return DiaryItemSection(
                                            diary: diary,
                                            onTap: () =>
                                                _openDiaryDetail(diary),
                                          );
                                        },
                                      ),

                                // Tab 2: Riwayat Mood Klien (Flat Section tanpa Card)
                                _clientMoods.isEmpty
                                    ? Center(
                                        child: Text(
                                          'Belum ada riwayat check-in mood.',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        padding: const EdgeInsets.only(
                                          bottom: 28,
                                        ),
                                        itemCount: _clientMoods.length,
                                        itemBuilder: (_, idx) {
                                          final record = _clientMoods[idx];
                                          return ClientMoodSection(
                                            record: record,
                                            onTap: () =>
                                                _showMoodDetailSheet(record),
                                          );
                                        },
                                      ),

                                // Tab 3: Catatan Konselor untuk Klien
                                ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    16,
                                    24,
                                    28,
                                  ),
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: _showAddNoteDialog,
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppColors.forestGreen,
                                          side: const BorderSide(
                                            color: AppColors.forestGreen,
                                          ),
                                        ),
                                        icon: const Icon(Icons.add_rounded),
                                        label: const Text(
                                          'Tambah Catatan Tindak Lanjut',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    if (_booking.notes.isEmpty)
                                      Center(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 24,
                                          ),
                                          child: Text(
                                            'Belum ada catatan sesi.',
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: AppColors.mutedText,
                                                ),
                                          ),
                                        ),
                                      )
                                    else
                                      ..._booking.notes.map((note) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: DefaultCard(
                                            backgroundColor:
                                                AppColors.pureWhite,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  MoodRecord.formatIndoDate(
                                                    note.date,
                                                  ),
                                                  style: textTheme.labelSmall
                                                      ?.copyWith(
                                                        color: AppColors
                                                            .forestGreen,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  note.content,
                                                  style: textTheme.bodyMedium,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
