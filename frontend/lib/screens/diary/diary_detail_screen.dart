/// Halaman detail baca untuk satu halaman cerita diary.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/diary/diary.dart';
import '../../models/diary/diary_detail.dart';
import '../../services/diary_service.dart';
import '../../widgets/display/pill.dart';
import '../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_hero_section.dart';
import 'client/diary_form_screen.dart';
import 'widgets/diary_aspect_section.dart';

/// Layar tampilan baca untuk melihat seluruh isi refleksi pada satu [Diary].
class DiaryDetailScreen extends StatefulWidget {
  /// Data halaman diary yang sedang dibuka.
  final Diary diary;

  /// Layanan data diary untuk aksi pembaruan dan penghapusan.
  final DiaryService diaryService;

  /// Jika `true` (misalnya dibuka dari POV Counselor), tombol edit & hapus disembunyikan.
  final bool isReadOnly;

  const DiaryDetailScreen({
    super.key,
    required this.diary,
    required this.diaryService,
    this.isReadOnly = false,
  });

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  static const double _collapseDistance = 135.0;

  final ScrollController _scrollController = ScrollController();

  late Diary _currentDiary;
  double _scrollProgress = 0.0;
  bool _hasUpdated = false;
  bool _isDeleting = false;

  bool get _canModify => !widget.isReadOnly && _currentDiary.canEdit;

  @override
  void initState() {
    super.initState();
    _currentDiary = widget.diary;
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

  Future<void> _goToEdit() async {
    if (widget.isReadOnly) return;

    if (!_currentDiary.canEdit) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Batas waktu penyuntingan (23:59 di hari pembuatan) telah berakhir.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final updatedDiary = await Navigator.push<Diary>(
      context,
      MaterialPageRoute<Diary>(
        builder: (_) => DiaryFormScreen(
          userId: _currentDiary.userId,
          diaryService: widget.diaryService,
          existingDiary: _currentDiary,
        ),
      ),
    );

    if (updatedDiary != null && mounted) {
      setState(() {
        _currentDiary = updatedDiary;
        _hasUpdated = true;
      });
    }
  }

  Future<void> _confirmAndDelete() async {
    if (widget.isReadOnly) return;

    if (!_currentDiary.canEdit) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Batas waktu penghapusan (23:59 di hari pembuatan) telah berakhir.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Hapus Cerita Ini?',
      message:
          'Halaman "${_currentDiary.title}" akan dihapus dari daftar ceritamu.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );

    if (confirmed) {
      setState(() => _isDeleting = true);
      await widget.diaryService.deleteDiary(_currentDiary.diaryId);
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canModify = _canModify;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final indexedDetails = _currentDiary.details.asMap().entries.toList();
    final filledEntries = <MapEntry<int, DiaryDetail>>[];
    final emptyEntries = <MapEntry<int, DiaryDetail>>[];

    for (final entry in indexedDetails) {
      if (entry.value.isFilled) {
        filledEntries.add(entry);
      } else {
        emptyEntries.add(entry);
      }
    }

    final orderedEntries = [...filledEntries, ...emptyEntries];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _hasUpdated);
      },
      child: TeduhLoadingOverlay(
        isLoading: _isDeleting,
        message: 'Menghapus cerita...',
        child: TeduhScaffold(
          useGradient: false,
          safeAreaTop: false,
          bottomActionBar: canModify
              ? TeduhBottomActionBar.outlined(
                  label: 'Edit My Story',
                  onPressed: _goToEdit,
                )
              : null,
          body: Column(
            children: [
              TeduhScrollHeader(
                title: _currentDiary.title,
                scrollProgress: _scrollProgress,
                showBackButton: true,
                onBackPressed: () => Navigator.pop(context, _hasUpdated),
                initialBackgroundColor: AppColors.forestGreen,
                scrolledBackgroundColor: AppColors.forestGreen,
                fadeActionsWithScroll: true,
                actions: !canModify
                    ? const []
                    : [
                        TeduhHeaderCircleButton(
                          icon: Icons.delete_outline_rounded,
                          iconColor: const Color(0xFFFFB4AB),
                          backgroundColor: const Color(0xFFFFB4AB)
                              .withValues(alpha: 0.20),
                          tooltip: 'Hapus Diary',
                          onPressed: _isDeleting ? null : _confirmAndDelete,
                        ),
                      ],
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverToBoxAdapter(
                          child: ColoredBox(
                            color: AppColors.forestGreen,
                            child: TeduhScrollFadeSection(
                              scrollProgress: _scrollProgress,
                              child: DefaultHeroSection(
                                backgroundColor: AppColors.forestGreen,
                                title: _currentDiary.title,
                                metadataItems: [
                                  TeduhMetaItem(
                                    icon: Icons.calendar_today_outlined,
                                    label: _currentDiary.formattedCreatedDate,
                                  ),
                                  TeduhMetaItem(
                                    icon: Icons.update_rounded,
                                    label:
                                        'Diperbarui ${_currentDiary.formattedUpdatedDate}',
                                  ),
                                ],
                                statusPills: [
                                  Pill(
                                    icon: Icons.check_circle_outline_rounded,
                                    label:
                                        '${filledEntries.length}/${indexedDetails.length} Aspek Terisi',
                                    backgroundColor: filledEntries.isNotEmpty
                                        ? AppColors.sand
                                        : AppColors.pureWhite.withValues(
                                            alpha: 0.16,
                                          ),
                                    foregroundColor: filledEntries.isNotEmpty
                                        ? AppColors.bodyText
                                        : AppColors.pureWhite,
                                  ),
                                  if (!widget.isReadOnly)
                                    Pill(
                                      icon: canModify
                                          ? Icons.edit_outlined
                                          : Icons.lock_clock_outlined,
                                      label: canModify
                                          ? 'Dapat Diedit s.d. 23:59'
                                          : 'Terkunci',
                                      backgroundColor: canModify
                                          ? AppColors.sageGreen
                                          : AppColors.pureWhite.withValues(
                                              alpha: 0.16,
                                            ),
                                      foregroundColor: canModify
                                          ? AppColors.forestGreen
                                          : AppColors.offWhite,
                                    ),
                                ],
                                trailingAction: !canModify
                                    ? null
                                    : TeduhHeaderCircleButton(
                                        icon: Icons.delete_outline_rounded,
                                        iconColor: const Color(0xFFFFB4AB),
                                        backgroundColor: const Color(0xFFFFB4AB)
                                            .withValues(alpha: 0.18),
                                        tooltip: 'Hapus Diary',
                                        size: 42,
                                        iconSize: 21,
                                        onPressed: _isDeleting
                                            ? null
                                            : _confirmAndDelete,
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
                              padding: EdgeInsets.only(
                                bottom: 24 + (canModify ? 0 : bottomInset),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: orderedEntries.map((entry) {
                                  final detail = entry.value;
                                  return DiaryAspectSection(
                                    aspect: detail.aspect,
                                    isReadOnly: true,
                                    readOnlyText: detail.content,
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
        ),
      ),
    );
  }
}
