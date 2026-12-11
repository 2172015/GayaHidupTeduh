/// Hero section ringkas Pohon Kehidupan setelah check-in mood harian selesai.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../services/mood_analysis_service.dart';
import '../../../../widgets/display/pill.dart';
import 'animated_life_tree.dart';

/// Menampilkan ringkasan gamifikasi Pohon Kehidupan secara ringkas (horizontal split)
/// agar bagian *Me & My Everyday Story* langsung terlihat tanpa perlu scroll jauh.
class HomeHeroSection extends StatelessWidget {
  static const String _backgroundAsset = 'assets/images/background/tree_bg.jpg';
  static const List<int> _milestones = [3, 7, 14, 21, 30];

  final int streakDays;
  final MoodRecord? todayRecord;
  final List<bool> weeklyCheckIns;
  final VoidCallback onTap;

  const HomeHeroSection({
    super.key,
    required this.streakDays,
    this.todayRecord,
    this.weeklyCheckIns = const [
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ],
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

  int? get _nextMilestone {
    for (final target in _milestones) {
      if (streakDays < target) return target;
    }
    return null;
  }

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
    final nextTarget = _nextMilestone;
    final progress = nextTarget == null
        ? 1.0
        : (streakDays / nextTarget).clamp(0.0, 1.0);
    final todayWeekdayIndex = DateTime.now().weekday - 1;

    return Stack(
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
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Baris Split Horizontal: Pohon Compact (Kiri) + Progres & Insight (Kanan)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: onTap,
                    child: SizedBox(
                      width: 112,
                      height: 118,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned(
                            bottom: 12,
                            child: Container(
                              width: 96,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: isFinalStage
                                      ? [
                                          AppColors.sand.withValues(
                                            alpha: 0.25,
                                          ),
                                          Colors.transparent,
                                        ]
                                      : [
                                          AppColors.sageGreen.withValues(
                                            alpha: 0.24,
                                          ),
                                          Colors.transparent,
                                        ],
                                ),
                              ),
                            ),
                          ),
                          AnimatedLifeTree(
                            assetPath: _treeAssetPath,
                            height: 116,
                            pulse: false,
                            color: isFinalStage ? AppColors.forestGreen : null,
                            blendMode: isFinalStage ? BlendMode.lighten : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Pill(
                          icon: Icons.water_drop_rounded,
                          label: context.tr(
                            'home_streak_hari',
                            params: {'days': streakDays},
                          ),
                          backgroundColor: AppColors.softMint.withValues(
                            alpha: 0.2,
                          ),
                          foregroundColor: AppColors.pureWhite,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr(_stageTitleKey),
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.pureWhite,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _buildInsightText(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.offWhite.withValues(alpha: 0.88),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: AppColors.pureWhite.withValues(
                              alpha: 0.2,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.sageGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          nextTarget != null
                              ? context.tr(
                                  'home_streak_target',
                                  params: {
                                    'current': streakDays,
                                    'target': nextTarget,
                                  },
                                )
                              : context.tr('home_streak_maksimal'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.softMint,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Pill(
                          icon: Icons.history_rounded,
                          label: context.tr('home_lihat_riwayat_mood'),
                          backgroundColor: AppColors.sageGreen,
                          foregroundColor: AppColors.forestGreen,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          onTap: onTap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Strip Indikator 7 Hari Minggu Berjalan (Sen–Min)
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final isFilled =
                          index < weeklyCheckIns.length &&
                          weeklyCheckIns[index];
                      final isToday = index == todayWeekdayIndex;

                      return Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppDateFormatter.weekdayShort(
                                index + 1,
                                context: context,
                              ),
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10.5,
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isToday
                                    ? AppColors.pureWhite
                                    : AppColors.offWhite.withValues(
                                        alpha: 0.72,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isFilled
                                    ? AppColors.sageGreen
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isFilled
                                      ? AppColors.sageGreen
                                      : AppColors.pureWhite.withValues(
                                          alpha: isToday ? 0.75 : 0.3,
                                        ),
                                  width: isToday ? 1.5 : 1.0,
                                ),
                              ),
                              child: isFilled
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: AppColors.forestGreen,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      );
                    }),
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
