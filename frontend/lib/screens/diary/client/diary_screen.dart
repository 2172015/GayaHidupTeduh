/// Halaman utama Diary pada fitur Me & My Everyday Story (fokus buat & edit diary hari ini).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_clock.dart';
import '../../../core/utils/diary_draft_storage.dart';
import '../../../models/diary/diary.dart';
import '../../../models/diary/diary_aspect.dart';
import '../../../services/diary_service.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/navigation/bottom_navigation_bar.dart';
import '../widgets/diary_aspect_section.dart';
import 'diary_archive_screen.dart';

/// Layar tab kedua yang langsung berfokus pada pembuatan atau penyuntingan
/// diary hari ini, dengan tombol Arsip & Simpan yang selalu mudah diakses di header.
class DiaryScreen extends StatefulWidget {
  final String userId;
  final DiaryService? diaryService;

  const DiaryScreen({super.key, this.userId = '278392', this.diaryService});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  static const int _maxTitleLength = 80;
  static const double _collapseDistance = 135.0;

  late final DiaryService _diaryService;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _titleController = TextEditingController();
  final Map<String, TextEditingController> _aspectControllers = {};
  final Set<String> _filledAspectIds = {};
  Timer? _draftSaveDebounce;

  // Snapshot tersimpan terakhir di database untuk mendeteksi perubahan belum tersimpan
  String _savedTitleSnapshot = '';
  Map<String, String> _savedContentsSnapshot = {};

  Diary? _todayDiary;
  List<DiaryAspect> _aspects = [];
  DateTime _lastClockDay = AppClock.today();
  double _scrollProgress = 0.0;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;
  bool _suppressDraftListeners = false;

  bool get _isEditingToday => _todayDiary != null;

  @override
  void initState() {
    super.initState();
    _diaryService = widget.diaryService ?? SupabaseDiaryService();
    _scrollController.addListener(_onScroll);
    _titleController.addListener(_onTitleChanged);
    AppClock.instance.addListener(_onClockChanged);
    _loadTodayDiary();
  }

