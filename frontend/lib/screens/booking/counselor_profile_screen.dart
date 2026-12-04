/// Halaman profil lengkap konselor, jadwal slot +24 jam, dan ulasan klien.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../models/user/user_profile.dart';
import '../../services/counseling_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/display/pill.dart';
import '../../widgets/display/profile_avatar.dart';
import '../../widgets/inputs/star_rating_selector.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';
import '../payment/client/checkout_screen.dart';
import 'widgets/booking_calendar_card.dart';

/// Layar profil lengkap konselor ([UserProfile] + [CounselorDetail]) dengan header terpadu,
/// biografi, pemilih tanggal & slot waktu (+24 jam & guard 1 konselor), serta daftar ulasan.
class CounselorProfileScreen extends StatefulWidget {
  final String userId;
  final UserProfile counselor;
  final DateTime selectedDate;
  final CounselingService counselingService;

  const CounselorProfileScreen({
    super.key,
    required this.userId,
    required this.counselor,
    required this.selectedDate,
    required this.counselingService,
  });

  @override
  State<CounselorProfileScreen> createState() => _CounselorProfileScreenState();
}

class _CounselorProfileScreenState extends State<CounselorProfileScreen> {
  static const double _collapseDistance = 145.0;

  final ScrollController _scrollController = ScrollController();
  late DateTime _earliestDate;
  late DateTime _selectedDate;
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _earliestDate = CounselorDetail.earliestBookableDate();
    final normSelected = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    _selectedDate = normSelected.isBefore(_earliestDate)
        ? _earliestDate
        : normSelected;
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
    super.dispose();
  }

  String get _formattedDatePill {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final d = _selectedDate;
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  bool _isSlotSelected(String timeSlot) {
    return widget.counselingService.getCartItems().any(
      (item) =>
          item.counselor.id == widget.counselor.id &&
          item.date.year == _selectedDate.year &&
          item.date.month == _selectedDate.month &&
          item.date.day == _selectedDate.day &&
          item.timeSlot == timeSlot,
    );
  }

  Future<void> _openCalendarModal() async {
    final textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 18, 24, 20 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pilih Tanggal Sesi', style: textTheme.titleMedium),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.forestGreen,
                    ),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              BookingCalendarCard(
                selectedDate: _selectedDate,
                minDate: _earliestDate,
                onDateSelected: (picked) {
                  setState(() => _selectedDate = picked);
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCheckout() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          userId: widget.userId,
          counselingService: widget.counselingService,
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final counselor = widget.counselor;
    final detail = counselor.counselorDetail!;
    final availableSlots = detail.availableTimeSlotsForDate(_selectedDate);
    final cartCount = widget.counselingService.getCartItems().length;
    final activeCounselor = widget.counselingService.activeCartCounselor;
    final isLockedByOther =
        activeCounselor != null && activeCounselor.id != counselor.id;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: 'Counselor Profile',
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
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
                              size: 76,
                              borderColor: AppColors.sageGreen,
                              borderWidth: 2,
                            ),
                            title: counselor.fullName,
                            subtitle: detail.professionTitle,
                            statusPills: [
                              if (counselor.isVerifiedCounselor)
                                const Pill(
                                  icon: Icons.verified_rounded,
                                  label: 'Terverifikasi',
                                  backgroundColor: Color(0xFFE8F4FD),
                                  foregroundColor: Color(0xFF1D9BF0),
                                  fontWeight: FontWeight.w700,
                                ),
                              Pill(
                                icon: Icons.star_rounded,
                                label:
                                    '${detail.rating} (${detail.reviewCount} Reviews)',
                                backgroundColor: AppColors.sageGreen,
                                foregroundColor: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                              Pill(
                                label: detail.specialty,
                                backgroundColor: AppColors.pureWhite.withValues(
                                  alpha: 0.16,
                                ),
                                foregroundColor: AppColors.pureWhite,
                              ),
                            ],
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
                          padding: const EdgeInsets.only(top: 4, bottom: 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DefaultSection(
                                title: 'Tentang Konselor',
                                titleStyle: textTheme.titleLarge,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  20,
                                ),
                                headerSpacing: 10,
                                showBottomDivider: true,
                                child: Text(
                                  detail.bio,
                                  style: textTheme.bodyMedium,
                                ),
                              ),

                              DefaultSection(
                                title: 'Choose Time',
                                titleStyle: textTheme.titleLarge,
                                trailing: Pill(
                                  icon: Icons.edit_calendar_outlined,
                                  label: _formattedDatePill,
                                  backgroundColor: AppColors.pureWhite,
                                  foregroundColor: AppColors.forestGreen,
                                  borderColor: AppColors.forestGreen,
                                  onTap: _openCalendarModal,
                                ),
                                headerPadding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  0,
                                ),
                                padding: const EdgeInsets.only(bottom: 20),
                                headerSpacing: 14,
                                showBottomDivider: true,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isLockedByOther)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.sand.withValues(
                                              alpha: 0.45,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.lock_outline_rounded,
                                                size: 16,
                                                color: AppColors.mutedText,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Kamu sedang memilih sesi bersama ${activeCounselor.fullName}. Selesaikan atau hapus pilihan tersebut untuk memesan konselor ini.',
                                                  style: textTheme.bodySmall,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    else if (availableSlots.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Text(
                                          'Tidak ada slot tersedia pada tanggal ini (< 24 jam sebelum sesi).',
                                          style: textTheme.bodySmall?.copyWith(
                                            fontStyle: FontStyle.italic,
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      )
                                    else
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Row(
                                          children: availableSlots.map((slot) {
                                            final isBooked = detail
                                                .isSlotBooked(slot);
                                            final isSelected = _isSlotSelected(
                                              slot,
                                            );

                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                right: 8,
                                              ),
                                              child: Opacity(
                                                opacity: isBooked ? 0.55 : 1.0,
                                                child: Pill(
                                                  label: slot,
                                                  backgroundColor: isBooked
                                                      ? AppColors.offWhite
                                                      : isSelected
                                                      ? AppColors.sageGreen
                                                      : AppColors.pureWhite,
                                                  foregroundColor: isBooked
                                                      ? AppColors.mutedText
                                                      : AppColors.forestGreen,
                                                  borderColor: isBooked
                                                      ? const Color(0xFFCCCCCC)
                                                      : isSelected
                                                      ? AppColors.sageGreen
                                                      : AppColors.forestGreen,
                                                  borderRadius: 16,
                                                  fontSize: 13.5,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8,
                                                      ),
                                                  onTap: isBooked
                                                      ? null
                                                      : () {
                                                          setState(() {
                                                            widget
                                                                .counselingService
                                                                .toggleCartSlot(
                                                                  counselor:
                                                                      counselor,
                                                                  date:
                                                                      _selectedDate,
                                                                  timeSlot:
                                                                      slot,
                                                                );
                                                          });
                                                        },
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                      ),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          detail.formattedFeePerSession,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.forestGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              DefaultSection(
                                title: '${detail.reviewCount} Reviews',
                                titleStyle: textTheme.titleLarge,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  12,
                                ),
                                headerSpacing: 14,
                                child: Column(
                                  children: detail.reviews.asMap().entries.map((
                                    entry,
                                  ) {
                                    final isLast =
                                        entry.key == detail.reviews.length - 1;
                                    final review = entry.value;

                                    return DefaultCard(
                                      backgroundColor: AppColors.pureWhite,
                                      margin: EdgeInsets.only(
                                        bottom: isLast ? 0 : 12,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  review.reviewerName,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(fontSize: 16),
                                                ),
                                              ),
                                              StarRatingSelector(
                                                rating: review.rating,
                                                size: 16,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            review.comment,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ],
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
                  ],
                );
              },
            ),
          ),

          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: cartCount > 0 ? _openCheckout : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      disabledBackgroundColor: const Color(0xFFD9D9D9),
                      foregroundColor: AppColors.forestGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$cartCount Session(s) Chosen',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.forestGreen,
                          ),
                        ),
                        Text('Book Appointment', style: textTheme.labelLarge),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
