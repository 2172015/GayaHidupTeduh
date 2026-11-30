/// Halaman arsip untuk menelusuri cerita diary dari bulan-bulan sebelumnya.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../models/diary.dart';
import '../../services/diary_service.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import 'diary_detail_screen.dart';
import 'widgets/diary_item_section.dart';

/// Layar arsip yang menampilkan daftar [Diary] di luar bulan berjalan,
/// dilengkapi tombol kembali melingkar sejajar dengan pencarian judul dan filter bulan.
class DiaryArchiveScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data diary.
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

  List<Diary> _archivedDiaries = [];
  String? _selectedMonthKey;
  String _searchQuery = '';
  bool _isLoading = true;
  bool _hasChanged = false;

  @override
  void initState() {
    super.initState();
    _loadArchivedDiaries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadArchivedDiaries() async {
    setState(() => _isLoading = true);
    final allDiaries = await widget.diaryService.getDiaries(widget.userId);

    final archived = allDiaries.where((d) => !d.isCurrentMonth).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (!mounted) return;
    setState(() {
      _archivedDiaries = archived;
      if (_selectedMonthKey != null &&
          !archived.any((d) => d.monthYearKey == _selectedMonthKey)) {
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
      await _loadArchivedDiaries();
    }
  }

  /// Daftar pasangan `(monthYearKey, label ringkas bulan-tahun)` unik terurut terbaru.
  List<MapEntry<String, String>> get _availableMonths {
    final seen = <String, String>{};
    for (final diary in _archivedDiaries) {
      seen.putIfAbsent(diary.monthYearKey, () => diary.formattedShortMonthYear);
    }
    return seen.entries.toList();
  }

  String? get _selectedMonthLabel {
    if (_selectedMonthKey == null) return null;
    for (final entry in _availableMonths) {
      if (entry.key == _selectedMonthKey) return entry.value;
    }
    return null;
  }

  List<Diary> get _filteredDiaries {
    final query = _searchQuery.trim().toLowerCase();
    return _archivedDiaries.where((diary) {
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
                child: Text('Filter Bulan Arsip', style: textTheme.titleMedium),
              ),
              Divider(
                height: 1,
                color: AppColors.forestGreen.withValues(alpha: 0.12),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(
                  'Semua Bulan',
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
    final availableMonths = _availableMonths;
    final filtered = _filteredDiaries;
    final selectedMonthLabel = _selectedMonthLabel;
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
                      tooltip: 'Kembali',
                      iconSize: 18,
                      onPressed: () => Navigator.pop(context, _hasChanged),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        style: textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Cari arsip...',
                          hintStyle: textTheme.bodyMedium?.copyWith(
                            color: AppColors.mutedText,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.forestGreen,
                            size: 20,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Hapus pencarian',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: AppColors.mutedText,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.warmIvory,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.sageGreen,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (availableMonths.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _openMonthFilterSheet(availableMonths),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: selectedMonthLabel != null
                              ? AppColors.forestGreen
                              : AppColors.pureWhite,
                          backgroundColor: selectedMonthLabel != null
                              ? AppColors.sageGreen
                              : AppColors.pureWhite.withValues(alpha: 0.14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          side: BorderSide(
                            color: selectedMonthLabel != null
                                ? AppColors.sageGreen
                                : AppColors.pureWhite.withValues(alpha: 0.24),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                        ),
                        label: Text(
                          selectedMonthLabel ?? 'Bulan',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: selectedMonthLabel != null
                                ? AppColors.forestGreen
                                : AppColors.pureWhite,
                          ),
                        ),
                      ),
                    ],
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
                                  _archivedDiaries.isEmpty
                                      ? 'Belum ada cerita di arsip'
                                      : 'Cerita tidak ditemukan',
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _archivedDiaries.isEmpty
                                      ? 'Cerita dari bulan-bulan sebelumnya akan otomatis tersimpan di sini.'
                                      : 'Coba ubah kata kunci pencarian atau pilih bulan lain.',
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
                                    diary.formattedFullMonthYear,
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
