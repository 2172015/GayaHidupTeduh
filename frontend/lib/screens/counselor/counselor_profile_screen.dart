/// Halaman profil konselor beserta pengaturan jadwal praktik per hari (7 hari ke depan).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counselor.dart';
import '../../services/counseling_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/common/pill.dart';
import '../../widgets/common/profile_avatar.dart';
import '../../widgets/common/teduh_confirm_dialog.dart';
import '../../widgets/common/teduh_page_header.dart';
import '../../widgets/common/teduh_scaffold.dart';
import 'widgets/counselor_bottom_nav.dart';

class CounselorProfileScreen extends StatefulWidget {
  final String counselorId;
  final CounselingService? counselingService;

  const CounselorProfileScreen({
    super.key,
    this.counselorId = 'c2',
    this.counselingService,
  });

  @override
  State<CounselorProfileScreen> createState() => _CounselorProfileScreenState();
}

class _CounselorProfileScreenState extends State<CounselorProfileScreen> {
  static const double _sheetTopRadius = 28.0;
  static const List<String> _shortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  static const List<String> _shortMonths = [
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

  late final CounselingService _counselingService;
  late Counselor _counselor;
  late List<DateTime> _upcomingDates;
  late Map<String, Set<String>> _draftScheduleByDate;
  int _selectedDayIndex = 0;
  bool _isSavingSchedule = false;

  @override
  void initState() {
    super.initState();
    _counselingService = widget.counselingService ?? MockCounselingService();
    final counselors = _counselingService.getCounselors();
    _counselor =
        counselors.where((c) => c.id == widget.counselorId).firstOrNull ??
        counselors.first;

    // 7 hari ke depan mulai dari tanggal terawal yang bisa dibooking klien (+24 jam)
    final startDate = Counselor.earliestBookableDate();
    _upcomingDates = List.generate(7, (i) => startDate.add(Duration(days: i)));

    _draftScheduleByDate = {
      for (final date in _upcomingDates)
        Counselor.dateKey(date): Set<String>.from(
          _counselor.slotsForDate(date),
        ),
    };
  }

  DateTime get _selectedDate => _upcomingDates[_selectedDayIndex];
  String get _selectedDateKey => Counselor.dateKey(_selectedDate);
  Set<String> get _selectedDaySlots => _draftScheduleByDate[_selectedDateKey]!;

  Future<void> _saveSchedule() async {
    setState(() => _isSavingSchedule = true);
    final payload = <String, List<String>>{
      ..._counselor.scheduleByDate,
      for (final entry in _draftScheduleByDate.entries)
        entry.key: Counselor.masterTimeSlots
            .where((slot) => entry.value.contains(slot))
            .toList(),
    };

    final updated = await _counselingService.updateCounselorSchedule(
      counselorId: _counselor.id,
      scheduleByDate: payload,
    );

    if (!mounted) return;
    setState(() {
      _counselor = updated;
      _isSavingSchedule = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jadwal praktik 7 hari ke depan berhasil disimpan.'),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Keluar dari Akun Konselor?',
      message: 'Kamu akan keluar dari portal konselor Gaya Hidup Teduh.',
      confirmLabel: 'Logout',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      AppNavigator.toLogin(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomNavigationBar: CounselorBottomNav(
          currentIndex: 2,
          onTap: (index) => AppNavigator.onCounselorBottomNavTapped(
            context,
            currentIndex: 2,
            targetIndex: index,
          ),
        ),
        body: Column(
          children: [
            TeduhPageHeader(
              backgroundColor: AppColors.forestGreen,
              padding: EdgeInsets.fromLTRB(24, topInset + 12, 24, 14),
              leading: Text(
                'Profil Konselor',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.pureWhite,
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetTopRadius),
                ),
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
                    children: [
                      // Kartu Identitas Konselor
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          children: [
                            ProfileAvatar(
                              avatarAsset: _counselor.avatarAsset,
                              size: 84,
                              borderColor: AppColors.sageGreen,
                              borderWidth: 2.5,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _counselor.name,
                              style: textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_counselor.role} • ${_counselor.specialty}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: [
                                Pill(
                                  icon: Icons.star_rounded,
                                  label:
                                      '${_counselor.rating} (${_counselor.reviewCount} ulasan)',
                                  backgroundColor: AppColors.softMint,
                                  foregroundColor: AppColors.forestGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                                Pill(
                                  label: _counselor.formattedFeePerSession,
                                  backgroundColor: AppColors.warmIvory,
                                  foregroundColor: AppColors.forestGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _counselor.bio,
                              style: textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),
                      Text(
                        'Atur Jadwal 7 Hari ke Depan',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih tanggal, lalu tentukan slot jam yang ingin dibuka untuk klien.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Pemilih Tanggal 7 Hari ke Depan
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _upcomingDates.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, index) {
                            final date = _upcomingDates[index];
                            final key = Counselor.dateKey(date);
                            final slotCount =
                                _draftScheduleByDate[key]?.length ?? 0;
                            final isSelected = index == _selectedDayIndex;

                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedDayIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 68,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.forestGreen
                                      : AppColors.pureWhite,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.forestGreen
                                        : AppColors.forestGreen.withValues(
                                            alpha: 0.16,
                                          ),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _shortDays[date.weekday - 1],
                                      style: textTheme.labelSmall?.copyWith(
                                        color: isSelected
                                            ? AppColors.softMint
                                            : AppColors.mutedText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${date.day} ${_shortMonths[date.month - 1]}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: isSelected
                                            ? AppColors.pureWhite
                                            : AppColors.forestGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      slotCount == 0
                                          ? 'Libur'
                                          : '$slotCount slot',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: isSelected
                                            ? AppColors.sand
                                            : (slotCount == 0
                                                  ? AppColors.errorRed
                                                  : AppColors.forestGreen),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Daftar Slot untuk Tanggal Terpilih
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_shortDays[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${_shortMonths[_selectedDate.month - 1]} ${_selectedDate.year}',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedDaySlots
                                            ..clear()
                                            ..addAll(Counselor.masterTimeSlots);
                                        });
                                      },
                                      style: TextButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                      ),
                                      child: const Text(
                                        'Buka Semua',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.forestGreen,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedDaySlots.clear();
                                        });
                                      },
                                      style: TextButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                      ),
                                      child: const Text(
                                        'Libur',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.errorRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: Counselor.masterTimeSlots.map((slot) {
                                final isOpen = _selectedDaySlots.contains(slot);
                                return FilterChip(
                                  label: Text(slot),
                                  selected: isOpen,
                                  selectedColor: AppColors.softMint,
                                  checkmarkColor: AppColors.forestGreen,
                                  labelStyle: TextStyle(
                                    color: isOpen
                                        ? AppColors.forestGreen
                                        : AppColors.mutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedDaySlots.add(slot);
                                      } else {
                                        _selectedDaySlots.remove(slot);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: _isSavingSchedule
                                    ? null
                                    : _saveSchedule,
                                child: Text(
                                  _isSavingSchedule
                                      ? 'Menyimpan...'
                                      : 'Simpan Jadwal',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _confirmLogout,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.errorRed.withValues(
                              alpha: 0.10,
                            ),
                            foregroundColor: AppColors.errorRed,
                            side: const BorderSide(
                              color: AppColors.errorRed,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 19),
                          label: const Text('Logout'),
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
