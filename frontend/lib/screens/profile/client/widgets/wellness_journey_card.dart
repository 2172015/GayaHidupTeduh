/// Bagian ringkasan perjalanan kesehatan mental yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/sections/default_section.dart';

class WellnessJourneyCard extends DefaultSection {
  final int streakDays;
  final int diaryCount;
  final int checkInCount;
  final int completedSessionsCount;

  const WellnessJourneyCard({
    super.key,
    required this.streakDays,
    required this.diaryCount,
    required this.checkInCount,
    required this.completedSessionsCount,
  }) : super(
         padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
         showBottomDivider: true,
       );

  String get _treeAsset {
    if (streakDays < 3) return 'assets/images/homepage/Streak1-png.png';
    if (streakDays < 14) return 'assets/images/homepage/Streak2-png.png';
    if (streakDays < 21) return 'assets/images/homepage/Streak3-png.png';
    return 'assets/images/homepage/Streak4-png.png';
  }

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr('profil_perjalanan_judul'),
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 14),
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
                  Text(
                    context.tr(
                      'profil_perjalanan_streak',
                      params: {'days': streakDays},
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400
                    ), //title medium
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('profil_perjalanan_desc'),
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
                _buildStatColumn(
                  textTheme,
                  '$diaryCount',
                  context.tr('profil_stat_diary'),
                ),
                VerticalDivider(
                  width: 1,
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
                _buildStatColumn(
                  textTheme,
                  '$checkInCount',
                  context.tr('profil_stat_checkin'),
                ),
                VerticalDivider(
                  width: 1,
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
                _buildStatColumn(
                  textTheme,
                  '$completedSessionsCount',
                  context.tr('profil_stat_sesi'),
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
