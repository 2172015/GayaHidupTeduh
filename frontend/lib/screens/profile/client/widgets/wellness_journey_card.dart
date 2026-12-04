/// Bagian ringkasan perjalanan kesehatan mental yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/sections/default_section.dart';

/// Menampilkan progres streak Pohon Kehidupan serta jumlah catatan Diary,
/// check-in Mood Tracker, dan sesi konseling selesai.
class WellnessJourneyCard extends DefaultSection {
  /// Jumlah hari streak aktif.
  final int streakDays;

  /// Total catatan diary yang ditulis.
  final int diaryCount;

  /// Total check-in suasana hati.
  final int checkInCount;

  /// Total sesi konseling yang telah selesai.
  final int completedSessionsCount;

  const WellnessJourneyCard({
    super.key,
    required this.streakDays,
    required this.diaryCount,
    required this.checkInCount,
    required this.completedSessionsCount,
  }) : super(
         title: 'Perjalanan Teduhku',
         padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
         headerSpacing: 14,
         showBottomDivider: true,
       );

  String get _treeAsset {
    if (streakDays >= 21) return 'assets/images/homepage/Streak4-png.png';
    if (streakDays >= 11) return 'assets/images/homepage/Streak3-png.png';
    if (streakDays >= 4) return 'assets/images/homepage/Streak2-png.png';
    return 'assets/images/homepage/Streak1-png.png';
  }

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.softMint.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Transform.scale(
                scale: 1.4,
                child: Image.asset(
                  _treeAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.park_rounded,
                    color: AppColors.forestGreen,
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$streakDays Hari Streak', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Pertahankan streakmu dengan mengisi Mood Tracker setiap hari',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DefaultCard(
          backgroundColor: AppColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: IntrinsicHeight(
            child: Row(
              children: [
                _buildStatColumn(textTheme, '$diaryCount', 'Diary'),
                VerticalDivider(
                  width: 1,
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
                _buildStatColumn(textTheme, '$checkInCount', 'Check-In'),
                VerticalDivider(
                  width: 1,
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
                _buildStatColumn(
                  textTheme,
                  '$completedSessionsCount',
                  'Sesi Selesai',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatColumn(TextTheme textTheme, String value, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
