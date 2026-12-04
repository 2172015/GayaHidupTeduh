/// Halaman detail sesi & rekam jejak klien (Profil, Link Meeting, Diary, Mood, Catatan, & Mail).
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/diary/diary.dart';
import '../../../models/mood/mood_record.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_input_dialog.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../diary/diary_detail_screen.dart';
import '../../diary/widgets/diary_item_section.dart';
import '../../mailbox/mail_screen.dart';
import 'widgets/client_mood_detail_sheet.dart';
import 'widgets/client_mood_section.dart';
import 'widgets/client_notes_tab.dart';
import 'widgets/client_session_summary_card.dart';

class CounselorClientDetailScreen extends StatefulWidget {
  final CounselingBooking booking;
  final UserProfile counselor;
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
          currentUserName: widget.counselor.fullName,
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
                          ClientSessionSummaryCard(
                            booking: _booking,
                            clientProfile: _clientProfile,
                            clientStreak: _clientStreak,
                            onEditMeetLink: _showEditMeetLinkDialog,
                            onOpenMail: _openMail,
                            onMarkCompleted: _markAsCompleted,
                          ),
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
                                                showClientMoodDetailSheet(
                                                  context,
                                                  record,
                                                ),
                                          );
                                        },
                                      ),
                                ClientNotesTab(
                                  notes: _booking.notes,
                                  onAddNote: _showAddNoteDialog,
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
