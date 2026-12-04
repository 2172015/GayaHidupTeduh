/// Halaman utama daftar sesi konseling aktif dan riwayat sesi.
library;

import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../services/counseling_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import '../../booking/counselor_list_screen.dart';
import '../../payment/client/checkout_screen.dart';
import 'session_detail_screen.dart';
import 'widgets/counseling_session_card.dart';
import 'widgets/pending_cart_card.dart';

enum _SessionFilterTab { ongoing, history }

class _NoStretchScrollBehavior extends ScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Layar tab ketiga yang menampilkan jadwal sesi konseling aktif maupun riwayatnya.
class CounselingScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data konseling.
  final CounselingService? counselingService;

  const CounselingScreen({
    super.key,
    this.userId = '278392',
    this.counselingService,
  });

  @override
  State<CounselingScreen> createState() => _CounselingScreenState();
}

class _CounselingScreenState extends State<CounselingScreen> {
  static const double _collapseDistance = 175.0;

  late final CounselingService _counselingService;
  final ScrollController _scrollController = ScrollController();

  List<CounselingBooking> _bookings = [];
  _SessionFilterTab _selectedTab = _SessionFilterTab.ongoing;
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    _scrollController.addListener(_onScroll);
    _loadBookings();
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

  int _compareByNewestDate(CounselingBooking a, CounselingBooking b) {
    final dateCompare = b.primaryItem.date.compareTo(a.primaryItem.date);
    if (dateCompare != 0) return dateCompare;
    return b.createdAt.compareTo(a.createdAt);
  }

