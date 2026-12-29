/// Halaman daftar voucher promo pengguna dengan filter [Pill].
library;

import 'package:flutter/material.dart';

import 'dart:async';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user/voucher.dart';
import '../../../services/notification_service.dart';
import '../../../services/voucher_service.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import 'widgets/voucher_ticket_card.dart';

class VoucherListScreen extends StatefulWidget {
  final String userId;
  final VoucherService? voucherService;

  const VoucherListScreen({
    super.key,
    required this.userId,
    this.voucherService,
  });

  @override
  State<VoucherListScreen> createState() => _VoucherListScreenState();
}

class _VoucherListScreenState extends State<VoucherListScreen> {
  static const double _collapseDistance = 120.0;

  late final VoucherService _voucherService;
  final ScrollController _scrollController = ScrollController();

  List<Voucher> _vouchers = [];
  bool _showAvailableTab = true;
  double _scrollProgress = 0.0;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _voucherService = widget.voucherService ?? SupabaseVoucherService();
    _scrollController.addListener(_onScroll);
    _loadVouchers();
    unawaited(
      SupabaseNotificationService()
          .markAsReadByType(userId: widget.userId, types: const ['voucher'])
          .catchError((e) => debugPrint('Mark voucher notif read error: $e')),
    );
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

  Future<void> _loadVouchers({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      final list = await _voucherService.getUserVouchers(widget.userId);
      if (!mounted) return;
      setState(() {
        _vouchers = list;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('VoucherListScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _useVoucherAndBook(Voucher voucher) {
    _voucherService.selectVoucherForBooking(voucher);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            'voucher_dipilih_snackbar',
            params: {'code': voucher.code},
          ),
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
    AppNavigator.toBookSession(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final availableList = _vouchers.where((v) => v.isAvailable).toList();
    final historyList = _vouchers.where((v) => !v.isAvailable).toList();
    final displayedList = _showAvailableTab ? availableList : historyList;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      bottomNavigationBar: TeduhBottomNav(
        currentIndex: 3,
        onTap: (index) => AppNavigator.onBottomNavTapped(
          context,
          currentIndex: 3,
          targetIndex: index,
        ),
      ),
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('profil_voucher_judul'),
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return RefreshIndicator(
                  color: AppColors.forestGreen,
                  backgroundColor: AppColors.warmIvory,
                  displacement: 18,
                  onRefresh: () => _loadVouchers(showLoader: false),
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
                              title: context.tr('profil_voucher_judul'),
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('voucher_subjudul'),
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
                            padding: const EdgeInsets.only(top: 18, bottom: 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    0,
                                    24,
                                    18,
                                  ),
                                  child: Row(
                                    children: [
                                      _buildTabPill(
                                        label: context.tr(
                                          'voucher_tab_tersedia',
                                          params: {
                                            'count': availableList.length,
                                          },
                                        ),
                                        isSelected: _showAvailableTab,
                                        onTap: () => setState(
                                          () => _showAvailableTab = true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      _buildTabPill(
                                        label: context.tr(
                                          'voucher_tab_riwayat',
                                          params: {'count': historyList.length},
                                        ),
                                        isSelected: !_showAvailableTab,
                                        onTap: () => setState(
                                          () => _showAvailableTab = false,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (_isLoading)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 64),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  )
                                else if (_hasError)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
                                    child: Center(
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
                                            context.tr('voucher_galat_muat'),
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          OutlinedButton.icon(
                                            onPressed: _loadVouchers,
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                              size: 18,
                                            ),
                                            label: Text(
                                              context.tr('umum_muat_ulang'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else if (displayedList.isEmpty)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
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
                                              Icons
                                                  .confirmation_number_outlined,
                                              size: 30,
                                              color: AppColors.forestGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            context.tr(
                                              _showAvailableTab
                                                  ? 'voucher_kosong_tersedia_judul'
                                                  : 'voucher_kosong_riwayat_judul',
                                            ),
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            context.tr(
                                              _showAvailableTab
                                                  ? 'voucher_kosong_tersedia_desc'
                                                  : 'voucher_kosong_riwayat_desc',
                                            ),
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: Column(
                                      children: displayedList
                                          .asMap()
                                          .entries
                                          .map((entry) {
                                            final isLast =
                                                entry.key ==
                                                displayedList.length - 1;
                                            final voucher = entry.value;
                                            return VoucherTicketCard(
                                              voucher: voucher,
                                              margin: EdgeInsets.only(
                                                bottom: isLast ? 0 : 14,
                                              ),
                                              onUsePressed: voucher.isAvailable
                                                  ? () => _useVoucherAndBook(
                                                      voucher,
                                                    )
                                                  : null,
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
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
      onTap: onTap,
    );
  }
}
