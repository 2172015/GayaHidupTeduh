/// Widget hero section Pohon Kehidupan yang mewarisi [DefaultHeroSection].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/common/pill.dart';
import '../../../widgets/sections/default_hero_section.dart';

/// Bagian hero halaman Beranda yang mewarisi [DefaultHeroSection] dengan
/// latar ilustrasi hutan, perataan tengah, kapsul *streak* ([Pill]),
/// tautan aksi mood ringan, serta ilustrasi Pohon Kehidupan yang bagian bawah
/// tanahnya tertanam di balik lembar [AppColors.warmIvory].
class HomeHeroSection extends DefaultHeroSection {
  static const String _backgroundAsset = 'assets/images/background/tree_bg.jpg';

  /// Jumlah hari *streak* aktif pengguna.
  final int streakDays;

  /// Menandakan apakah pengguna sudah mengisi check-in mood hari ini.
  final bool hasCheckedInToday;

  HomeHeroSection({
    super.key,
    required this.streakDays,
    this.hasCheckedInToday = false,
    required VoidCallback super.onTap,
  }) : super(
         title: 'Pohon Kehidupan',
         crossAxisAlignment: CrossAxisAlignment.center,
         backgroundColor: Colors.transparent,
         padding: const EdgeInsets.only(top: 6),
         extraContentSpacing: 5,
         statusPills: [
           Pill(
             icon: Icons.water_drop_rounded,
             label: '$streakDays Hari Streak',
             backgroundColor: AppColors.softMint,
             foregroundColor: AppColors.forestGreen,
             fontWeight: FontWeight.w700,
           ),
         ],
       );

  int get _stage {
    if (streakDays < 3) return 1;
    if (streakDays < 14) return 2;
    if (streakDays < 21) return 3;
    return 4;
  }

  String get _treeAssetPath {
    switch (_stage) {
      case 1:
        return 'assets/images/homepage/Streak1-png.png';
      case 2:
        return 'assets/images/homepage/Streak2-png.png';
      case 3:
        return 'assets/images/homepage/Streak3-png.png';
      default:
        return 'assets/images/homepage/Streak4-png.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Ilustrasi Hutan + Gradasi Menyatu ke Forest Green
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
                      AppColors.forestGreen.withValues(alpha: 0.55),
                      AppColors.forestGreen,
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
    final textTheme = Theme.of(context).textTheme;
    final isSprout = _stage == 1;
    final isFinalStage = _stage == 4;

    final double stageBoxHeight = isSprout ? 100 : 280;
    final double treeImageHeight = 400;
    final double soilOverlapOffset = -75;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tautan Teks Aksi Ringan
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasCheckedInToday
                  ? 'Lihat riwayat mood'
                  : 'Ketuk untuk check-in mood',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.offWhite.withValues(alpha: 0.90),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.offWhite.withValues(alpha: 0.90),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Ilustrasi Pohon (bagian bawah tanah menjorok ke belakang DefaultSurfaceSheet)
        SizedBox(
          width: double.infinity,
          height: stageBoxHeight,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // Pendar Cahaya Atmosfer di Belakang Tajuk Pohon
              Positioned(
                bottom: isSprout ? 20 : 34,
                child: Container(
                  width: isSprout ? 190 : 275,
                  height: isSprout ? 115 : 195,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: isFinalStage
                          ? [
                              AppColors.sand.withValues(alpha: 0.22),
                              Colors.transparent,
                            ]
                          : [
                              AppColors.sageGreen.withValues(alpha: 0.20),
                              Colors.transparent,
                            ],
                    ),
                  ),
                ),
              ),

              // Gambar Pohon
              Positioned(
                bottom: soilOverlapOffset,
                child: Image.asset(
                  _treeAssetPath,
                  height: treeImageHeight,
                  alignment: Alignment.bottomCenter,
                  fit: BoxFit.contain,
                  color: isFinalStage ? AppColors.forestGreen : null,
                  colorBlendMode: isFinalStage ? BlendMode.lighten : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
