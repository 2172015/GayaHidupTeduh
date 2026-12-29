/// Kartu ringkasan satu sesi konseling yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../services/mailbox_service.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/display/profile_avatar.dart';

class CounselingSessionCard extends DefaultCard {
  final CounselingBooking booking;
  final int unreadMailCount;

  const CounselingSessionCard({
    super.key,
    required this.booking,
    this.unreadMailCount = 0,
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
    // final detail = counselor.counselorDetail;
    final status = booking.status;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileAvatar(
          avatarAsset: counselor.avatarAsset,
          size: 56,
          borderWidth: 0.5,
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
              const SizedBox(height: 8),
              // Text(
              //   detail?.professionTitle ?? counselor.role.displayName,
              //   maxLines: 1,
              //   overflow: TextOverflow.ellipsis,
              //   style: textTheme.bodySmall?.copyWith(
              //     color: AppColors.mutedText,
              //   ),
              // ),
              // const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.forestGreen.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        slot.formattedShortDateTime,
                        maxLines: 1,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.bottomRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (unreadMailCount > 0)
                      Pill(
                        icon: Icons.mark_email_unread_rounded,
                        label: MailboxService.formatUnreadBadge(
                          unreadMailCount,
                        ),
                        backgroundColor: AppColors.errorRed,
                        foregroundColor: AppColors.pureWhite,
                        borderRadius: 12,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                      ),
                    Pill(
                      label: status.localizedLabel(context),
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}
