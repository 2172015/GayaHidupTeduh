/// Halaman pengisian check-in suasana hati harian (skala 1–10).
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/mood_dimension.dart';
import '../../models/mood_record.dart';
import '../../services/mood_service.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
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
          title: 'Mood Tracker',
          onBackPressed: _handleBack,
          appBarActions: [
            if (!_isLoading && _dimensions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Center(
                  child: Text(
                    '${_currentStep + 1}/${_dimensions.length}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forestGreen.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
          ],
          bottomActionBar: (!_isLoading && _dimensions.isNotEmpty)
              ? TeduhBottomActionBar.primary(
                  label: _isLastStep ? 'Save' : 'Next',
                  isDisabled: _isSaving,
                  onPressed: _handleNextOrSave,
                )
              : null,
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.forestGreen,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        _currentDimension.question,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: AppColors.forestGreen,
                        ),
                      ),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: Image.asset(
                          _currentDimension.assetPath,
                          key: ValueKey(_currentDimension.assetPath),
                          height: 215,
                          fit: BoxFit.contain,
                        ),
                      ),

                      MoodScoreSlider(
                        value: _scores[_currentDimension.dimensionId] ?? 5,
                        emotionLabel: _currentDimension.label,
                        onChanged: (newScore) {
                          setState(() {
                            _scores[_currentDimension.dimensionId] = newScore;
                          });
                        },
                      ),

                      MoodLevelIndicator(
                        averageScore: MoodDimension.calculateOverallAverage(
                          dimensions: _dimensions,
                          scoresByDimensionId: _scores,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
