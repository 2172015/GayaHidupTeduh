/// Halaman detail sesi & rekam jejak klien (Profil, Link Meeting, Diary, Mood, Catatan, & Mail).
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/diary/diary.dart';
import '../../../models/mood/mood_record.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../services/diary_service.dart';
import '../../../services/mailbox_service.dart';
import '../../../services/mood_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_input_dialog.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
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
  final MailboxService? mailboxService;

  const CounselorClientDetailScreen({
    super.key,
    required this.booking,
    required this.counselor,
    this.counselingService,
    this.profileService,
    this.diaryService,
    this.moodService,
    this.mailboxService,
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
  late final MailboxService _mailboxService;
  late final TabController _tabController;

  late CounselingBooking _booking;
  UserProfile? _clientProfile;
  List<Diary> _clientDiaries = [];
  List<MoodRecord> _clientMoods = [];
  int _clientStreak = 0;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _moodService = widget.moodService ?? SupabaseMoodService();
    _mailboxService = widget.mailboxService ?? SupabaseMailboxService();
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
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final (latestBooking, profile, diaries, moods, streak) = await (
        _counselingService.getBookingBySessionId(_booking.sessionId),
        _profileService.getProfile(_booking.userId),
        _diaryService.getDiaries(_booking.userId),
        _moodService.getHistory(_booking.userId),
        _moodService.getCurrentStreak(_booking.userId),
      ).wait;

      if (!mounted) return;
      setState(() {
        if (latestBooking != null) _booking = latestBooking;
        _clientProfile = profile;
        _clientDiaries = diaries;
        _clientMoods = moods;
        _clientStreak = streak;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorClientDetailScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _openMail() {
    final clientLabel = context.tr('konselor_klien_label');
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MailScreen(
          booking: _booking,
          currentUserId: widget.counselor.id,
          currentUserName: widget.counselor.fullName,
          currentUserAvatarAsset: widget.counselor.avatarAsset,
          peerName:
              _clientProfile?.fullName ?? '$clientLabel #${_booking.userId}',
          peerSubtitle: '$clientLabel • ${_booking.sessionId}',
          peerAvatarAsset:
              _clientProfile?.avatarAsset ??
              'assets/images/profilepicture/male_1.jpg',
          mailboxService: _mailboxService,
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
      title: context.tr(
        _booking.hasMeetLink
            ? 'konselor_meet_ubah_judul'
            : 'konselor_meet_tambah_judul',
      ),
      subtitle: context.tr('konselor_meet_subjudul'),
      icon: Icons.videocam_outlined,
      initialValue: _booking.meetLink,
      hintText: 'https://meet.google.com/xxx-xxxx-xxx',
      keyboardType: TextInputType.url,
      allowEmpty: true,
    );

    if (result == null) return;

    setState(() => _isSubmitting = true);
    try {
      final updated = await _counselingService.updateMeetLink(
        sessionId: _booking.sessionId,
        meetLink: result,
      );
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              updated.hasMeetLink
                  ? 'konselor_meet_tersimpan'
                  : 'konselor_meet_dikosongkan',
            ),
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('CounselorClientDetailScreen updateMeetLink error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _showAddNoteDialog() async {
    final result = await TeduhInputDialog.show(
      context,
      title: context.tr('konselor_catatan_tambah_judul'),
      subtitle: context.tr('konselor_catatan_tambah_subjudul'),
      icon: Icons.assignment_outlined,
      hintText: context.tr('konselor_catatan_hint'),
      maxLines: 4,
      emptyErrorText: context.tr('konselor_catatan_wajib'),
    );

    if (result == null || result.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final updated = await _counselingService.addCounselorNote(
        sessionId: _booking.sessionId,
        content: result,
      );
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_catatan_tersimpan')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('CounselorClientDetailScreen addNote error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _markAsCompleted() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('konselor_selesai_dialog_judul'),
      message: context.tr(
        'konselor_selesai_dialog_pesan',
        params: {'id': _booking.sessionId},
      ),
      confirmLabel: context.tr('konselor_selesai_dialog_tombol'),
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      final updated = await _counselingService.completeSession(
        _booking.sessionId,
      );
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_selesai_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('CounselorClientDetailScreen completeSession error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isSubmitting,
      message: context.tr('konseling_detail_memproses'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr('konselor_detail_judul'),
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
                                  context.tr('konselor_detail_galat_muat'),
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _loadClientData,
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
                                Tab(
                                  text: context.tr(
                                    'konselor_tab_diary',
                                    params: {'count': _clientDiaries.length},
                                  ),
                                ),
                                Tab(
                                  text: context.tr(
                                    'konselor_tab_mood',
                                    params: {'count': _clientMoods.length},
                                  ),
                                ),
                                Tab(
                                  text: context.tr(
                                    'konselor_tab_catatan',
                                    params: {'count': _booking.notes.length},
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  _clientDiaries.isEmpty
                                      ? Center(
                                          child: Text(
                                            context.tr('konselor_diary_kosong'),
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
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
                                            context.tr('konselor_mood_kosong'),
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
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
      ),
    );
  }
}
