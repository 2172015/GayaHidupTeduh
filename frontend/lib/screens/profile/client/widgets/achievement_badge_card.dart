/// Kartu satu lencana pencapaian beserta progres dan hadiah vouchernya.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/user/achievement.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

class AchievementBadgeCard extends StatelessWidget {
  final Achievement achievement;
  final int currentProgress;
  final EdgeInsetsGeometry? margin;

  const AchievementBadgeCard({
    super.key,
    required this.achievement,
    required this.currentProgress,
    this.margin,
  });

  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  Widget _buildFallbackIcon() {
    final icon = achievement.ruleType == AchievementRuleType.diaryCount
        ? Icons.auto_stories_rounded
        : Icons.park_rounded;
    return Icon(
      icon,
      size: 30,
      color: achievement.isUnlocked
          ? AppColors.forestGreen
          : AppColors.mutedText,
    );
  }

  Widget _buildBadgeArtwork() {
    final url = achievement.iconUrl?.trim() ?? '';
    Widget artwork;

    if (url.startsWith('http://') || url.startsWith('https://')) {
      artwork = Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildFallbackIcon(),
      );
    } else if (url.startsWith('assets/')) {
      artwork = Image.asset(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildFallbackIcon(),
      );
    } else {
      artwork = _buildFallbackIcon();
    }

    if (!achievement.isUnlocked) {
      artwork = ColorFiltered(
        colorFilter: _grayscaleFilter,
        child: Opacity(opacity: 0.48, child: artwork),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 64,
          height: 64,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: achievement.isUnlocked
                ? AppColors.softMint.withValues(alpha: 0.55)
                : AppColors.warmIvory,
            shape: BoxShape.circle,
            border: Border.all(
              color: achievement.isUnlocked
                  ? AppColors.sageGreen
                  : AppColors.forestGreen.withValues(alpha: 0.14),
              width: 1.5,
            ),
          ),
          child: ClipOval(child: artwork),
        ),
        if (!achievement.isUnlocked)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.forestGreen.withValues(alpha: 0.18),
                ),
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: AppColors.mutedText,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = achievement.ruleValue <= 0 ? 1 : achievement.ruleValue;
    final clampedProgress = achievement.isUnlocked
        ? target
        : currentProgress.clamp(0, target);
    final ratio = (clampedProgress / target).clamp(0.0, 1.0);

    final progressLabel = achievement.ruleType == AchievementRuleType.diaryCount
        ? context.tr(
            'ach_progres_diary',
            params: {'current': clampedProgress, 'target': target},
          )
        : context.tr(
            'ach_progres_hari',
            params: {'current': clampedProgress, 'target': target},
          );

    return DefaultCard(
      backgroundColor: achievement.isUnlocked
          ? AppColors.pureWhite
          : AppColors.offWhite,
      padding: const EdgeInsets.all(16),
      margin: margin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBadgeArtwork(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        achievement.localizedName(context),
                        style: textTheme.titleMedium?.copyWith(
                          color: achievement.isUnlocked
                              ? AppColors.forestGreen
                              : AppColors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Pill(
                      label: achievement.isUnlocked
                          ? context.tr(
                              'ach_status_diraih',
                              params: {
                                'date': achievement.formattedAcquiredDate,
                              },
                            )
                          : context.tr('ach_status_terkunci'),
                      backgroundColor: achievement.isUnlocked
                          ? AppColors.sageGreen.withValues(alpha: 0.35)
                          : AppColors.forestGreen.withValues(alpha: 0.08),
                      foregroundColor: achievement.isUnlocked
                          ? AppColors.forestGreen
                          : AppColors.mutedText,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.localizedDescription(context),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: AppColors.forestGreen.withValues(
                            alpha: 0.10,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            achievement.isUnlocked
                                ? AppColors.forestGreen
                                : AppColors.sageGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      progressLabel,
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ],
                ),
                if (achievement.hasReward) ...[
                  const SizedBox(height: 10),
                  Pill(
                    icon: Icons.confirmation_number_outlined,
                    label: context.tr(
                      'ach_hadiah_label',
                      params: {'title': achievement.rewardVoucherTitle!},
                    ),
                    backgroundColor: AppColors.sand.withValues(alpha: 0.38),
                    foregroundColor: const Color(0xFF7B5E26),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
