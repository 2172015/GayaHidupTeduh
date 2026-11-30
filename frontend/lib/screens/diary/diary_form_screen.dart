/// Halaman formulir pembuatan dan penyuntingan halaman cerita diary.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/diary.dart';
import '../../models/diary_aspect.dart';
import '../../services/diary_service.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import 'widgets/diary_aspect_section.dart';

/// Layar formulir untuk membuat halaman [Diary] baru atau menyunting halaman lama.
class DiaryFormScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data diary.
  final DiaryService diaryService;

  /// Halaman diary lama jika layar dibuka dalam mode penyuntingan.
  final Diary? existingDiary;

  const DiaryFormScreen({
    super.key,
    required this.userId,
    required this.diaryService,
    this.existingDiary,
  });

  @override
  State<DiaryFormScreen> createState() => _DiaryFormScreenState();
}

class _DiaryFormScreenState extends State<DiaryFormScreen> {
  static const int _maxTitleLength = 80;
  static const double _collapseDistance = 135.0;

  final ScrollController _scrollController = ScrollController();
  final _titleController = TextEditingController();
  final Map<String, TextEditingController> _aspectControllers = {};
  final Set<String> _filledAspectIds = {};

  List<DiaryAspect> _aspects = [];
  double _scrollProgress = 0.0;
  bool _isLoadingAspects = true;
  bool _isSaving = false;

  bool get _isEditing => widget.existingDiary != null;
  String get _modeHeadline => _isEditing ? 'Edit Page' : 'New Page';

  String get _collapsedHeaderTitle {
    final pageTitle = _titleController.text.trim();
    if (pageTitle.isEmpty) return _modeHeadline;
    return pageTitle;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _titleController.addListener(_onTitleChanged);
    _initFormFields();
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
    if (_scrollProgress > 0.2) {
      setState(() {});
    }
  }

