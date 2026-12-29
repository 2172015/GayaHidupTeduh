/// Komponen inline check-in mood harian langsung di halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_dimension.dart';
import '../../../../widgets/display/master_asset_image.dart';
import '../../../../widgets/display/pill.dart';
import '../../../mood/client/widgets/mood_score_selector.dart';

/// Bagian atas (zona Forest Green) saat pengguna belum melakukan check-in mood hari ini.
class HomeMoodCheckInHero extends StatelessWidget {
  static const String _backgroundAsset =
      'assets/images/background/tree_bg2.jpg';

  final MoodDimension dimension;
  final int currentStep;
  final int totalSteps;

  const HomeMoodCheckInHero({
    super.key,
    required this.dimension,
    required this.currentStep,
    required this.totalSteps,
  });

  /// Menerjemahkan pertanyaan dimensi jika sudah terdaftar di kamus (`mood_q_<id>`),
  /// sementara nama dimensi ([dimension.label]) tetap dalam Bahasa Indonesia.
  String _resolveQuestion(BuildContext context) {
    final key = 'mood_q_${dimension.dimensionId.toLowerCase()}';
    final translated = context.tr(key);
    return translated == key ? dimension.question : translated;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                _backgroundAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.48, 1.0],
                    colors: [
                      AppColors.forestGreen,
                      AppColors.forestGreen.withValues(alpha: 0.62),
                      AppColors.forestGreen.withValues(alpha: 0.94),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Pill(
                icon: Icons.spa_outlined,
                label: context.tr(
                  'home_mood_langkah',
                  params: {'step': currentStep, 'total': totalSteps},
                ),
                backgroundColor: AppColors.softMint,
                foregroundColor: AppColors.forestGreen,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 10),
              Text(
                dimension.label,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.pureWhite,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _resolveQuestion(context),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.offWhite.withValues(alpha: 0.92),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),

              // Ilustrasi Pohon Emosi Ringkas
              SizedBox(
                width: double.infinity,
                height: 138,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      bottom: 14,
                      child: Container(
                        width: 148,
                        height: 102,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: dimension.isNegative
                                ? [
                                    AppColors.sand.withValues(alpha: 0.22),
                                    Colors.transparent,
                                  ]
                                : [
                                    AppColors.sageGreen.withValues(alpha: 0.22),
                                    Colors.transparent,
                                  ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -16,
                      left: 0,
                      right: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: Align(
                          key: ValueKey(
                            '${dimension.dimensionId}_${dimension.assetPath}',
                          ),
                          alignment: Alignment.bottomCenter,
                          child: MasterAssetImage(
                            source: dimension.assetPath,
                            size: 156,
                            borderRadius: 0,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                            fallbackIcon: Icons.mood_outlined,
                            fallbackBackgroundColor: Colors.transparent,
                            fallbackIconColor: AppColors.softMint,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Panel kontrol pemilih skor (segmented bar) + tombol langkah check-in di lembar Warm Ivory.
class HomeMoodCheckInPanel extends StatelessWidget {
  final List<MoodDimension> dimensions;
  final int currentStepIndex;
  final Map<String, int> scoresByDimensionId;
  final bool isSaving;
  final ValueChanged<int> onScoreChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNextOrSave;

  const HomeMoodCheckInPanel({
    super.key,
    required this.dimensions,
    required this.currentStepIndex,
    required this.scoresByDimensionId,
    required this.isSaving,
    required this.onScoreChanged,
    required this.onPrevious,
    required this.onNextOrSave,
  });

  @override
  Widget build(BuildContext context) {
    final currentDimension = dimensions[currentStepIndex];
    final int? currentScore = scoresByDimensionId[currentDimension.dimensionId];
    final hasSelection = currentScore != null;
    final isFirstStep = currentStepIndex == 0;
    final isLastStep = currentStepIndex == dimensions.length - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoodScoreSelector(
                value: currentScore,
                maxScore: currentDimension.maxScore,
                scaleLabel: currentScore != null
                    ? currentDimension.labelForScore(currentScore)
                    : null,
                emptyPrompt: context.tr('home_mood_pilih_skala'),
                minLabel: currentDimension.labelForScore(1),
                maxLabel: currentDimension.labelForScore(
                  currentDimension.maxScore,
                ),
                enabled: !isSaving,
                onChanged: onScoreChanged,
              ),
              const SizedBox(height: 18),

              // Tombol Navigasi Langkah (Sebelumnya / Lanjut atau Simpan)
              Row(
                children: [
                  if (!isFirstStep) ...[
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: isSaving ? null : onPrevious,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.forestGreen,
                            side: BorderSide(
                              color: AppColors.forestGreen.withValues(
                                alpha: 0.35,
                              ),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            context.tr('home_mood_sebelumnya'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: (isSaving || !hasSelection)
                            ? null
                            : onNextOrSave,
                        style: ElevatedButton.styleFrom(
                          disabledBackgroundColor: AppColors.forestGreen
                              .withValues(alpha: 0.16),
                          disabledForegroundColor: AppColors.forestGreen
                              .withValues(alpha: 0.45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          context.tr(
                            isLastStep
                                ? 'home_mood_simpan'
                                : 'home_mood_lanjut',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: AppColors.forestGreen.withValues(alpha: 0.12),
        ),
      ],
    );
  }
}
