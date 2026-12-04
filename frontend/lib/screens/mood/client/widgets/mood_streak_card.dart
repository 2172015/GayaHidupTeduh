/// Kartu progres streak Pohon Kehidupan pada layar Riwayat Mood.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/cards/default_card.dart';

/// Menampilkan kartu status *streak* check-in harian dan tahapan pertumbuhan
/// Pohon Kehidupan menggunakan [DefaultCard] berlatar `tree_bg2.jpg`.
class MoodStreakCard extends StatelessWidget {
  static const String _backgroundAsset =
      'assets/images/background/tree_bg2.jpg';
  static const int _maxStreakTarget = 35;

  /// Jumlah hari *streak* berturut-turut yang sedang aktif.
  final int streakDays;

  /// Jarak luar (*margin*) di sekeliling kartu.
  final EdgeInsetsGeometry? margin;

  const MoodStreakCard({
    super.key,
    required this.streakDays,
    this.margin = const EdgeInsets.fromLTRB(24, 18, 24, 6),
  });

  String get _streakStageTitle {
    if (streakDays <= 0) return 'Mulai Siram Tunasmu Hari Ini';
    if (streakDays < 7) return 'Tahap 1: Tunas Harapan';
    if (streakDays < 14) return 'Tahap 2: Pohon Muda';
    if (streakDays < 21) return 'Tahap 3: Pohon Rindang';
    return 'Tahap 4: Pohon Bercahaya';
  }

  double get _streakProgress {
    return (streakDays / _maxStreakTarget).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      margin: margin,
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.forestGreen,
      child: Stack(
        children: [
          // Latar Ilustrasi Hutan (tree_bg2.jpg) + Gradasi Keterbacaan Teks
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _backgroundAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: const [0.0, 0.58, 1.0],
                      colors: [
                        AppColors.forestGreen.withValues(alpha: 0.90),
                        AppColors.forestGreen.withValues(alpha: 0.74),
                        AppColors.forestGreen.withValues(alpha: 0.42),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Konten Utama Kartu Streak
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.16),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    size: 30,
                    color: Color.fromARGB(255, 133, 170, 212),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              '$streakDays Hari Streak',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.pureWhite,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$streakDays/$_maxStreakTarget hr',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.softMint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _streakStageTitle,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.offWhite.withValues(alpha: 0.90),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _streakProgress,
                          minHeight: 9,
                          backgroundColor: AppColors.pureWhite.withValues(
                            alpha: 0.24,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.sageGreen,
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
      ),
    );
  }
}
