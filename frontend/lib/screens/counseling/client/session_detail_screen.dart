/// Halaman detail satu sesi konseling (jadwal, ruang meet, catatan, ulasan, & aksi pending payment).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counseling_session_status.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../services/counseling_service.dart';
import '../../../services/mailbox_service.dart';
import '../../../services/payment_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/inputs/star_rating_selector.dart';
import '../../../widgets/inputs/teduh_review_text_field.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import '../../mailbox/mail_screen.dart';
import '../../payment/client/payment_gateway_screen.dart';
import 'counselor_notes_screen.dart';

class SessionDetailScreen extends StatefulWidget {
  final String userId;
  final CounselingBooking booking;
  final CounselingService counselingService;
  final PaymentService? paymentService;
  final MailboxService? mailboxService;

  const SessionDetailScreen({
    super.key,
    required this.userId,
    required this.booking,
    required this.counselingService,
    this.paymentService,
    this.mailboxService,
  });

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  static const double _collapseDistance = 145.0;

  late final PaymentService _paymentService;
  late final MailboxService _mailboxService;
  final ScrollController _scrollController = ScrollController();
  final _reviewController = TextEditingController();

  VoidCallback? _unsubscribeMailRealtime;
  Timer? _pendingTimer;
  late CounselingBooking _booking;
  int _pendingRemainingSeconds = 0;
  int _unreadMailCount = 0;
  int _unreadNotesCount = 0;
  String get _seenNotesPrefKey => 'seen_counselor_notes_${_booking.sessionId}';
  double _scrollProgress = 0.0;
  int _selectedRating = 5;
  bool _isSubmitting = false;

  bool get _hasMailAccess =>
      _booking.status == CounselingSessionStatus.scheduled ||
      _booking.status == CounselingSessionStatus.completed;

  @override
  void initState() {
    super.initState();
    _paymentService = widget.paymentService ?? SupabasePaymentService();
    _mailboxService = widget.mailboxService ?? SupabaseMailboxService();
    _booking = widget.booking;
    if (_booking.userRating != null) {
      _selectedRating = _booking.userRating!;
    }
    if (_booking.userReview != null) {
      _reviewController.text = _booking.userReview!;
    }
    _scrollController.addListener(_onScroll);

    if (_hasMailAccess) {
      _loadUnreadMailCount();
      _loadUnreadNotesCount();
      _unsubscribeMailRealtime = _mailboxService.subscribeToSession(
        sessionId: _booking.sessionId,
        onNewMessageId: (_) => _loadUnreadMailCount(),
      );
    }

    if (_booking.status == CounselingSessionStatus.pendingPayment) {
      _startPendingCountdown();
    }
  }

