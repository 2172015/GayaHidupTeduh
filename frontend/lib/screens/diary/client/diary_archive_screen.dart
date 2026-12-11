/// Halaman arsip untuk menelusuri seluruh riwayat cerita diary.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/diary/diary.dart';
import '../../../services/diary_service.dart';
import '../../../widgets/inputs/search_filter_bar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../diary_detail_screen.dart';
import '../widgets/diary_item_section.dart';

/// Layar arsip yang menampilkan seluruh riwayat [Diary] pengguna,
/// dilengkapi pencarian judul dan filter bulan.
class DiaryArchiveScreen extends StatefulWidget {
  final String userId;
  final DiaryService diaryService;

  const DiaryArchiveScreen({
    super.key,
    required this.userId,
    required this.diaryService,
  });

  @override
  State<DiaryArchiveScreen> createState() => _DiaryArchiveScreenState();
}

class _DiaryArchiveScreenState extends State<DiaryArchiveScreen> {
  static const String _allMonthsSentinel = '__ALL_MONTHS__';

  final TextEditingController _searchController = TextEditingController();

  List<Diary> _allDiaries = [];
  String? _selectedMonthKey;
  String _searchQuery = '';
  bool _isLoading = true;
  bool _hasChanged = false;

  @override
  void initState() {
    super.initState();
    _loadAllDiaries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllDiaries() async {
    setState(() => _isLoading = true);
    final loaded = await widget.diaryService.getDiaries(widget.userId);
    final sorted = List<Diary>.from(loaded)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (!mounted) return;
    setState(() {
      _allDiaries = sorted;
      if (_selectedMonthKey != null &&
          !sorted.any((d) => d.monthYearKey == _selectedMonthKey)) {
        _selectedMonthKey = null;
      }
      _isLoading = false;
    });
  }

  Future<void> _openDetailPage(Diary diary) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            DiaryDetailScreen(diary: diary, diaryService: widget.diaryService),
      ),
    );
    if (changed == true) {
      _hasChanged = true;
      await _loadAllDiaries();
    }
  }

  List<MapEntry<String, String>> _buildAvailableMonths(BuildContext context) {
    final seen = <String, String>{};
    for (final diary in _allDiaries) {
      seen.putIfAbsent(
        diary.monthYearKey,
        () =>
            '${AppDateFormatter.monthShort(diary.createdAt.month, context: context)} ${diary.createdAt.year}',
      );
    }
    return seen.entries.toList();
  }

  String? _resolveSelectedMonthLabel(
    List<MapEntry<String, String>> availableMonths,
  ) {
    if (_selectedMonthKey == null) return null;
    for (final entry in availableMonths) {
      if (entry.key == _selectedMonthKey) return entry.value;
    }
    return null;
  }

  List<Diary> get _filteredDiaries {
    final query = _searchQuery.trim().toLowerCase();
    return _allDiaries.where((diary) {
      final matchesMonth =
          _selectedMonthKey == null || diary.monthYearKey == _selectedMonthKey;
      final matchesTitle =
          query.isEmpty || diary.title.toLowerCase().contains(query);
      return matchesMonth && matchesTitle;
    }).toList();
  }

  Future<void> _openMonthFilterSheet(
    List<MapEntry<String, String>> availableMonths,
  ) async {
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
                  sheetContext.tr('diary_arsip_filter_judul'),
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
                  sheetContext.tr('diary_arsip_semua_bulan'),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: _selectedMonthKey == null
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _selectedMonthKey == null
                        ? AppColors.forestGreen
                        : AppColors.bodyText,
                  ),
                ),
                trailing: _selectedMonthKey == null
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.forestGreen,
                      )
                    : null,
                onTap: () => Navigator.pop(sheetContext, _allMonthsSentinel),
              ),
              ...availableMonths.map((entry) {
                final isSelected = entry.key == _selectedMonthKey;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(
                    entry.value,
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
                  onTap: () => Navigator.pop(sheetContext, entry.key),
                );
              }),
            ],
          ),
        );
      },
    );

    if (!mounted || chosen == null) return;
    setState(() {
      _selectedMonthKey = chosen == _allMonthsSentinel ? null : chosen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final availableMonths = _buildAvailableMonths(context);
    final filtered = _filteredDiaries;
    final selectedMonthLabel = _resolveSelectedMonthLabel(availableMonths);
    final showMonthHeaders = _selectedMonthKey == null;
    final topInset = MediaQuery.paddingOf(context).top;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _hasChanged);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: TeduhScaffold(
          useGradient: false,
          safeAreaTop: false,
          body: Column(
            children: [
              // Header Forest Green: Tombol Back Melingkar, Search Bar & Filter Bulan
              Container(
                width: double.infinity,
                color: AppColors.forestGreen,
                padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 14),
                child: Row(
                  children: [
                    TeduhHeaderCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconColor: AppColors.pureWhite,
                      backgroundColor: AppColors.pureWhite.withValues(
                        alpha: 0.14,
                      ),
                      tooltip: context.tr('diary_arsip_kembali'),
                      iconSize: 18,
                      onPressed: () => Navigator.pop(context, _hasChanged),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SearchFilterBar(
                        controller: _searchController,
                        query: _searchQuery,
                        hintText: context.tr('diary_arsip_hint_cari'),
                        darkSurface: true,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        withFilterButton: availableMonths.isNotEmpty,
                        isFilterActive: selectedMonthLabel != null,
                        filterLabel:
                            selectedMonthLabel ??
                            context.tr('diary_arsip_bulan'),
                        filterIcon: Icons.calendar_month_outlined,
                        onFilterPressed: () =>
                            _openMonthFilterSheet(availableMonths),
                      ),
                    ),
                  ],
                ),
              ),

              // Daftar Arsip di Atas Lembar Warm Ivory
              Expanded(
                child: ColoredBox(
                  color: AppColors.warmIvory,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.forestGreen,
                          ),
                        )
                      : filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 48,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 42,
                                  color: AppColors.forestGreen,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _allDiaries.isEmpty
                                      ? context.tr('diary_arsip_kosong_judul')
                                      : context.tr(
                                          'diary_arsip_tidak_ditemukan',
                                        ),
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _allDiaries.isEmpty
                                      ? context.tr('diary_arsip_kosong_desc')
                                      : context.tr('diary_arsip_coba_lain'),
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.only(
                            bottom: 24 + MediaQuery.paddingOf(context).bottom,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final diary = filtered[index];
                            final isFirstOfMonth =
                                showMonthHeaders &&
                                (index == 0 ||
                                    diary.monthYearKey !=
                                        filtered[index - 1].monthYearKey);

                            final itemWidget = DiaryItemSection(
                              diary: diary,
                              onTap: () => _openDetailPage(diary),
                            );

                            if (!isFirstOfMonth) return itemWidget;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    24,
                                    index == 0 ? 18 : 24,
                                    24,
                                    10,
                                  ),
                                  child: Text(
                                    AppDateFormatter.formatMonthYear(
                                      diary.createdAt,
                                      context: context,
                                    ),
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
                                itemWidget,
                              ],
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