  void _onClockChanged() {
    if (!mounted) return;
    final currentDay = AppClock.today();
    if (!_isSameDay(currentDay, _lastClockDay)) {
      _lastClockDay = currentDay;
      _loadTodayDiary();
    }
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

  void _onTitleChanged() {
    if (_suppressDraftListeners) return;
    final dirtyChanged = _recalculateDirtyFlag();
    _scheduleDraftSave();
    if (dirtyChanged || _scrollProgress > 0.2) {
      if (mounted) setState(() {});
    }
  }

  void _scheduleDraftSave() {
    _draftSaveDebounce?.cancel();
    _draftSaveDebounce = Timer(const Duration(milliseconds: 400), () {
      _persistDraftNow();
    });
  }

  Future<void> _persistDraftNow() async {
    _draftSaveDebounce?.cancel();
    if (widget.userId.trim().isEmpty || _isLoading) return;

    if (!_computeIsDirty()) {
      await DiaryDraftStorage.clear(widget.userId, AppClock.today());
      return;
    }

    final draftAspects = <String, String>{};
    for (final aspect in _aspects) {
      final current = _aspectControllers[aspect.aspectId]?.text ?? '';
      final saved = _savedContentsSnapshot[aspect.aspectId] ?? '';
      if (current.trim() != saved && current.trim().isNotEmpty) {
        draftAspects[aspect.aspectId] = current;
      }
    }

    final currentTitle = _titleController.text;
    final draftTitle = currentTitle.trim() != _savedTitleSnapshot
        ? currentTitle
        : '';

    await DiaryDraftStorage.save(
      userId: widget.userId,
      date: AppClock.today(),
      title: draftTitle,
      aspectContents: draftAspects,
    );
  }

  bool _computeIsDirty() {
    if (_titleController.text.trim() != _savedTitleSnapshot) {
      return true;
    }
    for (final aspect in _aspects) {
      final current = _aspectControllers[aspect.aspectId]?.text.trim() ?? '';
      final saved = _savedContentsSnapshot[aspect.aspectId] ?? '';
      if (current != saved) {
        return true;
      }
    }
    return false;
  }

  bool _recalculateDirtyFlag() {
    final nextDirty = _computeIsDirty();
    if (nextDirty != _hasUnsavedChanges) {
      _hasUnsavedChanges = nextDirty;
      return true;
    }
    return false;
  }

  void _captureSavedSnapshotFromValues({
    required String title,
    required Map<String, String> contents,
  }) {
    _savedTitleSnapshot = title.trim();
    _savedContentsSnapshot = Map<String, String>.from(contents);
    _hasUnsavedChanges = _computeIsDirty();
  }

  void _captureSavedSnapshot() {
    _savedTitleSnapshot = _titleController.text.trim();
    _savedContentsSnapshot = {
      for (final aspect in _aspects)
        aspect.aspectId: _aspectControllers[aspect.aspectId]?.text.trim() ?? '',
    };
    _hasUnsavedChanges = false;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  void _clearAspectControllers() {
    for (final ctrl in _aspectControllers.values) {
      ctrl.dispose();
    }
    _aspectControllers.clear();
    _filledAspectIds.clear();
  }

  void _attachAspectListener(
    String aspectId,
    TextEditingController controller,
  ) {
    if (controller.text.trim().isNotEmpty) {
      _filledAspectIds.add(aspectId);
    }
    controller.addListener(() {
      if (_suppressDraftListeners) return;
      final hasText = controller.text.trim().isNotEmpty;
      final wasFilled = _filledAspectIds.contains(aspectId);
      final dirtyChanged = _recalculateDirtyFlag();
      _scheduleDraftSave();

      if ((hasText != wasFilled || dirtyChanged) && mounted) {
        setState(() {
          if (hasText) {
            _filledAspectIds.add(aspectId);
          } else {
            _filledAspectIds.remove(aspectId);
          }
        });
      }
    });
  }

  Future<void> _loadTodayDiary() async {
    setState(() => _isLoading = true);

    try {
      final now = AppClock.now();
      _lastClockDay = DateTime(now.year, now.month, now.day);
      final (allDiaries, savedDraft) = await (
        _diaryService.getDiaries(widget.userId),
        DiaryDraftStorage.load(widget.userId, now),
      ).wait;

      final todayMatches =
          allDiaries.where((d) => _isSameDay(d.createdAt, now)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final existingToday = todayMatches.firstOrNull;
      final loadedAspects = existingToday != null
          ? existingToday.details.map((d) => d.aspect).toList()
          : await _diaryService.getFormAspects();

      if (!mounted) return;

      _suppressDraftListeners = true;
      _clearAspectControllers();

      final dbContents = <String, String>{};
      String dbTitle = '';

      if (existingToday != null) {
        dbTitle = existingToday.title.trim();
        final draftTitle = savedDraft?.title.trim() ?? '';
        _titleController.text = draftTitle.isNotEmpty
            ? savedDraft!.title
            : existingToday.title;

        for (final detail in existingToday.details) {
          final savedText = detail.content?.trim() ?? '';
          dbContents[detail.aspectId] = savedText;
          final draftText = savedDraft?.aspectContents[detail.aspectId];
          final initialText = (draftText != null && draftText.trim().isNotEmpty)
              ? draftText
              : (detail.content ?? '');

          final ctrl = TextEditingController(text: initialText);
          _aspectControllers[detail.aspectId] = ctrl;
          _attachAspectListener(detail.aspectId, ctrl);
        }
      } else {
        _titleController.text = savedDraft?.title ?? '';
        for (final aspect in loadedAspects) {
          dbContents[aspect.aspectId] = '';
          final initialText = savedDraft?.aspectContents[aspect.aspectId] ?? '';
          final ctrl = TextEditingController(text: initialText);
          _aspectControllers[aspect.aspectId] = ctrl;
          _attachAspectListener(aspect.aspectId, ctrl);
        }
      }

      _suppressDraftListeners = false;

      setState(() {
        _todayDiary = existingToday;
        _aspects = loadedAspects;
        _captureSavedSnapshotFromValues(title: dbTitle, contents: dbContents);
        _isLoading = false;
      });
    } catch (e) {
      _suppressDraftListeners = false;
      debugPrint('DiaryScreen load error: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    AppClock.instance.removeListener(_onClockChanged);
    _draftSaveDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    _clearAspectControllers();
    super.dispose();
  }

  Future<void> _openArchivePage() async {
    await _persistDraftNow();
    if (!mounted) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => DiaryArchiveScreen(
          userId: widget.userId,
          diaryService: _diaryService,
        ),
      ),
    );
    if (changed == true) {
      await _loadTodayDiary();
    }
  }

  Future<void> _saveDiary() async {
    FocusScope.of(context).unfocus();

    if (_isEditingToday && !_todayDiary!.canEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('diary_galat_batas_edit')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('diary_galat_judul_kosong')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Guard minimal karakter per aspek yang mulai diisi
    final minChars = DiaryService.minCharsPerAspect;
    int validFilledCount = 0;
    for (final aspect in _aspects) {
      final text = _aspectControllers[aspect.aspectId]?.text.trim() ?? '';
      if (text.isEmpty) continue;
      if (text.length < minChars) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'diary_guard_galat_simpan',
                params: {'aspect': aspect.title, 'min': minChars},
              ),
            ),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
      validFilledCount += 1;
    }

    if (!_isEditingToday && validFilledCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('diary_guard_kosong_simpan', params: {'min': minChars}),
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditingToday) {
        final now = AppClock.now();
        final existing = _todayDiary!;
        final updatedDetails = existing.details.map((detail) {
          final rawText = _aspectControllers[detail.aspectId]?.text.trim();
          final isEmptyText = rawText == null || rawText.isEmpty;
          return detail.copyWith(
            content: isEmptyText ? null : rawText,
            clearContent: isEmptyText,
            updatedAt: now,
          );
        }).toList();

        final updated = await _diaryService.updateDiary(
          existing.copyWith(
            title: title,
            details: updatedDetails,
            updatedAt: now,
          ),
        );
        await DiaryDraftStorage.clear(widget.userId, AppClock.today());
        if (!mounted) return;
        setState(() {
          _todayDiary = updated;
          _captureSavedSnapshot();
          _isSaving = false;
        });
      } else {
        final contentMap = <String, String>{
          for (final aspect in _aspects)
            aspect.aspectId: _aspectControllers[aspect.aspectId]?.text ?? '',
        };

        final created = await _diaryService.createDiary(
          userId: widget.userId,
          title: title,
          aspects: _aspects,
          aspectContents: contentMap,
        );
        await DiaryDraftStorage.clear(widget.userId, AppClock.today());
        if (!mounted) return;
        setState(() {
          _todayDiary = created;
          _captureSavedSnapshot();
          _isSaving = false;
        });
      }

      final snackKey = validFilledCount >= DiaryService.minAspectsForAiSummary
          ? 'diary_sukses_simpan'
          : 'diary_sukses_simpan_min_aspek';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(snackKey)),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Widget _buildUnfilledAspectsRow(List<DiaryAspect> unfilledAspects) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(unfilledAspects.length, (index) {
          final aspect = unfilledAspects[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == unfilledAspects.length - 1 ? 0 : 6,
            ),
            child: Pill(
              label: aspect.shortLabel,
              backgroundColor: AppColors.pureWhite.withValues(alpha: 0.14),
              foregroundColor: AppColors.pureWhite,
              borderColor: AppColors.pureWhite.withValues(alpha: 0.25),
              borderRadius: 12,
              fontSize: 11,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final modeHeadline = context.tr(
      _isEditingToday ? 'diary_judul_edit' : 'diary_judul_baru',
    );
    final collapsedTitle = _titleController.text.trim().isEmpty
        ? modeHeadline
        : _titleController.text.trim();
    final unfilledAspects = _aspects
        .where((aspect) => !_filledAspectIds.contains(aspect.aspectId))
        .toList();

    final showHeaderSave = !_isLoading && _aspects.isNotEmpty;
    final isSaveReady = !_isEditingToday || _hasUnsavedChanges;

    return TeduhLoadingOverlay(
      isLoading: _isSaving,
      message: context.tr(
        _isEditingToday ? 'diary_loading_ubah' : 'diary_loading_simpan',
      ),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomNavigationBar: TeduhBottomNav(
          currentIndex: 1,
          onTap: (index) async {
            if (index != 1) {
              await _persistDraftNow();
            }
            if (!context.mounted) return;
            AppNavigator.onBottomNavTapped(
              context,
              currentIndex: 1,
              targetIndex: index,
            );
          },
        ),
        body: Column(
          children: [
            TeduhScrollHeader(
              title: collapsedTitle,
              scrollProgress: _scrollProgress,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
              fadeActionsWithScroll: false,
              actions: [
                Pill(
                  icon: Icons.archive_outlined,
                  label: context.tr('diary_tombol_arsip'),
                  backgroundColor: AppColors.pureWhite.withValues(alpha: 0.16),
                  foregroundColor: AppColors.pureWhite,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onTap: _openArchivePage,
                ),
                if (showHeaderSave)
                  Pill(
                    icon: isSaveReady
                        ? Icons.check_rounded
                        : Icons.cloud_done_outlined,
                    label: context.tr(
                      isSaveReady
                          ? 'diary_tombol_simpan_ringkas'
                          : 'diary_status_tersimpan',
                    ),
                    backgroundColor: isSaveReady
                        ? AppColors.sageGreen
                        : AppColors.pureWhite.withValues(alpha: 0.12),
                    foregroundColor: isSaveReady
                        ? AppColors.forestGreen
                        : AppColors.softMint,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    animate: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    onTap: (_isSaving || !isSaveReady) ? null : _saveDiary,
                  ),
              ],
            ),

            Expanded(
              child: _isLoading
                  ? const ColoredBox(
                      color: AppColors.warmIvory,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      ),
                    )
                  : ColoredBox(
                      color: AppColors.forestGreen,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return CustomScrollView(
                            controller: _scrollController,
                            physics: const ClampingScrollPhysics(),
                            slivers: [
                              // Zona 1 (Forest Green): New/Edit Diary, Page Title & Aspek Belum Terisi
                              SliverToBoxAdapter(
                                child: ColoredBox(
                                  color: AppColors.forestGreen,
                                  child: TeduhScrollFadeSection(
                                    scrollProgress: _scrollProgress,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 4,
                                        bottom: 22,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  modeHeadline,
                                                  style: textTheme
                                                      .headlineMedium
                                                      ?.copyWith(
                                                        color:
                                                            AppColors.pureWhite,
                                                      ),
                                                ),
                                                const SizedBox(height: 6),
                                                Theme(
                                                  data: Theme.of(context).copyWith(
                                                    textSelectionTheme:
                                                        TextSelectionThemeData(
                                                          cursorColor: AppColors
                                                              .sageGreen,
                                                          selectionHandleColor:
                                                              AppColors
                                                                  .sageGreen,
                                                          selectionColor:
                                                              AppColors
                                                                  .sageGreen
                                                                  .withValues(
                                                                    alpha: 0.35,
                                                                  ),
                                                        ),
                                                  ),
                                                  child: TextField(
                                                    controller:
                                                        _titleController,
                                                    maxLength: _maxTitleLength,
                                                    cursorColor:
                                                        AppColors.sageGreen,
                                                    textCapitalization:
                                                        TextCapitalization
                                                            .sentences,
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: AppColors
                                                              .pureWhite,
                                                        ),
                                                    buildCounter:
                                                        (
                                                          context, {
                                                          required currentLength,
                                                          required isFocused,
                                                          required maxLength,
                                                        }) {
                                                          final limit =
                                                              maxLength ??
                                                              _maxTitleLength;
                                                          final isNearLimit =
                                                              currentLength >=
                                                              (limit * 0.9);
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  top: 4,
                                                                ),
                                                            child: Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child: Text(
                                                                '$currentLength/$limit',
                                                                style: textTheme.labelSmall?.copyWith(
                                                                  fontWeight:
                                                                      isNearLimit
                                                                      ? FontWeight
                                                                            .w600
                                                                      : FontWeight
                                                                            .w400,
                                                                  color:
                                                                      isNearLimit
                                                                      ? const Color(
                                                                          0xFFFFB4AB,
                                                                        )
                                                                      : AppColors
                                                                            .pureWhite
                                                                            .withValues(
                                                                              alpha: 0.7,
                                                                            ),
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                    decoration: InputDecoration(
                                                      hintText: context.tr(
                                                        'diary_hint_judul',
                                                      ),
                                                      hintStyle: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: AppColors
                                                                .pureWhite
                                                                .withValues(
                                                                  alpha: 0.45,
                                                                ),
                                                          ),
                                                      filled: false,
                                                      contentPadding:
                                                          const EdgeInsets.only(
                                                            bottom: 8,
                                                          ),
                                                      border: UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                          color: AppColors
                                                              .pureWhite
                                                              .withValues(
                                                                alpha: 0.35,
                                                              ),
                                                        ),
                                                      ),
                                                      enabledBorder:
                                                          UnderlineInputBorder(
                                                            borderSide: BorderSide(
                                                              color: AppColors
                                                                  .pureWhite
                                                                  .withValues(
                                                                    alpha: 0.35,
                                                                  ),
                                                            ),
                                                          ),
                                                      focusedBorder:
                                                          const UnderlineInputBorder(
                                                            borderSide: BorderSide(
                                                              color: AppColors
                                                                  .sageGreen,
                                                              width: 1.6,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                if (unfilledAspects.isNotEmpty)
                                                  Text(
                                                    context.tr(
                                                      'diary_aspek_belum_terisi',
                                                    ),
                                                    style: textTheme.labelMedium
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .offWhite
                                                              .withValues(
                                                                alpha: 0.85,
                                                              ),
                                                        ),
                                                  )
                                                else if (_aspects.isNotEmpty)
                                                  Pill(
                                                    icon: Icons
                                                        .check_circle_outline_rounded,
                                                    label: context.tr(
                                                      'diary_semua_aspek_terisi',
                                                    ),
                                                    backgroundColor:
                                                        AppColors.sageGreen,
                                                    foregroundColor:
                                                        AppColors.forestGreen,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 6,
                                                        ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          if (unfilledAspects.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            _buildUnfilledAspectsRow(
                                              unfilledAspects,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Zona 2 (Warm Ivory): Lembar Penulisan Aspek + Tombol Simpan
                              SliverToBoxAdapter(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Container(
                                    width: double.infinity,
                                    color: AppColors.warmIvory,
                                    padding: const EdgeInsets.only(bottom: 28),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: _aspects.isEmpty
                                          ? [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                      24,
                                                      48,
                                                      24,
                                                      24,
                                                    ),
                                                child: Center(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .auto_stories_outlined,
                                                        size: 40,
                                                        color: AppColors
                                                            .forestGreen,
                                                      ),
                                                      const SizedBox(
                                                        height: 12,
                                                      ),
                                                      Text(
                                                        context.tr(
                                                          'diary_aspek_gagal_muat',
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: textTheme
                                                            .titleMedium,
                                                      ),
                                                      const SizedBox(
                                                        height: 12,
                                                      ),
                                                      OutlinedButton.icon(
                                                        onPressed:
                                                            _loadTodayDiary,
                                                        icon: const Icon(
                                                          Icons.refresh_rounded,
                                                          size: 18,
                                                        ),
                                                        label: Text(
                                                          context.tr(
                                                            'umum_muat_ulang',
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ]
                                          : [
                                              ..._aspects.map((aspect) {
                                                final isFilled =
                                                    _filledAspectIds.contains(
                                                      aspect.aspectId,
                                                    );
                                                return DiaryAspectSection(
                                                  aspect: aspect,
                                                  isReadOnly: false,
                                                  isFilled: isFilled,
                                                  controller:
                                                      _aspectControllers[aspect
                                                          .aspectId],
                                                );
                                              }),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                      24,
                                                      20,
                                                      24,
                                                      4,
                                                    ),
                                                child: SizedBox(
                                                  width: double.infinity,
                                                  height: 48,
                                                  child: ElevatedButton(
                                                    onPressed:
                                                        (_isSaving ||
                                                            !isSaveReady)
                                                        ? null
                                                        : _saveDiary,
                                                    child: Text(
                                                      context.tr(
                                                        _isEditingToday
                                                            ? (isSaveReady
                                                                  ? 'diary_tombol_simpan_ubah'
                                                                  : 'diary_status_tersimpan')
                                                            : 'diary_tombol_simpan',
                                                      ),
                                                    ),
                                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}
