/// Halaman pemilihan tanggal sesi dan daftar konselor.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../models/user/user_profile.dart';
import '../../services/booking_service.dart';
import '../../widgets/display/week_calendar_strip.dart';
import '../../widgets/inputs/search_filter_bar.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';
import '../payment/client/checkout_screen.dart';
import 'counselor_profile_screen.dart';
import 'widgets/booking_calendar_card.dart';
import 'widgets/counselor_card.dart';

class CounselorListScreen extends StatefulWidget {
  final String userId;
  final DateTime? initialDate;
  final BookingService? bookingService;

  const CounselorListScreen({
    super.key,
    required this.userId,
    this.initialDate,
    this.bookingService,
  });

  @override
  State<CounselorListScreen> createState() => _CounselorListScreenState();
}

class _CounselorListScreenState extends State<CounselorListScreen> {
  static const double _collapseDistance = 135.0;
  static const String _allSpecialtiesSentinel = '__ALL_SPECIALTIES__';

  late final BookingService _bookingService;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  late DateTime _earliestDate;
  late DateTime _selectedDate;
  List<UserProfile> _counselors = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _searchQuery = '';
  String? _selectedSpecialty;
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _bookingService = widget.bookingService ?? SupabaseBookingService();
    _earliestDate = CounselorDetail.earliestBookableDate();
    final initial = widget.initialDate;
    if (initial != null) {
      final normInitial = DateTime(initial.year, initial.month, initial.day);
      _selectedDate = normInitial.isBefore(_earliestDate)
          ? _earliestDate
          : normInitial;
    } else {
      _selectedDate = _earliestDate;
    }
    _scrollController.addListener(_onScroll);
    _loadCounselors();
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
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCounselors({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      final list = await _bookingService.fetchCounselors();
      if (!mounted) return;
      setState(() {
        _counselors = list;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorListScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Set<String> _selectedSlotsFor(UserProfile counselor) {
    return _bookingService
        .getCartItems()
        .where(
          (item) =>
              item.counselor.id == counselor.id &&
              item.date.year == _selectedDate.year &&
              item.date.month == _selectedDate.month &&
              item.date.day == _selectedDate.day,
        )
        .map((item) => item.timeSlot)
        .toSet();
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
                  Text(
                    sheetContext.tr('booking_pilih_tanggal'),
                    style: textTheme.titleMedium,
                  ),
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

  Future<void> _openSpecialtyFilterSheet(List<String> specialties) async {
    final textTheme = Theme.of(context).textTheme;

    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(0, 16, 0, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Text(
                  sheetContext.tr('booking_filter_spesialisasi'),
                  style: textTheme.titleMedium,
                ),
              ),
              Divider(
                height: 1,
                color: AppColors.forestGreen.withValues(alpha: 0.12),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(
                  sheetContext.tr('booking_semua_spesialisasi'),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: _selectedSpecialty == null
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _selectedSpecialty == null
                        ? AppColors.forestGreen
                        : AppColors.bodyText,
                  ),
                ),
                trailing: _selectedSpecialty == null
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.forestGreen,
                      )
                    : null,
                onTap: () =>
                    Navigator.pop(sheetContext, _allSpecialtiesSentinel),
              ),
              ...specialties.map((spec) {
                final isSelected = spec == _selectedSpecialty;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(
                    spec,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.forestGreen
                          : AppColors.bodyText,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.forestGreen,
                        )
                      : null,
                  onTap: () => Navigator.pop(sheetContext, spec),
                );
              }),
            ],
          ),
        );
      },
    );

    if (!mounted || chosen == null) return;
    setState(() {
      _selectedSpecialty = chosen == _allSpecialtiesSentinel ? null : chosen;
    });
  }

  Future<void> _openProfile(UserProfile counselor) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorProfileScreen(
          userId: widget.userId,
          counselor: counselor,
          selectedDate: _selectedDate,
          bookingService: _bookingService,
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _openCheckout() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          userId: widget.userId,
          bookingService: _bookingService,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final specialties = _counselors
        .map((c) => c.counselorDetail?.specialty ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    final query = _searchQuery.trim().toLowerCase();
    final filteredCounselors = _counselors.where((c) {
      final detail = c.counselorDetail;
      if (detail == null) return false;
      final hasSlots = detail
          .availableTimeSlotsForDate(_selectedDate)
          .isNotEmpty;
      if (!hasSlots) return false;

      final matchesName =
          query.isEmpty || c.fullName.toLowerCase().contains(query);
      final matchesSpec =
          _selectedSpecialty == null || detail.specialty == _selectedSpecialty;
      return matchesName && matchesSpec;
    }).toList();

    final cartItems = _bookingService.getCartItems();
    final cartCount = cartItems.length;
    final activeCounselor = _bookingService.activeCartCounselor;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('booking_judul'),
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
                  onRefresh: () => _loadCounselors(showLoader: false),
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
                              title: context.tr('booking_judul'),
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('booking_subjudul'),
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
                            padding: const EdgeInsets.only(top: 14, bottom: 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                WeekCalendarStrip(
                                  selectedDate: _selectedDate,
                                  minDate: _earliestDate,
                                  onCalendarPickerPressed: _openCalendarModal,
                                  onDateSelected: (d) =>
                                      setState(() => _selectedDate = d),
                                ),
                                const SizedBox(height: 10),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppColors.forestGreen.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                                SearchFilterBar(
                                  controller: _searchController,
                                  query: _searchQuery,
                                  hintText: context.tr('booking_hint_cari'),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    16,
                                    24,
                                    10,
                                  ),
                                  onChanged: (val) =>
                                      setState(() => _searchQuery = val),
                                  withFilterButton: true,
                                  isFilterActive: _selectedSpecialty != null,
                                  filterLabel: _selectedSpecialty != null
                                      ? context.tr('booking_filter_aktif')
                                      : null,
                                  onFilterPressed: () =>
                                      _openSpecialtyFilterSheet(specialties),
                                ),
                                if (activeCounselor != null)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      2,
                                      24,
                                      12,
                                    ),
                                    child: Text(
                                      context.tr(
                                        'booking_terpilih',
                                        params: {
                                          'name': activeCounselor.fullName,
                                        },
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(height: 6),
                                if (_isLoading)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 56),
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
                                      vertical: 40,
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
                                          const SizedBox(height: 10),
                                          Text(
                                            context.tr('booking_galat_muat'),
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          OutlinedButton.icon(
                                            onPressed: _loadCounselors,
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
                                else if (filteredCounselors.isEmpty)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 40,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.person_search_rounded,
                                            size: 40,
                                            color: AppColors.forestGreen,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            context.tr('booking_kosong_judul'),
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            context.tr('booking_kosong_desc'),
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
                                      children: filteredCounselors
                                          .asMap()
                                          .entries
                                          .map((entry) {
                                            final isLast =
                                                entry.key ==
                                                filteredCounselors.length - 1;
                                            final counselor = entry.value;
                                            final isLockedByOther =
                                                activeCounselor != null &&
                                                activeCounselor.id !=
                                                    counselor.id;

                                            return CounselorCard(
                                              counselor: counselor,
                                              selectedDate: _selectedDate,
                                              selectedTimeSlots:
                                                  _selectedSlotsFor(counselor),
                                              isLockedByOtherCounselor:
                                                  isLockedByOther,
                                              margin: EdgeInsets.only(
                                                bottom: isLast ? 0 : 14,
                                              ),
                                              onTimeSlotTapped: (slot) {
                                                setState(() {
                                                  _bookingService
                                                      .toggleCartSlot(
                                                        counselor: counselor,
                                                        date: _selectedDate,
                                                        timeSlot: slot,
                                                      );
                                                });
                                              },
                                              onViewProfileTapped: () =>
                                                  _openProfile(counselor),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        context.tr(
                          'booking_sesi_dipilih',
                          params: {'count': cartCount},
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                    SizedBox(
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
                        child: Text(
                          context.tr('booking_tombol_pesan'),
                          style: textTheme.labelLarge,
                        ),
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