  void _startPendingCountdown() {
    _pendingTimer?.cancel();
    final expiresAt = _booking.paymentExpiresAt;
    if (expiresAt == null) return;

    final initial = expiresAt.difference(DateTime.now()).inSeconds;
    _pendingRemainingSeconds = initial > 0 ? initial : 0;

    if (_pendingRemainingSeconds == 0) {
      _handlePendingExpired();
      return;
    }

    _pendingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final remaining = expiresAt.difference(DateTime.now()).inSeconds;
      if (remaining > 0) {
        setState(() => _pendingRemainingSeconds = remaining);
      } else {
        _pendingTimer?.cancel();
        setState(() => _pendingRemainingSeconds = 0);
        _handlePendingExpired();
      }
    });
  }

  Future<void> _handlePendingExpired() async {
    await _paymentService.expireOverduePendingTransactions();
    final refreshed = await widget.counselingService.getBookingBySessionId(
      _booking.sessionId,
    );
    if (!mounted) return;
    if (refreshed != null) {
      setState(() => _booking = refreshed);
    }
  }

  String get _formattedPendingCountdown {
    final m = (_pendingRemainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_pendingRemainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nextProgress = (_scrollController.offset / _collapseDistance).clamp(
      0.0,
      1.0,
    );
    if ((nextProgress - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = nextProgress);
    }
  }

  @override
  void dispose() {
    _pendingTimer?.cancel();
    _unsubscribeMailRealtime?.call();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _loadUnreadNotesCount() async {
    final totalNotes = _booking.notes.length;
    if (totalNotes == 0) {
      if (mounted) setState(() => _unreadNotesCount = 0);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final seenCount = prefs.getInt(_seenNotesPrefKey) ?? 0;
    final unread = (totalNotes - seenCount).clamp(0, totalNotes);

    if (!mounted) return;
    setState(() => _unreadNotesCount = unread);
  }

  Future<void> _openCounselorNotesScreen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_seenNotesPrefKey, _booking.notes.length);
    if (mounted && _unreadNotesCount != 0) {
      setState(() => _unreadNotesCount = 0);
    }

    if (!mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorNotesScreen(booking: _booking),
      ),
    );
  }

  Future<void> _loadUnreadMailCount() async {
    if (!_hasMailAccess) return;
    try {
      final count = await _mailboxService.getUnreadCountForSession(
        _booking.sessionId,
      );
      if (!mounted) return;
      setState(() => _unreadMailCount = count);
    } catch (e) {
      debugPrint('SessionDetailScreen unread count error: $e');
    }
  }

  Future<void> _openMailScreen() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MailScreen(
          booking: _booking,
          currentUserId: widget.userId,
          currentUserName: AppNavigator.currentFullname,
          currentUserAvatarAsset: AppNavigator.currentAvatarAsset ?? '',
          mailboxService: _mailboxService,
        ),
      ),
    );
    if (!mounted) return;
    await _loadUnreadMailCount();
  }

  void _copyMeetLink() {
    if (!_booking.hasMeetLink) return;
    Clipboard.setData(ClipboardData(text: _booking.meetLink));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('konseling_detail_link_disalin')),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  void _showOnlineMeetPopup() {
    if (!_booking.hasMeetLink) return;
    final textTheme = Theme.of(context).textTheme;

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.warmIvory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.videocam_rounded,
                    color: AppColors.forestGreen,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ctx.tr('konseling_detail_ruang_judul'),
                      style: textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                ctx.tr('konseling_detail_ruang_desc'),
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.forestGreen.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  _booking.meetLink,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _copyMeetLink();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: Text(ctx.tr('konseling_detail_salin_link')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr(
                                'konseling_detail_membuka_link',
                                params: {'url': _booking.meetLink},
                              ),
                            ),
                            backgroundColor: AppColors.forestGreen,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text(ctx.tr('konseling_detail_buka_link')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelSession() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('konseling_detail_batal_judul'),
      message: context.tr(
        'konseling_detail_batal_pesan',
        params: {
          'id': _booking.transactionId ?? _booking.sessionId,
          'name': _booking.primaryItem.counselor.fullName,
        },
      ),
      confirmLabel: context.tr('konseling_detail_batal_tombol'),
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      final updated = await widget.counselingService.cancelBooking(
        _booking.sessionId,
      );

      _pendingTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _pendingRemainingSeconds = 0;
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konseling_detail_batal_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('SessionDetailScreen cancel error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konseling_detail_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  /// Langsung menuju [PaymentGatewayScreen] tanpa kembali ke Checkout.
  Future<void> _completePayment() async {
    if (_booking.isPaymentExpired) {
      await _handlePendingExpired();
      return;
    }

    await Navigator.pushReplacement<void, void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PaymentGatewayScreen(
          booking: _booking,
          paymentService: _paymentService,
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    final text = _reviewController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konseling_detail_ulasan_wajib')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final updated = await widget.counselingService.submitSessionReview(
        sessionId: _booking.sessionId,
        rating: _selectedRating,
        reviewText: text,
      );

      if (!mounted) return;
      setState(() {
        _booking = updated;
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konseling_detail_ulasan_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('SessionDetailScreen review error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konseling_detail_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final slot = _booking.primaryItem;
    final counselor = slot.counselor;
    final profession =
        counselor.counselorDetail?.professionTitle ??
        counselor.role.displayName;
    final status = _booking.status;

    final isPending = status == CounselingSessionStatus.pendingPayment;
    final isScheduled = status == CounselingSessionStatus.scheduled;
    final isCompleted = status == CounselingSessionStatus.completed;
    final hasMeetLink = _booking.hasMeetLink;
    final showMeetSection = isScheduled || (isCompleted && hasMeetLink);

    return TeduhLoadingOverlay(
      isLoading: _isSubmitting,
      message: context.tr('konseling_detail_memproses'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: isPending
            ? TeduhBottomActionBar.primary(
                label: context.tr('konseling_detail_selesaikan_bayar'),
                isDisabled: _isSubmitting,
                onPressed: _completePayment,
              )
            : null,
        bottomNavigationBar: isPending
            ? null
            : TeduhBottomNav(
                currentIndex: 2,
                onTap: (index) => AppNavigator.onBottomNavTapped(
                  context,
                  currentIndex: 2,
                  targetIndex: index,
                ),
              ),
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr('konseling_detail_judul'),
              scrollProgress: _scrollProgress,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
              fadeActionsWithScroll: true,
              actions: [
                if ((isScheduled || isCompleted) && hasMeetLink)
                  TeduhHeaderCircleButton(
                    icon: Icons.videocam_rounded,
                    iconColor: AppColors.forestGreen,
                    backgroundColor: AppColors.sageGreen,
                    tooltip: context.tr('konseling_detail_gabung_meet'),
                    onPressed: _showOnlineMeetPopup,
                  ),
              ],
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: TeduhScrollFadeSection(
                            scrollProgress: _scrollProgress,
                            child: DefaultHeroSection(
                              backgroundColor: AppColors.forestGreen,
                              leading: ProfileAvatar(
                                avatarAsset: counselor.avatarAsset,
                                size: 64,
                                borderColor: AppColors.sageGreen,
                                borderWidth: 2,
                              ),
                              title: counselor.fullName,
                              subtitle: profession,
                              metadataItems: [
                                if (!_booking.isMultiSession) ...[
                                  TeduhMetaItem(
                                    icon: Icons.calendar_today_outlined,
                                    label: slot.formattedDateOnly,
                                  ),
                                  TeduhMetaItem(
                                    icon: Icons.access_time_rounded,
                                    label: slot.timeSlot,
                                  ),
                                ],
                                TeduhMetaItem(
                                  icon: Icons.tag_rounded,
                                  label:
                                      _booking.isMultiSession &&
                                          _booking.transactionId != null
                                      ? _booking.transactionId!
                                      : _booking.sessionId,
                                ),
                              ],
                              statusPills: [
                                Pill(
                                  label: status.localizedLabel(context),
                                  backgroundColor: status.backgroundColor,
                                  foregroundColor: status.textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                                if (isPending && _pendingRemainingSeconds > 0)
                                  Pill(
                                    icon: Icons.timer_outlined,
                                    label: context.tr(
                                      'payment_batas_waktu',
                                      params: {
                                        'time': _formattedPendingCountdown,
                                      },
                                    ),
                                    backgroundColor: const Color(0xFFF5DFB5),
                                    foregroundColor: const Color(0xFF7D4B16),
                                    fontWeight: FontWeight.w700,
                                  ),
                                if (counselor.isVerifiedCounselor)
                                  Pill(
                                    icon: Icons.verified_rounded,
                                    label: context.tr('booking_terverifikasi'),
                                    backgroundColor: const Color(0xFFE8F4FD),
                                    foregroundColor: const Color(0xFF1D9BF0),
                                    fontWeight: FontWeight.w700,
                                  ),
                              ],
                              extraContent: showMeetSection
                                  ? (hasMeetLink
                                        ? Row(
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 46,
                                                  child: ElevatedButton.icon(
                                                    onPressed:
                                                        _showOnlineMeetPopup,
                                                    icon: const Icon(
                                                      Icons.videocam_rounded,
                                                      size: 22,
                                                    ),
                                                    label: Text(
                                                      context.tr(
                                                        'konseling_detail_gabung_meet',
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              SizedBox(
                                                width: 46,
                                                height: 46,
                                                child: OutlinedButton(
                                                  onPressed: _copyMeetLink,
                                                  style: OutlinedButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: AppColors
                                                        .pureWhite
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                    foregroundColor:
                                                        AppColors.pureWhite,
                                                    minimumSize: const Size(
                                                      46,
                                                      46,
                                                    ),
                                                    side: BorderSide(
                                                      color: AppColors.pureWhite
                                                          .withValues(
                                                            alpha: 0.35,
                                                          ),
                                                      width: 1.4,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            23,
                                                          ),
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.copy_rounded,
                                                    size: 20,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Container(
                                            width: double.infinity,
                                            height: 46,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.pureWhite
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(23),
                                              border: Border.all(
                                                color: AppColors.pureWhite
                                                    .withValues(alpha: 0.28),
                                                width: 1.2,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.videocam_off_outlined,
                                                  size: 20,
                                                  color: AppColors.pureWhite
                                                      .withValues(alpha: 0.85),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  context.tr(
                                                    'konseling_detail_link_belum_ada',
                                                  ),
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                        color: AppColors
                                                            .pureWhite
                                                            .withValues(
                                                              alpha: 0.9,
                                                            ),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ))
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            color: AppColors.warmIvory,
                            padding: EdgeInsets.only(
                              top: 4,
                              bottom: 28 + (isPending ? 0 : bottomInset),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_booking.isMultiSession)
                                  DefaultSection(
                                    title: context.tr(
                                      'konseling_detail_daftar_jadwal',
                                    ),
                                    titleStyle: textTheme.titleLarge,
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      20,
                                      24,
                                      20,
                                    ),
                                    headerSpacing: 12,
                                    showBottomDivider: true,
                                    child: DefaultCard(
                                      backgroundColor: AppColors.pureWhite,
                                      child: Column(
                                        children: _booking.items.asMap().entries.map((
                                          entry,
                                        ) {
                                          final item = entry.value;
                                          final isLast =
                                              entry.key ==
                                              _booking.items.length - 1;
                                          return Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '${item.formattedDateOnly} • ${item.timeSlot}',
                                                      style: textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    CounselorDetail.formatRupiah(
                                                      item.fee,
                                                    ),
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .forestGreen,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                              if (!isLast)
                                                Divider(
                                                  height: 18,
                                                  color: AppColors.forestGreen
                                                      .withValues(alpha: 0.14),
                                                ),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                if (isScheduled || isCompleted)
                                  DefaultSection(
                                    title: context.tr(
                                      'konseling_detail_layanan',
                                    ),
                                    titleStyle: textTheme.titleLarge,
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      20,
                                      24,
                                      20,
                                    ),
                                    headerSpacing: 14,
                                    showBottomDivider: true,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _buildActionSquareCard(
                                            context,
                                            icon: Icons.mail_outline_rounded,
                                            label: context.tr(
                                              'konseling_detail_mail',
                                            ),
                                            badgeCount: _unreadMailCount,
                                            onTap: _openMailScreen,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: _buildActionSquareCard(
                                            context,
                                            icon: Icons.assignment_outlined,
                                            label: context.tr(
                                              'konseling_detail_catatan',
                                            ),
                                            badgeCount: _unreadNotesCount,
                                            onTap: _openCounselorNotesScreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                DefaultSection(
                                  title: context.tr(
                                    'konseling_detail_rincian_bayar',
                                  ),
                                  titleStyle: textTheme.titleLarge,
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    20,
                                    24,
                                    20,
                                  ),
                                  headerSpacing: 14,
                                  showBottomDivider:
                                      isPending || isScheduled || isCompleted,
                                  child: DefaultCard(
                                    backgroundColor: AppColors.pureWhite,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              context.tr(
                                                'konseling_detail_biaya_sesi',
                                              ),
                                              style: textTheme.bodyMedium,
                                            ),
                                            Text(
                                              CounselorDetail.formatRupiah(
                                                _booking.totalAmount,
                                              ),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        if (_booking.discountAmount > 0) ...[
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                context.tr(
                                                  'konseling_detail_diskon',
                                                ),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color:
                                                          AppColors.forestGreen,
                                                    ),
                                              ),
                                              Text(
                                                '-${CounselorDetail.formatRupiah(_booking.discountAmount)}',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.forestGreen,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        Divider(
                                          height: 22,
                                          color: AppColors.forestGreen
                                              .withValues(alpha: 0.16),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              context.tr(
                                                'konseling_detail_total',
                                              ),
                                              style: textTheme.titleMedium,
                                            ),
                                            Text(
                                              CounselorDetail.formatRupiah(
                                                _booking.payableAmount,
                                              ),
                                              style: textTheme.titleMedium,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isPending || isScheduled)
                                  DefaultSection(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      18,
                                      24,
                                      8,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: OutlinedButton.icon(
                                        onPressed: _isSubmitting
                                            ? null
                                            : _cancelSession,
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: AppColors.errorRed
                                              .withValues(alpha: 0.10),
                                          foregroundColor: AppColors.errorRed,
                                          minimumSize: const Size(140, 42),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          side: const BorderSide(
                                            color: AppColors.errorRed,
                                            width: 1.4,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.cancel_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          context.tr(
                                            'konseling_detail_batal_tombol',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (isCompleted)
                                  DefaultSection(
                                    title: context.tr(
                                      'konseling_detail_ulasan_judul',
                                    ),
                                    titleStyle: textTheme.titleLarge,
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      20,
                                      24,
                                      12,
                                    ),
                                    headerSpacing: 12,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        StarRatingSelector(
                                          rating: _selectedRating,
                                          onRatingChanged:
                                              _booking.hasSubmittedReview
                                              ? null
                                              : (r) => setState(
                                                  () => _selectedRating = r,
                                                ),
                                        ),
                                        const SizedBox(height: 12),
                                        TeduhReviewTextField(
                                          controller: _reviewController,
                                          enabled: !_booking.hasSubmittedReview,
                                        ),
                                        if (!_booking.hasSubmittedReview) ...[
                                          const SizedBox(height: 14),
                                          SizedBox(
                                            width: double.infinity,
                                            height: 46,
                                            child: ElevatedButton(
                                              onPressed: _isSubmitting
                                                  ? null
                                                  : _submitReview,
                                              child: Text(
                                                context.tr(
                                                  'konseling_detail_ulasan_tombol',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSquareCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: AppColors.forestGreen),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -4,
                  right: -8,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.pureWhite,
                        width: 1.6,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      MailboxService.formatUnreadBadge(badgeCount),
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}
