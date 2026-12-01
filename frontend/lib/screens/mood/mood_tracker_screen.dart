/// Halaman pengisian check-in suasana hati harian (skala 1–10).
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/mood_dimension.dart';
import '../../models/mood_record.dart';
import '../../services/mood_service.dart';
import '../../widgets/common/pill.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/sections/default_surface_sheet.dart';
import 'widgets/mood_hero_section.dart';
import 'widgets/mood_level_indicator.dart';
import 'widgets/mood_score_slider.dart';

/// Layar interaktif langkah demi langkah untuk mengisi skor tiap dimensi
/// suasana hati pada skala `1–10` (maksimal 1 kali per hari hingga pukul 23:59).
class MoodTrackerScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data mood.
  final MoodService? moodService;

  const MoodTrackerScreen({
    super.key,
    this.userId = '278392',
    this.moodService,
  });

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  static const double _sheetTopRadius = 28.0;

  late final MoodService _moodService;
  final Map<String, int> _scores = {};

  List<MoodDimension> _dimensions = [];
  int _currentStep = 0;
  bool _isLoading = true;
  bool _isSaving = false;

  MoodDimension get _currentDimension => _dimensions[_currentStep];
  bool get _isLastStep => _currentStep == _dimensions.length - 1;

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? MockMoodService();
    _initDimensions();
  }

  Future<void> _initDimensions() async {
    final alreadyFilled = await _moodService.hasCheckedInToday(widget.userId);
    if (!mounted) return;

    if (alreadyFilled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check-in mood hari ini sudah tersimpan.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context);
      return;
    }

    final activeDimensions = await _moodService.getFormDimensions();
    if (!mounted) return;

    setState(() {
      _dimensions = activeDimensions;
      for (final dim in activeDimensions) {
        _scores[dim.dimensionId] = 5;
      }
      _isLoading = false;
    });
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _handleNextOrSave() async {
    if (!_isLastStep) {
      setState(() => _currentStep += 1);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final savedRecord = await _moodService.saveCheckIn(
        userId: widget.userId,
        dimensions: _dimensions,
        scoresByDimensionId: _scores,
      );
      if (!mounted) return;
      Navigator.pop<MoodRecord>(context, savedRecord);
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStep > 0) {
          setState(() => _currentStep -= 1);
        }
      },
      child: TeduhLoadingOverlay(
        isLoading: _isSaving,
        message: 'Menyimpan suasana hatimu...',
        child: TeduhScaffold(
          backgroundColor: AppColors.forestGreen,
          useGradient: false,
          safeAreaTop: false,
          bottomActionBar: (!_isLoading && _dimensions.isNotEmpty)
              ? TeduhBottomActionBar.primary(
                  label: _isLastStep ? 'Save' : 'Next',
                  isDisabled: _isSaving,
                  onPressed: _handleNextOrSave,
                )
              : null,
          body: Column(
            children: [
              // Header Forest Green Konsisten dengan Layar Lain
              TeduhScrollHeader(
                title: 'Mood Tracker',
                scrollProgress: 1.0,
                showBackButton: true,
                onBackPressed: _handleBack,
                initialBackgroundColor: AppColors.forestGreen,
                scrolledBackgroundColor: AppColors.forestGreen,
                fadeActionsWithScroll: false,
                actions: [
                  if (!_isLoading && _dimensions.isNotEmpty)
                    Pill(
                      label: '${_currentStep + 1}/${_dimensions.length}',
                      backgroundColor: AppColors.pureWhite.withValues(
                        alpha: 0.16,
                      ),
                      foregroundColor: AppColors.pureWhite,
                      fontWeight: FontWeight.w700,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                    ),
                ],
              ),

              // Konten Utama: MoodHeroSection (Pohon Emosi) + DefaultSurfaceSheet (Warm Ivory)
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
                    : ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(_sheetTopRadius),
                        ),
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: IntrinsicHeight(
                                    child: Column(
                                      children: [
                                        // Zona 1: MoodHeroSection (tree_bg2.jpg + Pohon Emosi)
                                        MoodHeroSection(
                                          dimension: _currentDimension,
                                          currentStep: _currentStep + 1,
                                          totalSteps: _dimensions.length,
                                        ),

                                        // Zona 2: Lembar Warm Ivory untuk Pertanyaan, Slider & Mood Level
                                        Expanded(
                                          child: DefaultSurfaceSheet(
                                            backgroundColor:
                                                AppColors.warmIvory,
                                            topRadius: _sheetTopRadius,
                                            padding: const EdgeInsets.fromLTRB(
                                              24,
                                              26,
                                              24,
                                              22,
                                            ),
                                            includeBottomSafeArea: false,
                                            showTopBorder: false,
                                            showTopShadow: false,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Text(
                                                  _currentDimension.question,
                                                  textAlign: TextAlign.center,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(height: 1.45),
                                                ),
                                                const SizedBox(height: 18),

                                                MoodScoreSlider(
                                                  value:
                                                      _scores[_currentDimension
                                                          .dimensionId] ??
                                                      5,
                                                  emotionLabel:
                                                      _currentDimension.label,
                                                  onChanged: (newScore) {
                                                    setState(() {
                                                      _scores[_currentDimension
                                                              .dimensionId] =
                                                          newScore;
                                                    });
                                                  },
                                                ),
                                                const SizedBox(height: 20),

                                                MoodLevelIndicator(
                                                  averageScore:
                                                      MoodDimension.calculateOverallAverage(
                                                        dimensions: _dimensions,
                                                        scoresByDimensionId:
                                                            _scores,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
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
