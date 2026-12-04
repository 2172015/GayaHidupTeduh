/// Kartu pratinjau diary 5 aspek milik klien untuk dibaca konselor.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/diary/diary.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

class ClientDiaryPreviewCard extends StatelessWidget {
  final Diary diary;

  const ClientDiaryPreviewCard({super.key, required this.diary});

  void _showFullDiarySheet(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filledDetails = diary.details.where((d) => d.isFilled).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 14),
                Text(diary.title, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  diary.formattedCreatedDate,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.55,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: filledDetails.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final detail = filledDetails[index];
                      return DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  detail.aspect.icon,
                                  size: 18,
                                  color: AppColors.forestGreen,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  detail.aspect.title,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              detail.content ?? '',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filledDetails = diary.details.where((d) => d.isFilled).toList();
    final firstExcerpt = filledDetails.isNotEmpty
        ? filledDetails.first.content!
        : 'Tidak ada catatan teks.';

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      onTap: () => _showFullDiarySheet(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  diary.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                diary.formattedCreatedDate,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            firstExcerpt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: filledDetails.map((d) {
              return Pill(
                label: d.aspect.shortLabel,
                backgroundColor: AppColors.softMint.withValues(alpha: 0.65),
                foregroundColor: AppColors.forestGreen,
                fontSize: 10.5,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
