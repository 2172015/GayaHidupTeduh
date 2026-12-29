/// Hero section Pohon Kehidupan terpusat setelah check-in mood harian selesai.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../services/mood_analysis_service.dart';
import '../../../../widgets/display/pill.dart';
import 'animated_life_tree.dart';

/// Menampilkan judul tahap pohon, ringkasan singkat suasana hati, ilustrasi
/// Pohon Kehidupan terpusat dengan akar menyatu di balik lembar Warm Ivory,
/// serta tombol Lihat Detail Mood di bagian paling bawah.
class HomeHeroSection extends StatelessWidget {
  static const String _backgroundAsset = 'assets/images/background/tree_bg.jpg';

  final int streakDays;
  final MoodRecord? todayRecord;
  final VoidCallback onTap;

  const HomeHeroSection({
    super.key,
    required this.streakDays,
    this.todayRecord,
    required this.onTap,
  });

  int get _stage {
    if (streakDays < 3) return 1;
    if (streakDays < 14) return 2;
    if (streakDays < 21) return 3;
    return 4;
  }

  String get _stageTitleKey => switch (_stage) {
    1 => 'home_pohon_tahap_1',
    2 => 'home_pohon_tahap_2',
    3 => 'home_pohon_tahap_3',
    _ => 'home_pohon_tahap_4',
  };

  String get _treeAssetPath => switch (_stage) {
    1 => 'assets/images/homepage/Streak1-png.png',
    2 => 'assets/images/homepage/Streak2-png.png',
    3 => 'assets/images/homepage/Streak3-png.png',
    _ => 'assets/images/homepage/Streak4-png.png',
  };

  String _buildInsightText(BuildContext context) {
    final record = todayRecord;
    if (record == null) {
      return context.tr('home_mood_tersimpan_ringkas');
    }
    final analysis = const RuleBasedMoodAnalysisService().analyzeRecord(record);
    return analysis.headline;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isFinalStage = _stage == 4;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Ilustrasi Hutan + Gradasi Forest Green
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
                    stops: const [0.0, 0.5, 1.0],
                    colors: [
                      AppColors.forestGreen,
                      AppColors.forestGreen.withValues(alpha: 0.68),
                      AppColors.forestGreen,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  context.tr(_stageTitleKey),
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.pureWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _buildInsightText(context),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.offWhite.withValues(alpha: 0.9),
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 8),

                // Pohon Kehidupan (akar tertutup sheet bawah) + tombol di paling bawah
                SizedBox(
                  width: double.infinity,
                  height: _stage == 1 ? 126 : 176,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        bottom: 10,
                        child: Container(
                          width: 184,
                          height: 126,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isFinalStage
                                  ? [
                                      AppColors.sand.withValues(alpha: 0.26),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.sageGreen.withValues(
                                        alpha: 0.25,
                                      ),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: onTap,
                          child: Center(
                            child: AnimatedLifeTree(
                              assetPath: _treeAssetPath,
                              height: 170,
                              pulse: false,
                              color: isFinalStage
                                  ? AppColors.forestGreen
                                  : null,
                              blendMode: isFinalStage
                                  ? BlendMode.lighten
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 14,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.18),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Pill(
                            icon: Icons.insights_rounded,
                            label: context.tr('home_lihat_detail_mood'),
                            backgroundColor: AppColors.sageGreen,
                            foregroundColor: AppColors.forestGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            onTap: onTap,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
