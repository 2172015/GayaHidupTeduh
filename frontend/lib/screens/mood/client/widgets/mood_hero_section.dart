/// Hero section Pohon Emosi pada layar check-in Mood Tracker.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_dimension.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_hero_section.dart';

/// Bagian atas layar [MoodTrackerScreen] yang mewarisi [DefaultHeroSection]
/// dengan latar `assets/images/background/tree_bg2.jpg`, nama dimensi emosi aktif,
/// teks pertanyaan reflektif, kapsul progres langkah ([Pill]), serta ilustrasi
/// pohon emosi berukuran ringkas.
class MoodHeroSection extends DefaultHeroSection {
  static const String _backgroundAsset =
      'assets/images/background/tree_bg2.jpg';

  /// Dimensi emosi aktif pada langkah check-in saat ini.
  final MoodDimension dimension;

  /// Nomor urut langkah saat ini (dimulai dari `1`).
  final int currentStep;

  /// Jumlah total dimensi emosi yang dinilai.
  final int totalSteps;

  MoodHeroSection({
    super.key,
    required this.dimension,
    required this.currentStep,
    required this.totalSteps,
  }) : super(
         title: dimension.label,
         subtitle: dimension.question,
         crossAxisAlignment: CrossAxisAlignment.center,
         backgroundColor: Colors.transparent,
         padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
         extraContentSpacing: 10,
         statusPills: [
           Pill(
             icon: Icons.spa_outlined,
             label: 'Dimensi $currentStep dari $totalSteps',
             backgroundColor: AppColors.softMint,
             foregroundColor: AppColors.forestGreen,
             fontWeight: FontWeight.w700,
           ),
         ],
       );

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Ilustrasi Hutan (tree_bg2.jpg) + Gradasi Menyatu ke Forest Green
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
                    stops: const [0.0, 0.45, 1.0],
                    colors: [
                      AppColors.forestGreen,
                      AppColors.forestGreen.withValues(alpha: 0.58),
                      AppColors.forestGreen.withValues(alpha: 0.90),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Konten Utama DefaultHeroSection
        super.build(context),
      ],
    );
  }

  @override
  Widget buildExtraContent(BuildContext context) {
    // Ukuran ilustrasi pohon diperkecil agar memberi ruang lega pada lembar bawah
    const double stageBoxHeight = 195;
    const double treeImageHeight = 215;
    const double soilOverlapOffset = -22;

    return SizedBox(
      width: double.infinity,
      height: stageBoxHeight,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Pendar Cahaya Atmosfer di Belakang Tajuk Pohon Emosi
          Positioned(
            bottom: 20,
            child: Container(
              width: 185,
              height: 130,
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

          // Ilustrasi Pohon Emosi (bagian bawah tanah menjorok ke belakang DefaultSurfaceSheet)
          Positioned(
            bottom: soilOverlapOffset,
            left: 0,
            right: 0,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Image.asset(
                dimension.assetPath,
                key: ValueKey(dimension.assetPath),
                height: treeImageHeight,
                alignment: Alignment.bottomCenter,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
