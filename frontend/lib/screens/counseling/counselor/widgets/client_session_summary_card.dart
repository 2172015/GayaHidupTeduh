/// Kartu ringkasan profil klien, jadwal sesi, tautan meeting, dan aksi utama.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../models/counseling/counseling_session_status.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../services/mailbox_service.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/display/profile_avatar.dart';

class ClientSessionSummaryCard extends StatelessWidget {
  final CounselingBooking booking;
  final UserProfile? clientProfile;
  final int clientStreak;
  final int unreadMailCount;
  final VoidCallback onEditMeetLink;
  final VoidCallback onOpenMail;
  final VoidCallback onMarkCompleted;

  const ClientSessionSummaryCard({
    super.key,
    required this.booking,
    required this.clientProfile,
    required this.clientStreak,
    this.unreadMailCount = 0,
    required this.onEditMeetLink,
    required this.onOpenMail,
    required this.onMarkCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final slot = booking.primaryItem;
    final status = booking.status;
    final canOpenMail =
        status == CounselingSessionStatus.scheduled ||
        status == CounselingSessionStatus.completed;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
      child: DefaultCard(
        backgroundColor: AppColors.pureWhite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Profil Klien & Badge Status
            Row(
              children: [
                ProfileAvatar(
                  avatarAsset:
                      clientProfile?.avatarAsset ??
                      'assets/images/profilepicture/male_1.jpg',
                  size: 56,
                  borderWidth: 2,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clientProfile?.fullName ??
                            '${context.tr('konselor_klien_label')} #${booking.userId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr(
                          'konselor_streak_label',
                          params: {
                            'username': clientProfile?.username ?? 'client',
                            'days': clientStreak,
                          },
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Pill(
                  label: status.localizedLabel(context),
                  backgroundColor: status.backgroundColor,
                  foregroundColor: status.textColor,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pill Tanggal & Jam
            Pill(
              icon: Icons.calendar_today_rounded,
              label:
                  '${AppDateFormatter.formatShortDate(slot.date, context: context)} • ${slot.timeSlot}',
              backgroundColor: AppColors.softMint,
              foregroundColor: AppColors.forestGreen,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 10),

            // Area Link Meeting Sesi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.forestGreen.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.videocam_outlined,
                    size: 20,
                    color: booking.hasMeetLink
                        ? AppColors.forestGreen
                        : AppColors.mutedText,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      booking.hasMeetLink
                          ? booking.meetLink
                          : context.tr('konselor_link_belum_ada'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: booking.hasMeetLink
                            ? AppColors.forestGreen
                            : AppColors.mutedText,
                        fontWeight: booking.hasMeetLink
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onEditMeetLink,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Text(
                        context.tr(
                          booking.hasMeetLink
                              ? 'konselor_link_ubah'
                              : 'konselor_link_tambah',
                        ),
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Baris Tombol Aksi
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: canOpenMail ? onOpenMail : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.forestGreen,
                      side: BorderSide(
                        color: canOpenMail
                            ? AppColors.forestGreen
                            : AppColors.forestGreen.withValues(alpha: 0.25),
                      ),
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(21),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.mail_outline_rounded, size: 17),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            context.tr('konselor_tombol_chat_klien'),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                        if (canOpenMail && unreadMailCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorRed,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              MailboxService.formatUnreadBadge(unreadMailCount),
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (status == CounselingSessionStatus.scheduled) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onMarkCompleted,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(21),
                        ),
                      ),
                      child: Text(
                        context.tr('konselor_tombol_selesaikan'),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
