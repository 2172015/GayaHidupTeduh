/// Halaman utama daftar diary pada fitur Me & My Everyday Story.
library;

import 'package:flutter/material.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/diary.dart';
import '../../services/diary_service.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/navigation/bottom_navigation_bar.dart';
import '../../widgets/sections/default_hero_section.dart';
import 'diary_archive_screen.dart';
import 'diary_detail_screen.dart';
import 'diary_form_screen.dart';
import 'widgets/diary_item_section.dart';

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

/// Layar tab kedua yang menampilkan daftar halaman cerita pada bulan berjalan.
class DiaryScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data diary.
  final DiaryService? diaryService;

  const DiaryScreen({super.key, this.userId = '278392', this.diaryService});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  static const double _collapseDistance = 175.0;

  late final DiaryService _diaryService;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<Diary> _currentMonthDiaries = [];
  int _archivedCount = 0;
  String _searchQuery = '';
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _diaryService = widget.diaryService ?? MockDiaryService();
    _scrollController.addListener(_onScroll);
    _loadDiaries();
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

  Future<void> _loadDiaries({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() => _isLoading = true);
    }
    final allDiaries = await _diaryService.getDiaries(widget.userId);

    final thisMonth = allDiaries.where((d) => d.isCurrentMonth).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final archivedTotal = allDiaries.where((d) => !d.isCurrentMonth).length;

    if (!mounted) return;
    setState(() {
      _currentMonthDiaries = thisMonth;
      _archivedCount = archivedTotal;
      _isLoading = false;
    });
  }

  List<Diary> get _filteredDiaries {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _currentMonthDiaries;
    return _currentMonthDiaries
        .where((d) => d.title.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _openCreatePage() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            DiaryFormScreen(userId: widget.userId, diaryService: _diaryService),
      ),
    );
    if (created == true) _loadDiaries(showFullLoader: false);
  }

  Future<void> _openArchivePage() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => DiaryArchiveScreen(
          userId: widget.userId,
          diaryService: _diaryService,
        ),
      ),
    );
    if (changed == true) _loadDiaries(showFullLoader: false);
  }

  Future<void> _openDetailPage(Diary diary) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            DiaryDetailScreen(diary: diary, diaryService: _diaryService),
      ),
    );
    if (changed == true) _loadDiaries(showFullLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredDiaries;

    return TeduhScaffold(
      useGradient: false,
      safeAreaTop: false,
      bottomNavigationBar: TeduhBottomNav(
        currentIndex: 1,
        onTap: (index) => AppNavigator.onBottomNavTapped(
          context,
          currentIndex: 1,
          targetIndex: index,
        ),
      ),
      body: Column(
        children: [
          // Header Forest Green
          TeduhScrollHeader(
            title: 'Me & My Everyday Story',
            scrollProgress: _scrollProgress,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
            actions: [
              TeduhHeaderCircleButton(
                icon: Icons.add_rounded,
                iconColor: AppColors.forestGreen,
                backgroundColor: AppColors.sageGreen,
                tooltip: 'New Page',
                iconSize: 22,
                onPressed: _openCreatePage,
              ),
            ],
          ),

          // Konten Utama Scrollable dengan Pull-to-Refresh
          Expanded(
            child: Stack(
              children: [
                // Latar belakang cadangan agar area tarik atas tetap forestGreen & bawah warmIvory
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
                        onRefresh: () => _loadDiaries(showFullLoader: false),
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: ClampingScrollPhysics(),
                          ),
                          slivers: [
                            // Zona 1 (Forest Green): Hero Section Seragam dengan Tombol New Page
                            SliverToBoxAdapter(
                              child: ColoredBox(
                                color: AppColors.forestGreen,
                                child: TeduhScrollFadeSection(
                                  scrollProgress: _scrollProgress,
                                  child: DefaultHeroSection(
                                    backgroundColor: AppColors.forestGreen,
                                    title: 'Me & My Everyday Story',
                                    titleStyle: textTheme.displaySmall,
                                    subtitle: 'Setiap cerita membimbingmu\nmelalui 5 aspek kehidupan',
                                    extraContent: SizedBox(
                                      width: double.infinity,
                                      height: 46,
                                      child: ElevatedButton(
                                        onPressed: _openCreatePage,
                                        child: const Text('New Page'),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Zona 2 (Warm Ivory): Search, Arsip, Label Bulan & Daftar Cerita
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
                                    bottom: 24,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Baris Search Bar & Tombol Arsip
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          24,
                                          0,
                                          24,
                                          16,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: _searchController,
                                                onChanged: (value) => setState(
                                                  () => _searchQuery = value,
                                                ),
                                                style: textTheme.bodyMedium,
                                                decoration: InputDecoration(
                                                  hintText: 'Cari cerita...',
                                                  hintStyle: textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        color:
                                                            AppColors.mutedText,
                                                      ),
                                                  prefixIcon: const Icon(
                                                    Icons.search_rounded,
                                                    color:
                                                        AppColors.forestGreen,
                                                    size: 20,
                                                  ),
                                                  suffixIcon:
                                                      _searchQuery.isNotEmpty
                                                      ? IconButton(
                                                          tooltip:
                                                              'Hapus pencarian',
                                                          icon: const Icon(
                                                            Icons.close_rounded,
                                                            color: AppColors
                                                                .mutedText,
                                                            size: 18,
                                                          ),
                                                          onPressed: () {
                                                            _searchController
                                                                .clear();
                                                            setState(
                                                              () =>
                                                                  _searchQuery =
                                                                      '',
                                                            );
                                                          },
                                                        )
                                                      : null,
                                                  filled: true,
                                                  fillColor:
                                                      AppColors.pureWhite,
                                                  isDense: true,
                                                  contentPadding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 11,
                                                      ),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          18,
                                                        ),
                                                    borderSide: BorderSide(
                                                      color: AppColors
                                                          .forestGreen
                                                          .withValues(
                                                            alpha: 0.25,
                                                          ),
                                                    ),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              18,
                                                            ),
                                                        borderSide: BorderSide(
                                                          color: AppColors
                                                              .forestGreen
                                                              .withValues(
                                                                alpha: 0.25,
                                                              ),
                                                        ),
                                                      ),
                                                  focusedBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              18,
                                                            ),
                                                        borderSide:
                                                            const BorderSide(
                                                              color: AppColors
                                                                  .forestGreen,
                                                              width: 1.4,
                                                            ),
                                                      ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            OutlinedButton.icon(
                                              onPressed: _openArchivePage,
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    AppColors.forestGreen,
                                                backgroundColor:
                                                    AppColors.pureWhite,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 11,
                                                    ),
                                                side: BorderSide(
                                                  color: AppColors.forestGreen
                                                      .withValues(alpha: 0.25),
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.archive_outlined,
                                                size: 18,
                                              ),
                                              label: Text(
                                                _archivedCount > 0
                                                    ? 'Arsip ($_archivedCount)'
                                                    : 'Arsip',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.forestGreen,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Label Bulan Berjalan (di luar Hero Section)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          24,
                                          0,
                                          24,
                                          10,
                                        ),
                                        child: Text(
                                          Diary.currentMonthYearLabel,
                                          style: textTheme.titleMedium,
                                        ),
                                      ),
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: AppColors.forestGreen.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),

                                      // Daftar Cerita Bulan Ini
                                      if (_isLoading)
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 48,
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.forestGreen,
                                            ),
                                          ),
                                        )
                                      else if (filtered.isEmpty)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 40,
                                          ),
                                          child: Center(
                                            child: Column(
                                              children: [
                                                const Icon(
                                                  Icons.auto_stories_outlined,
                                                  size: 42,
                                                  color: AppColors.forestGreen,
                                                ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  _currentMonthDiaries.isEmpty
                                                      ? 'Belum ada cerita di ${Diary.currentMonthYearLabel}'
                                                      : 'Cerita tidak ditemukan',
                                                  textAlign: TextAlign.center,
                                                  style: textTheme.titleMedium,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  _currentMonthDiaries.isEmpty
                                                      ? 'Ketuk tombol "New Page" di atas untuk menulis hari ini, atau buka "Arsip" untuk cerita bulan sebelumnya.'
                                                      : 'Coba gunakan kata kunci pencarian lain.',
                                                  textAlign: TextAlign.center,
                                                  style: textTheme.bodyMedium,
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      else
                                        ...filtered.map(
                                          (diary) => DiaryItemSection(
                                            diary: diary,
                                            onTap: () => _openDetailPage(diary),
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
}
