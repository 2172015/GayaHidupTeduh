/// Halaman baca catatan konselor untuk satu sesi konseling.
library;

import 'package:flutter/material.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling_booking.dart';
import '../../widgets/common/editorial_highlight.dart';
import '../../widgets/common/pill.dart';
import '../../widgets/common/profile_avatar.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/navigation/bottom_navigation_bar.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';

/// Layar tampilan baca (*cardless*) untuk melihat catatan dari konselor pada satu [CounselingBooking].
class CounselorNotesScreen extends StatefulWidget {
  /// Data pemesanan sesi konseling yang memuat daftar catatan.
  final CounselingBooking booking;

  const CounselorNotesScreen({super.key, required this.booking});

  @override
  State<CounselorNotesScreen> createState() => _CounselorNotesScreenState();
}

class _CounselorNotesScreenState extends State<CounselorNotesScreen> {
  static const double _collapseDistance = 135.0;

  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final slot = widget.booking.primaryItem;
    final counselor = slot.counselor;
    final notes = widget.booking.notes;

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
          // Header Forest Green Konsisten
          TeduhScrollHeader(
            title: 'Counselor Notes',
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
                    // Zona 1 (Forest Green): Hero Section Konselor & Metadata Sesi
                    SliverToBoxAdapter(
                      child: ColoredBox(
                        color: AppColors.forestGreen,
                        child: TeduhScrollFadeSection(
                          scrollProgress: _scrollProgress,
                          child: DefaultHeroSection(
                            backgroundColor: AppColors.forestGreen,
                            leading: ProfileAvatar(
                              avatarAsset: counselor.avatarAsset,
                              size: 58,
                              borderColor: AppColors.sageGreen,
                              borderWidth: 2,
                            ),
                            title: 'Counselor Notes',
                            subtitle: '${counselor.name} • ${counselor.role}',
                            metadataItems: [
                              TeduhMetaItem(
                                icon: Icons.calendar_today_outlined,
                                label: slot.formattedDateOnly,
                              ),
                              TeduhMetaItem(
                                icon: Icons.access_time_rounded,
                                label: slot.timeSlot,
                              ),
                            ],
                            statusPills: [
                              Pill(
                                icon: Icons.notes_rounded,
                                label: '${notes.length} Catatan Konselor',
                                backgroundColor: AppColors.softMint,
                                foregroundColor: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Zona 2 (Warm Ivory): Lembar Bacaan Catatan Konselor
                    SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Container(
                          width: double.infinity,
                          color: AppColors.warmIvory,
                          padding: EdgeInsets.only(bottom: 24 + bottomInset),
                          child: notes.isEmpty
                              ? _buildEmptyNotes(textTheme)
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: notes.map((note) {
                                    return DefaultSection(
                                      leading: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: const BoxDecoration(
                                          color: AppColors.softMint,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.assignment_outlined,
                                          size: 18,
                                          color: AppColors.forestGreen,
                                        ),
                                      ),
                                      title: note.formattedDate,
                                      titleStyle: textTheme.titleMedium,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 20,
                                      ),
                                      headerSpacing: 12,
                                      showBottomDivider: true,
                                      child: EditorialHighlight(
                                        accentColor: AppColors.lightForestGreen,
                                        child: Text(
                                          note.content,
                                          style: textTheme.bodyLarge,
                                        ),
                                      ),
                                    );
                                  }).toList(),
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
    );
  }

  Widget _buildEmptyNotes(TextTheme textTheme) {
    return DefaultSection(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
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
                Icons.assignment_outlined,
                size: 30,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada catatan',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Belum ada catatan dari konselor untuk sesi ini.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