  void _attachAspectListener(
    String aspectId,
    TextEditingController controller,
  ) {
    if (controller.text.trim().isNotEmpty) {
      _filledAspectIds.add(aspectId);
    }
    controller.addListener(() {
      final hasText = controller.text.trim().isNotEmpty;
      final wasFilled = _filledAspectIds.contains(aspectId);
      if (hasText != wasFilled) {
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

  Future<void> _initFormFields() async {
    if (_isEditing) {
      final diary = widget.existingDiary!;
      _titleController.text = diary.title;
      final lockedAspects = <DiaryAspect>[];

      for (final detail in diary.details) {
        lockedAspects.add(detail.aspect);
        final ctrl = TextEditingController(text: detail.content ?? '');
        _aspectControllers[detail.aspectId] = ctrl;
        _attachAspectListener(detail.aspectId, ctrl);
      }

      if (!mounted) return;
      setState(() {
        _aspects = lockedAspects;
        _isLoadingAspects = false;
      });
    } else {
      final activeAspects = await widget.diaryService.getFormAspects();
      for (final aspect in activeAspects) {
        final ctrl = TextEditingController();
        _aspectControllers[aspect.aspectId] = ctrl;
        _attachAspectListener(aspect.aspectId, ctrl);
      }

      if (!mounted) return;
      setState(() {
        _aspects = activeAspects;
        _isLoadingAspects = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    for (final controller in _aspectControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveDiary() async {
    if (_isEditing && !widget.existingDiary!.canEdit) {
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

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul halaman cerita tidak boleh kosong.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    if (_isEditing) {
      final now = DateTime.now();
      final existing = widget.existingDiary!;
      final updatedDetails = existing.details.map((detail) {
        final rawText = _aspectControllers[detail.aspectId]?.text.trim();
        return detail.copyWith(
          content: (rawText == null || rawText.isEmpty) ? null : rawText,
          updatedAt: now,
        );
      }).toList();

      final updated = await widget.diaryService.updateDiary(
        existing.copyWith(
          title: title,
          details: updatedDetails,
          updatedAt: now,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, updated);
    } else {
      final contentMap = <String, String>{
        for (final aspect in _aspects)
          aspect.aspectId: _aspectControllers[aspect.aspectId]?.text ?? '',
      };

      await widget.diaryService.createDiary(
        userId: widget.userId,
        title: title,
        aspects: _aspects,
        aspectContents: contentMap,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isSaving,
      message: _isEditing ? 'Menyimpan perubahan...' : 'Menyimpan ceritamu...',
      child: TeduhScaffold(
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: _isEditing ? 'Save Changes' : 'Save My Story',
          isDisabled: _isSaving || _isLoadingAspects,
          onPressed: _saveDiary,
        ),
        body: Column(
          children: [
            // Header Forest Green
            TeduhScrollHeader(
              title: _collapsedHeaderTitle,
              scrollProgress: _scrollProgress,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),

            Expanded(
              child: _isLoadingAspects
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forestGreen,
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            // Zona 1 (Forest Green): New/Edit Page, Page Title & Indikator Progres
                            SliverToBoxAdapter(
                              child: ColoredBox(
                                color: AppColors.forestGreen,
                                child: TeduhScrollFadeSection(
                                  scrollProgress: _scrollProgress,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      4,
                                      24,
                                      22,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _modeHeadline,
                                          style: textTheme.headlineMedium
                                              ?.copyWith(
                                                color: AppColors.pureWhite,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        TextField(
                                          controller: _titleController,
                                          maxLength: _maxTitleLength,
                                          cursorColor: AppColors.sageGreen,
                                          textCapitalization:
                                              TextCapitalization.sentences,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.pureWhite,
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
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      '$currentLength/$limit',
                                                      style: textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            fontWeight:
                                                                isNearLimit
                                                                ? FontWeight
                                                                      .w600
                                                                : FontWeight
                                                                      .w400,
                                                            color: isNearLimit
                                                                ? const Color(
                                                                    0xFFFFB4AB,
                                                                  )
                                                                : AppColors
                                                                      .pureWhite
                                                                      .withValues(
                                                                        alpha:
                                                                            0.7,
                                                                      ),
                                                          ),
                                                    ),
                                                  ),
                                                );
                                              },
                                          decoration: InputDecoration(
                                            hintText: 'Page Title',
                                            hintStyle: textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                  color: AppColors.pureWhite
                                                      .withValues(alpha: 0.45),
                                                ),
                                            filled: false,
                                            contentPadding:
                                                const EdgeInsets.only(
                                                  bottom: 8,
                                                ),
                                            border: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.pureWhite
                                                    .withValues(alpha: 0.35),
                                              ),
                                            ),
                                            enabledBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                color: AppColors.pureWhite
                                                    .withValues(alpha: 0.35),
                                              ),
                                            ),
                                            focusedBorder:
                                                const UnderlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: AppColors.sageGreen,
                                                    width: 1.6,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),

                                        // Indikator Progres Pengisian Aspek
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Progres Refleksi',
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.pureWhite,
                                                  ),
                                            ),
                                            Text(
                                              '${_filledAspectIds.length}/${_aspects.length} Terisi',
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.sageGreen,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        _buildProgressPillsRow(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Zona 2 (Warm Ivory): Lembar Penulisan Penuh
                            SliverToBoxAdapter(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Container(
                                  width: double.infinity,
                                  color: AppColors.warmIvory,
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: _aspects.asMap().entries.map((
                                      entry,
                                    ) {
                                      final index = entry.key;
                                      final aspect = entry.value;
                                      final isFilled = _filledAspectIds
                                          .contains(aspect.aspectId);
                                      return DiaryAspectSection(
                                        aspectNumber: index + 1,
                                        aspect: aspect,
                                        isReadOnly: false,
                                        isFilled: isFilled,
                                        controller:
                                            _aspectControllers[aspect.aspectId],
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
    );
  }

  Widget _buildProgressPillsRow() {
    if (_aspects.isEmpty) return const SizedBox.shrink();

    if (_aspects.length <= 5) {
      return Row(
        children: List.generate(_aspects.length, (index) {
          final aspect = _aspects[index];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == _aspects.length - 1 ? 0 : 6,
              ),
              child: _buildProgressPill(aspect, isScrollable: false),
            ),
          );
        }),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_aspects.length, (index) {
          final aspect = _aspects[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == _aspects.length - 1 ? 0 : 6,
            ),
            child: _buildProgressPill(aspect, isScrollable: true),
          );
        }),
      ),
    );
  }

  Widget _buildProgressPill(DiaryAspect aspect, {required bool isScrollable}) {
    final isFilled = _filledAspectIds.contains(aspect.aspectId);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(
        horizontal: isScrollable ? 12 : 4,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isFilled
            ? AppColors.sageGreen
            : AppColors.pureWhite.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFilled
              ? AppColors.sageGreen
              : AppColors.pureWhite.withValues(alpha: 0.22),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        aspect.shortLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isFilled
              ? AppColors.forestGreen
              : AppColors.pureWhite.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}
