/// Kartu ringkasan satu sesi konseling yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/display/profile_avatar.dart';

/// Menampilkan kartu satu sesi konseling dengan [ProfileAvatar], jadwal sesi,
/// serta lencana status [Pill].
class CounselingSessionCard extends DefaultCard {
  /// Data pemesanan sesi konseling yang ditampilkan.
  final CounselingBooking booking;

  const CounselingSessionCard({
    super.key,
    required this.booking,
    required VoidCallback super.onTap,
    super.margin,
  }) : super(
         backgroundColor: AppColors.pureWhite,
         borderRadius: 18,
         padding: const EdgeInsets.all(14),
       );

  @override
  Widget buildCardBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final slot = booking.primaryItem;
    final counselor = slot.counselor;
    final detail = counselor.counselorDetail;
    final status = booking.status;

    return Row(
      children: [
        ProfileAvatar(
          avatarAsset: counselor.avatarAsset,
          size: 56,
          borderWidth: 1.5,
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
                      style: textTheme.titleMedium?.copyWith(fontSize: 16.5),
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
                detail?.professionTitle ?? counselor.role.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColors.forestGreen.withValues(alpha: 0.75),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            slot.formattedShortDateTime,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.bodyText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Pill(
                    label: status.label,
                    backgroundColor: status.backgroundColor,
                    foregroundColor: status.textColor,
                    borderRadius: 12,
                    fontSize: 11.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
