/// Kartu profil singkat dan pilihan slot jam konselor yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user/user_profile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/profile_avatar.dart';

class CounselorCard extends DefaultCard {
  final UserProfile counselor;
  final DateTime selectedDate;
  final Set<String> selectedTimeSlots;
  final bool isLockedByOtherCounselor;
  final ValueChanged<String> onTimeSlotTapped;
  final VoidCallback onViewProfileTapped;

  const CounselorCard({
    super.key,
    required this.counselor,
    required this.selectedDate,
    required this.selectedTimeSlots,
    this.isLockedByOtherCounselor = false,
    required this.onTimeSlotTapped,
    required this.onViewProfileTapped,
    super.margin,
  }) : super(
         backgroundColor: isLockedByOtherCounselor
             ? const Color(0xFFE4E2DC)
             : AppColors.pureWhite,
         borderRadius: 20,
         padding: const EdgeInsets.all(16),
       );

  @override
  Widget buildCardBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = counselor.counselorDetail!;
    final availableSlots = detail.availableTimeSlotsForDate(selectedDate);

    return Opacity(
      opacity: isLockedByOtherCounselor ? 0.62 : 1.0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              ProfileAvatar(
                avatarAsset: counselor.avatarAsset,
                size: 76,
                borderWidth: 0.5,
                onTap: onViewProfileTapped,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppColors.forestGreen,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${detail.rating}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onViewProfileTapped,
                child: Text(
                  context.tr('booking_lihat_profil'),
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.forestGreen,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),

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
                        style: textTheme.titleMedium,
                      ),
                    ),
                    if (counselor.isVerifiedCounselor) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 17,
                        color: Color(0xFF1D9BF0),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  detail.specialty.isNotEmpty &&
                          detail.specialty != detail.professionTitle
                      ? '${detail.professionTitle} • ${detail.specialty}'
                      : detail.professionTitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 10),

                if (availableSlots.isEmpty)
                  Text(
                    context.tr('booking_slot_kosong_ringkas'),
                    style: textTheme.labelSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: AppColors.mutedText,
                    ),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: availableSlots.map((slot) {
                      final isSelected = selectedTimeSlots.contains(slot);
                      final isInactive = isLockedByOtherCounselor;

                      return Pill(
                        label: slot,
                        backgroundColor: isInactive
                            ? AppColors.offWhite
                            : isSelected
                            ? AppColors.sageGreen
                            : AppColors.pureWhite,
                        foregroundColor: isInactive
                            ? AppColors.mutedText
                            : AppColors.forestGreen,
                        borderColor: isInactive
                            ? const Color(0xFFBDBDBD).withValues(alpha: 0.5)
                            : isSelected
                            ? AppColors.sageGreen.withValues(alpha: 0.6)
                            : AppColors.forestGreen.withValues(alpha: 0.3),
                        borderRadius: 14,
                        fontSize: 12,
                        fontWeight: !isInactive && isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        onTap: isInactive ? null : () => onTimeSlotTapped(slot),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    detail.formattedFeePerSession,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
