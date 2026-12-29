/// Halaman baca catatan konselor untuk satu sesi konseling.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../widgets/display/editorial_highlight.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';

class CounselorNotesScreen extends StatefulWidget {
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
    final profession =
        counselor.counselorDetail?.professionTitle ??
        counselor.role.displayName;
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
          TeduhScrollHeader(
            title: context.tr('konseling_detail_catatan'),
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
                              size: 58,
                              borderColor: AppColors.sageGreen,
                              borderWidth: 2,
                            ),
                            title: context.tr('konseling_detail_catatan'),
                            subtitle: '${counselor.fullName} • $profession',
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
                                label: context.tr(
                                  'konseling_catatan_jumlah',
                                  params: {'count': notes.length},
                                ),
                                backgroundColor: AppColors.softMint,
                                foregroundColor: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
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
                          padding: EdgeInsets.only(bottom: 24 + bottomInset),
                          child: notes.isEmpty
                              ? _buildEmptyNotes(context, textTheme)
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

  Widget _buildEmptyNotes(BuildContext context, TextTheme textTheme) {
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
              context.tr('konseling_catatan_kosong_judul'),
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('konseling_catatan_kosong_desc'),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
