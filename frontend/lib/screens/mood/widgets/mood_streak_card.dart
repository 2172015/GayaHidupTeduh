/// Bagian progres streak Pohon Kehidupan di dalam lembar bawah Riwayat Mood.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';

/// Menampilkan status *streak* check-in harian dan tahapan pertumbuhan Pohon Kehidupan.
class MoodStreakCard extends StatelessWidget {
  /// Jumlah hari *streak* berturut-turut yang sedang aktif.
  final int streakDays;

  const MoodStreakCard({super.key, required this.streakDays});

  String get _streakStageTitle {
    if (streakDays <= 0) return 'Mulai Siram Tunasmu Hari Ini';
    if (streakDays < 7) return 'Tahap 1: Tunas Harapan';
    if (streakDays < 14) return 'Tahap 2: Pohon Muda';
    if (streakDays < 21) return 'Tahap 3: Pohon Rindang';
    return 'Tahap 4: Pohon Bercahaya';
  }

  double get _streakProgress {
    const target = 35.0;
    return (streakDays / target).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.softMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.water_drop_rounded,
              size: 34,
              color: Color(0xFF5DA5E8),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$streakDays Hari Streak',
                  style: AppTextTheme.cardTitle(fontSize: 17.5),
                ),
                const SizedBox(height: 2),
                Text(
                  _streakStageTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _streakProgress,
                    minHeight: 10,
                    backgroundColor: AppColors.softMint,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.forestGreen,
                    ),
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
