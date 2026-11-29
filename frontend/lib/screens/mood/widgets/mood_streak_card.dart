/// Kartu progres streak Pohon Kehidupan yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../widgets/cards/default_card.dart';

/// Kartu status *streak* check-in harian dan tahapan pertumbuhan Pohon Kehidupan.
class MoodStreakCard extends DefaultCard {
  /// Jumlah hari *streak* berturut-turut yang sedang aktif.
  final int streakDays;

  const MoodStreakCard({
    super.key,
    required this.streakDays,
    super.isActive,
    super.isEnabled,
  }) : super(
         backgroundColor: AppColors.sageGreen,
         borderRadius: 22,
         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
       );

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
  Widget buildCardBody(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.water_drop_rounded,
          size: 62,
          color: Color(0xFF6BAEE6),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$streakDays Hari Streak',
                style: AppTextTheme.cardTitle(fontSize: 18),
              ),
              const SizedBox(height: 2),
              Text(
                _streakStageTitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.bodyText,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _streakProgress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFF839A6C),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.forestGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
