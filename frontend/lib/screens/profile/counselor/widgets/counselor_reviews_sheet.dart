/// Bottom sheet daftar ulasan dan rating klien untuk konselor.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_review.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

Future<void> showCounselorReviewsSheet(
  BuildContext context, {
  required double averageRating,
  required int reviewCount,
  required List<CounselorReview> reviews,
}) {
  final formattedRating = averageRating.toStringAsFixed(1);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      final textTheme = Theme.of(sheetCtx).textTheme;
      return SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.forestGreen.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sheetCtx.tr('konselor_ulasan_judul'),
                        style: textTheme.titleLarge,
                      ),
                      Pill(
                        icon: Icons.star_rounded,
                        label: '$formattedRating ($reviewCount)',
                        backgroundColor: AppColors.softMint,
                        foregroundColor: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sheetCtx.tr('konselor_ulasan_subjudul'),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: reviews.isEmpty
                        ? Center(
                            child: Text(
                              sheetCtx.tr('konselor_ulasan_kosong'),
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedText,
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: reviews.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, idx) {
                              final review = reviews[idx];
                              return DefaultCard(
                                backgroundColor: AppColors.pureWhite,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            review.reviewerName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  color: AppColors.forestGreen,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          AppDateFormatter.formatShortDate(
                                            review.createdAt,
                                            context: sheetCtx,
                                          ),
                                          style: textTheme.labelSmall?.copyWith(
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: List.generate(5, (starIdx) {
                                        final filled = starIdx < review.rating;
                                        return Icon(
                                          filled
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          size: 16,
                                          color: filled
                                              ? const Color(0xFFD99B26)
                                              : AppColors.mutedText.withValues(
                                                  alpha: 0.4,
                                                ),
                                        );
                                      }),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      review.comment,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.bodyText,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
