/// Section daftar satu halaman cerita diary yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/diary/diary.dart';
import '../../../models/diary/diary_detail.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/sections/default_section.dart';

/// Bagian item halaman cerita selebar layar pada [DiaryArchiveScreen].
class DiaryItemSection extends DefaultSection {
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
              AppDateFormatter.formatShortDate(
                diary.createdAt,
                context: context,
              ),
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.forestGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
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
    return Pill(
      label: detail.aspect.shortLabel,
      backgroundColor: detail.isFilled ? AppColors.sand : AppColors.lightGray,
      foregroundColor: AppColors.bodyText,
      borderRadius: 12,
      fontSize: 11.5,
      centerContent: !isScrollable,
      padding: EdgeInsets.symmetric(
        horizontal: isScrollable ? 12 : 4,
        vertical: 5,
      ),
    );
  }
}
