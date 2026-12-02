/// Halaman pemilihan tanggal sesi dan daftar konselor.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/counselor.dart';
import '../../services/counseling_service.dart';
import '../../widgets/common/search_filter_bar.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/common/week_calendar_strip.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';
import '../payment/checkout_screen.dart';
import 'counselor_profile_screen.dart';
import 'widgets/booking_calendar_card.dart';
import 'widgets/counselor_card.dart';

/// Layar pemesanan sesi yang menampilkan pemilih tanggal (+24 jam), pencarian nama,
/// filter spesialisasi, serta daftar [Counselor] dengan guard 1 konselor per checkout.
class CounselorListScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Tanggal awal opsional (default: besok sesuai aturan +24 jam).
  final DateTime? initialDate;

  /// Layanan data konseling.
  final CounselingService counselingService;

  const CounselorListScreen({
    super.key,
    required this.userId,
    this.initialDate,
    required this.counselingService,
  });

  @override
  State<CounselorListScreen> createState() => _CounselorListScreenState();
}

class _CounselorListScreenState extends State<CounselorListScreen> {
  static const double _collapseDistance = 135.0;
  static const String _allSpecialtiesSentinel = '__ALL_SPECIALTIES__';

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  late DateTime _earliestDate;
  late DateTime _selectedDate;
  String _searchQuery = '';
  String? _selectedSpecialty;
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _earliestDate = Counselor.earliestBookableDate();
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

  Set<String> _selectedSlotsFor(Counselor counselor) {
    return widget.counselingService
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
                  'Filter Spesialisasi Konselor',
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
                  'Semua Spesialisasi',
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

  Future<void> _openProfile(Counselor counselor) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorProfileScreen(
          userId: widget.userId,
          counselor: counselor,
          selectedDate: _selectedDate,
          counselingService: widget.counselingService,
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
          counselingService: widget.counselingService,
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allCounselors = widget.counselingService.getCounselors();
    final specialties = allCounselors.map((c) => c.specialty).toSet().toList();

    final query = _searchQuery.trim().toLowerCase();
    final filteredCounselors = allCounselors.where((c) {
      final matchesName = query.isEmpty || c.name.toLowerCase().contains(query);
      final matchesSpec =
          _selectedSpecialty == null || c.specialty == _selectedSpecialty;
      return matchesName && matchesSpec;
    }).toList();

    final cartItems = widget.counselingService.getCartItems();
    final cartCount = cartItems.length;
    final activeCounselor = widget.counselingService.activeCartCounselor;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          // Header Forest Green Konsisten
          TeduhScrollHeader(
            title: 'Counselors',
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),

          // Konten Utama
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return CustomScrollView(
                  controller: _scrollController,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    // Zona 1 (Forest Green): Hero Section
                    SliverToBoxAdapter(
                      child: ColoredBox(
                        color: AppColors.forestGreen,
                        child: TeduhScrollFadeSection(
                          scrollProgress: _scrollProgress,
                          child: DefaultHeroSection(
                            backgroundColor: AppColors.forestGreen,
                            title: 'Counselors',
                            titleStyle: textTheme.displaySmall,
                            subtitle: 'Pilih tanggal dan jadwal konselor minimal 24 jam sebelum sesi',
                          ),
                        ),
                      ),
                    ),

                    // Zona 2 (Warm Ivory): Strip Kalender, Search/Filter & Daftar Konselor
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
                              // Strip Kalender Mingguan (Tidak bisa mundur sebelum besok / +24 jam)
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

                              // Bilah Pencarian Nama & Tombol Filter Spesialisasi
                              SearchFilterBar(
                                controller: _searchController,
                                query: _searchQuery,
                                hintText: 'Cari nama konselor...',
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
                                    ? 'Filter'
                                    : null,
                                onFilterPressed: () =>
                                    _openSpecialtyFilterSheet(specialties),
                              ),

                              // Keterangan Slot Booked & Konselor Terpilih
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  2,
                                  24,
                                  12,
                                ),
                                child: Row(
                                  children: [
                                    if (activeCounselor != null)
                                      Expanded(
                                        child: Text(
                                          'Terpilih: ${activeCounselor.name}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.forestGreen,
                                          ),
                                        ),
                                      )
                                    else
                                      const Spacer(),
                                    const Icon(
                                      Icons.circle,
                                      size: 9,
                                      color: Color(0xFF9E9E9E),
                                    ),
                                    const SizedBox(width: 5),
                                    Text('Booked', style: textTheme.labelSmall),
                                  ],
                                ),
                              ),

                              // Daftar Konselor
                              if (filteredCounselors.isEmpty)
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
                                          'Konselor tidak ditemukan',
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Coba ubah kata kunci nama atau reset filter spesialisasi.',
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
                                                widget.counselingService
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
                );
              },
            ),
          ),

          // Bottom Sticky Action Bar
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
