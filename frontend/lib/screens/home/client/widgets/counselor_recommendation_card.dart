/// Kartu rekomendasi konselor acak untuk halaman Beranda.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/teduh_theme_extension.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../widgets/cards/default_card.dart';

/// Kartu *Book your counselor* pada [HomeScreen] yang menampilkan ilustrasi
/// `counselor1.png` beserta beberapa rekomendasi konselor.
class CounselorRecommendationCard extends StatelessWidget {
  /// Daftar konselor rekomendasi yang ditampilkan.
  final List<UserProfile> counselors;

  /// Callback ketika salah satu konselor diketuk.
  final ValueChanged<UserProfile> onCounselorTap;

  /// Callback ketika tombol **"Lihat Semua"** diketuk.
  final VoidCallback onSeeAllTap;

  const CounselorRecommendationCard({
    super.key,
    required this.counselors,
    required this.onCounselorTap,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cardRadius = TeduhThemeExtension.of(context).defaultCardRadius;

    return DefaultCard(
      backgroundColor: AppColors.offWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Book your counselor', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Butuh teman untuk melangkah? Pilih rekomendasi konselor hari ini.',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: onSeeAllTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lihat Semua Konselor',
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.forestGreen,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.forestGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Image.asset(
                'assets/images/homepage/counselor1.png',
                width: 72,
                height: 72,
                fit: BoxFit.contain,
              ),
            ],
          ),

          if (counselors.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.12),
            ),
            ...counselors.asMap().entries.map((entry) {
              final isLast = entry.key == counselors.length - 1;
              final counselor = entry.value;
              final detail = counselor.counselorDetail;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => onCounselorTap(counselor),
                    borderRadius: BorderRadius.circular(cardRadius * 0.6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.sageGreen.withValues(
                                alpha: 0.35,
                              ),
                              border: Border.all(
                                color: AppColors.forestGreen.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                counselor.avatarAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.forestGreen,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        counselor.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.forestGreen,
                                          height: 1.25,
                                        ),
                                      ),
                                    ),
                                    if (counselor.isVerifiedCounselor) ...[
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: Color(0xFF1D9BF0),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  detail?.specialty ??
                                      counselor.role.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 15,
                                      color: AppColors.lightForestGreen,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${detail?.rating ?? 0.0} (${detail?.reviewCount ?? 0})',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                    if (detail != null) ...[
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '• ${detail.formattedFeePerSession}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelSmall,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.forestGreen,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.forestGreen.withValues(alpha: 0.12),
                    ),
                ],
              );
            }),
          ],
        ],
      ),
    );
  }
}