  Future<void> _loadBookings({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() => _isLoading = true);
    }
    final items = await _counselingService.getUserBookings(widget.userId);
    if (!mounted) return;
    setState(() {
      _bookings = items;
      _isLoading = false;
    });
  }

  Future<void> _openBookNewSession() async {
    _counselingService.clearCart();
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorListScreen(
          userId: widget.userId,
          counselingService: _counselingService,
        ),
      ),
    );
    _loadBookings(showFullLoader: false);
  }

  Future<void> _handleBookingCardTap(CounselingBooking booking) async {
    if (booking.isMultiSession) {
      _counselingService.loadBookingIntoCart(booking);
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CheckoutScreen(
            userId: widget.userId,
            counselingService: _counselingService,
            existingPendingBooking: booking,
          ),
        ),
      );
      _loadBookings(showFullLoader: false);
      return;
    }

    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SessionDetailScreen(
          userId: widget.userId,
          booking: booking,
          counselingService: _counselingService,
        ),
      ),
    );
    _loadBookings(showFullLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ongoing = _bookings.where((b) => b.status.isOngoing).toList()
      ..sort(_compareByNewestDate);
    final history = _bookings.where((b) => !b.status.isOngoing).toList()
      ..sort(_compareByNewestDate);
    final isEmpty = _bookings.isEmpty;
    final isHistoryTab = _selectedTab == _SessionFilterTab.history;
    final displayedBookings = isHistoryTab ? history : ongoing;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      bottomNavigationBar: TeduhBottomNav(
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
            title: 'Counseling',
            scrollProgress: _scrollProgress,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
            actions: [
              TeduhHeaderCircleButton(
                icon: Icons.add_rounded,
                iconColor: AppColors.forestGreen,
                backgroundColor: AppColors.sageGreen,
                tooltip: 'Book New Session',
                iconSize: 22,
                onPressed: _openBookNewSession,
              ),
            ],
          ),

          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    Container(height: 240, color: AppColors.forestGreen),
                    Expanded(child: Container(color: AppColors.warmIvory)),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return ScrollConfiguration(
                      behavior: const _NoStretchScrollBehavior(),
                      child: RefreshIndicator(
                        color: AppColors.forestGreen,
                        backgroundColor: AppColors.warmIvory,
                        displacement: 24,
                        onRefresh: () => _loadBookings(showFullLoader: false),
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: ClampingScrollPhysics(),
                          ),
                          slivers: [
                            SliverToBoxAdapter(
                              child: ColoredBox(
                                color: AppColors.forestGreen,
                                child: TeduhScrollFadeSection(
                                  scrollProgress: _scrollProgress,
                                  child: DefaultHeroSection(
                                    backgroundColor: AppColors.forestGreen,
                                    title: 'Counseling',
                                    titleStyle: textTheme.displaySmall,
                                    subtitle: 'Ruang aman untuk bercerita dan bertumbuh\nbersama konselor profesional',
                                    extraContent: SizedBox(
                                      width: double.infinity,
                                      height: 46,
                                      child: ElevatedButton.icon(
                                        onPressed: _openBookNewSession,
                                        icon: const Icon(
                                          Icons.add_circle_outline_rounded,
                                          size: 20,
                                        ),
                                        label: const Text('Book New Session'),
                                      ),
                                    ),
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
                                  padding: const EdgeInsets.only(
                                    top: 18,
                                    bottom: 28,
                                  ),
                                  child: _isLoading
                                      ? const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 64,
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.forestGreen,
                                            ),
                                          ),
                                        )
                                      : isEmpty
                                      ? _buildEmptyState(
                                          textTheme,
                                          title: 'Belum ada riwayat sesi',
                                          message: 'Ketuk tombol "Book New Session" di atas untuk menjadwalkan sesi konseling pertamamu.',
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    24,
                                                    0,
                                                    24,
                                                    18,
                                                  ),
                                              child: Row(
                                                children: [
                                                  _buildFilterPill(
                                                    label: 'Ongoing Sessions',
                                                    tab: _SessionFilterTab
                                                        .ongoing,
                                                  ),
                                                  const SizedBox(width: 10),
                                                  _buildFilterPill(
                                                    label: 'Session History',
                                                    tab: _SessionFilterTab
                                                        .history,
                                                  ),
                                                ],
                                              ),
                                            ),

                                            if (displayedBookings.isEmpty)
                                              _buildEmptyState(
                                                textTheme,
                                                title: !isHistoryTab
                                                    ? 'Tidak ada sesi aktif'
                                                    : 'Belum ada riwayat sesi',
                                                message: !isHistoryTab
                                                    ? 'Kamu belum memiliki sesi terjadwal atau menunggu pembayaran saat ini.'
                                                    : 'Sesi konseling yang telah selesai atau dibatalkan akan muncul di sini.',
                                              )
                                            else if (isHistoryTab)
                                              _buildGroupedHistoryList(
                                                textTheme,
                                                displayedBookings,
                                              )
                                            else
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 24,
                                                    ),
                                                child: Column(
                                                  children: displayedBookings
                                                      .asMap()
                                                      .entries
                                                      .map((entry) {
                                                        final isLast =
                                                            entry.key ==
                                                            displayedBookings
                                                                    .length -
                                                                1;
                                                        final booking =
                                                            entry.value;
                                                        final margin =
                                                            EdgeInsets.only(
                                                              bottom: isLast
                                                                  ? 0
                                                                  : 12,
                                                            );
                                                        return booking
                                                                .isMultiSession
                                                            ? PendingCartCard(
                                                                booking:
                                                                    booking,
                                                                margin: margin,
                                                                onTap: () =>
                                                                    _handleBookingCardTap(
                                                                      booking,
                                                                    ),
                                                              )
                                                            : CounselingSessionCard(
                                                                booking:
                                                                    booking,
                                                                margin: margin,
                                                                onTap: () =>
                                                                    _handleBookingCardTap(
                                                                      booking,
                                                                    ),
                                                              );
                                                      })
                                                      .toList(),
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
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedHistoryList(
    TextTheme textTheme,
    List<CounselingBooking> historyBookings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: historyBookings.asMap().entries.map((entry) {
        final index = entry.key;
        final booking = entry.value;
        final slot = booking.primaryItem;
        final isFirstOfMonth =
            index == 0 ||
            slot.monthYearKey !=
                historyBookings[index - 1].primaryItem.monthYearKey;

        final cardWidget = Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            isFirstOfMonth ? 12 : 0,
            24,
            index == historyBookings.length - 1 ? 0 : 12,
          ),
          child: CounselingSessionCard(
            booking: booking,
            onTap: () => _handleBookingCardTap(booking),
          ),
        );

        if (!isFirstOfMonth) return cardWidget;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, index == 0 ? 4 : 18, 24, 10),
              child: Text(
                slot.formattedFullMonthYear,
                style: textTheme.titleMedium,
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.12),
            ),
            cardWidget,
          ],
        );
      }).toList(),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required _SessionFilterTab tab,
  }) {
    final isSelected = _selectedTab == tab;

    return Pill(
      label: label,
      backgroundColor: isSelected ? AppColors.forestGreen : AppColors.pureWhite,
      foregroundColor: isSelected ? AppColors.pureWhite : AppColors.forestGreen,
      borderColor: isSelected
          ? AppColors.forestGreen
          : AppColors.forestGreen.withValues(alpha: 0.25),
      borderRadius: 18,
      fontSize: 13.5,
      animate: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () => setState(() => _selectedTab = tab),
    );
  }

  Widget _buildEmptyState(
    TextTheme textTheme, {
    required String title,
    required String message,
  }) {
    return DefaultSection(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.softMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                size: 32,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
