/// Section daftar satu halaman cerita diary yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/diary.dart';
import '../../../models/diary_detail.dart';
import '../../../widgets/sections/default_section.dart';

/// Bagian item halaman cerita selebar layar pada [DiaryScreen] dan [DiaryArchiveScreen].
class DiaryItemSection extends DefaultSection {
  /// Data halaman [Diary] beserta daftar [DiaryDetail]-nya.
  final Diary diary;

  const DiaryItemSection({
    super.key,
    required this.diary,
    required VoidCallback super.onTap,
    super.isEnabled,
    super.showTopDivider = false,
    super.showBottomDivider = true,
  }) : super(
         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
         dividerHorizontalPadding: 0,
       );

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = diary.details;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Baris 1: Judul Cerita (1 baris seragam) & Tanggal Dibuat
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                diary.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              diary.formattedCreatedDate,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.forestGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Baris 2: Waktu Pembaruan Terakhir
        Text(
          'Last update: ${diary.formattedUpdatedDate}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: 12),

        // Baris 3: Pill Status Aspek (<= 5 tersebar penuh, > 5 scroll horizontal)
        _buildAspectChipsRow(details),
      ],
    );
  }

  Widget _buildAspectChipsRow(List<DiaryDetail> details) {
    if (details.isEmpty) return const SizedBox.shrink();

    if (details.length <= 5) {
      return Row(
        children: List.generate(details.length, (index) {
          final detail = details[index];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == details.length - 1 ? 0 : 6,
              ),
              child: _buildAspectChip(detail, isScrollable: false),
            ),
          );
        }),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(details.length, (index) {
          final detail = details[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == details.length - 1 ? 0 : 6,
            ),
            child: _buildAspectChip(detail, isScrollable: true),
          );
        }),
      ),
    );
  }

  Widget _buildAspectChip(DiaryDetail detail, {required bool isScrollable}) {
    final isFilled = detail.isFilled;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isScrollable ? 12 : 4,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isFilled ? AppColors.sand : AppColors.lightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        detail.aspect.shortLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.bodyText,
        ),
      ),
    );
  }
}
