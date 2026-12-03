/// Halaman detail satu sesi konseling (jadwal, ruang meet, catatan, & ulasan).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling_booking.dart';
import '../../models/counseling_session_status.dart';
import '../../models/counselor.dart';
import '../../services/counseling_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/common/pill.dart';
import '../../widgets/common/profile_avatar.dart';
import '../../widgets/common/star_rating_selector.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_confirm_dialog.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/inputs/teduh_review_text_field.dart';
import '../../widgets/navigation/bottom_navigation_bar.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';
import '../mailbox/mail_screen.dart';
import '../payment/checkout_screen.dart';
import 'counselor_notes_screen.dart';

/// Layar detail lengkap satu sesi [CounselingBooking] dengan header terpadu,
/// informasi jadwal konselor, tautan pertemuan daring, dan form ulasan.
class SessionDetailScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Data pemesanan sesi konseling yang dibuka.
  final CounselingBooking booking;

  /// Layanan data konseling.
  final CounselingService counselingService;

  const SessionDetailScreen({
    super.key,
    required this.userId,
    required this.booking,
    required this.counselingService,
  });

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  static const double _collapseDistance = 145.0;

  final ScrollController _scrollController = ScrollController();
  final _reviewController = TextEditingController();

  late CounselingBooking _booking;
  double _scrollProgress = 0.0;
  int _selectedRating = 5;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    if (_booking.userRating != null) {
      _selectedRating = _booking.userRating!;
    }
    if (_booking.userReview != null) {
      _reviewController.text = _booking.userReview!;
    }
    _scrollController.addListener(_onScroll);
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  void _copyMeetLink() {
    if (!_booking.hasMeetLink) return;
    Clipboard.setData(ClipboardData(text: _booking.meetLink));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link Online Meet berhasil disalin.'),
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
                  Text('Online Counseling Room', style: textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Gunakan tautan di bawah ini untuk bergabung ke ruang konseling online bersama konselormu:',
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
                      label: const Text('Salin Link'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Membuka ${_booking.meetLink}...'),
                            backgroundColor: AppColors.forestGreen,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: const Text('Open'),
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
      title: 'Batalkan Sesi Konseling?',
      message:
          'Sesi ${_booking.sessionId} bersama ${_booking.primaryItem.counselor.name} akan dibatalkan.',
      confirmLabel: 'Batalkan Sesi',
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    final updated = await widget.counselingService.cancelBooking(
      _booking.sessionId,
    );

    if (!mounted) return;
    setState(() {
      _booking = updated;
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesi konseling berhasil dibatalkan.'),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _completePayment() async {
    widget.counselingService.loadBookingIntoCart(_booking);
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          userId: widget.userId,
          counselingService: widget.counselingService,
          existingPendingBooking: _booking,
        ),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _submitReview() async {
    final text = _reviewController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tuliskan ulasan singkatmu terlebih dahulu.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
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
      const SnackBar(
        content: Text('Terima kasih! Ulasanmu berhasil disimpan.'),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final slot = _booking.primaryItem;
    final counselor = slot.counselor;
    final status = _booking.status;

    final isPending = status == CounselingSessionStatus.pendingPayment;
    final isScheduled = status == CounselingSessionStatus.scheduled;
    final isCompleted = status == CounselingSessionStatus.completed;
    final hasMeetLink = _booking.hasMeetLink;

    return TeduhLoadingOverlay(
      isLoading: _isSubmitting,
      message: 'Memproses sesi...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: isPending
            ? TeduhBottomActionBar.primary(
                label: 'Selesaikan Pembayaran',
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
            // Header Forest Green Konsisten
            TeduhScrollHeader(
              title: 'Session Details',
              scrollProgress: _scrollProgress,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
              fadeActionsWithScroll: true,
              actions: [
                if (isScheduled && hasMeetLink)
                  TeduhHeaderCircleButton(
                    icon: Icons.videocam_rounded,
                    iconColor: AppColors.forestGreen,
                    backgroundColor: AppColors.sageGreen,
                    tooltip: 'Join Online Meet',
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
                      // Zona 1 (Forest Green): Hero Section Profil Konselor, Jadwal & Status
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
                              title: counselor.name,
                              subtitle: counselor.role,
                              metadataItems: [
                                TeduhMetaItem(
                                  icon: Icons.calendar_today_outlined,
                                  label: slot.formattedDateOnly,
                                ),
                                TeduhMetaItem(
                                  icon: Icons.access_time_rounded,
                                  label: slot.timeSlot,
                                ),
                                TeduhMetaItem(
                                  icon: Icons.tag_rounded,
                                  label: _booking.sessionId,
                                ),
                              ],
                              statusPills: [
                                Pill(
                                  label: status.label,
                                  backgroundColor: status.backgroundColor,
                                  foregroundColor: status.textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ],
                              extraContent: isScheduled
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
                                                    label: const Text(
                                                      'Join Online Meet',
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
                                                  'Link belum ada',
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

                      // Zona 2 (Warm Ivory): Layanan Sesi, Rincian Pembayaran & Ulasan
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
                                // Akses Cepat Mailbox & Counselor Notes
                                if (isScheduled || isCompleted)
                                  DefaultSection(
                                    title: 'Layanan Sesi',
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
                                            label: 'Mail',
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute<void>(
                                                  builder: (_) => MailScreen(
                                                    booking: _booking,
                                                    currentUserId:
                                                        widget.userId,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: _buildActionSquareCard(
                                            context,
                                            icon: Icons.assignment_outlined,
                                            label: 'Counselor Notes',
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      CounselorNotesScreen(
                                                        booking: _booking,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Rincian Pembayaran
                                DefaultSection(
                                  title: 'Payment Details',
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
                                              'Session Fee',
                                              style: textTheme.bodyMedium,
                                            ),
                                            Text(
                                              Counselor.formatRupiah(slot.fee),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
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
                                              'Total Amount',
                                              style: textTheme.titleMedium,
                                            ),
                                            Text(
                                              Counselor.formatRupiah(
                                                _booking.totalAmount,
                                              ),
                                              style: textTheme.titleMedium,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Tombol Pembatalan (Khusus Sesi Pending Payment & Scheduled)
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
                                        label: const Text('Batalkan Sesi'),
                                      ),
                                    ),
                                  ),

                                // Form Ulasan Sesi (Khusus Sesi Completed)
                                if (isCompleted)
                                  DefaultSection(
                                    title: 'Beri Ulasan Sesi Ini',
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
                                              child: const Text('Kirim Ulasan'),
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
  }) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
