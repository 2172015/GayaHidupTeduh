/// Kartu ringkasan profil klien, jadwal sesi, tautan meeting, dan aksi utama.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../models/counseling/counseling_session_status.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/display/profile_avatar.dart';

class ClientSessionSummaryCard extends StatelessWidget {
  final CounselingBooking booking;
  final UserProfile? clientProfile;
  final int clientStreak;
  final VoidCallback onEditMeetLink;
  final VoidCallback onOpenMail;
  final VoidCallback onMarkCompleted;

  const ClientSessionSummaryCard({
    super.key,
    required this.booking,
    required this.clientProfile,
    required this.clientStreak,
    required this.onEditMeetLink,
    required this.onOpenMail,
    required this.onMarkCompleted,
  });

  (String, Color, Color) _statusBadge(CounselingSessionStatus status) {
    switch (status) {
      case CounselingSessionStatus.scheduled:
        return ('Terjadwal', AppColors.softMint, AppColors.forestGreen);
      case CounselingSessionStatus.completed:
        return (
          'Selesai',
          const Color(0xFFE9D8A6).withValues(alpha: 0.55),
          const Color(0xFF7A5C22),
        );
      case CounselingSessionStatus.pendingPayment:
        return (
          'Menunggu Bayar',
          AppColors.lightGray.withValues(alpha: 0.6),
          AppColors.mutedText,
        );
      case CounselingSessionStatus.cancelled:
        return (
          'Dibatalkan',
          AppColors.errorRed.withValues(alpha: 0.12),
          AppColors.errorRed,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final slot = booking.primaryItem;
    final (statusLabel, badgeBg, badgeFg) = _statusBadge(booking.status);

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
                        clientProfile?.fullName ?? 'Klien #${booking.userId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${clientProfile?.username ?? 'client'} • Streak $clientStreak hari',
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
                  label: statusLabel,
                  backgroundColor: badgeBg,
                  foregroundColor: badgeFg,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pill Tanggal & Jam
            Pill(
              icon: Icons.calendar_today_rounded,
              label: '${slot.formattedDateOnly} • ${slot.timeSlot}',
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
                      booking.hasMeetLink ? booking.meetLink : 'Link belum ada',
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
                        booking.hasMeetLink ? 'Ubah' : '+ Tambah',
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
                  child: OutlinedButton.icon(
                    onPressed: onOpenMail,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.forestGreen,
                      side: const BorderSide(color: AppColors.forestGreen),
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(21),
                      ),
                    ),
                    icon: const Icon(Icons.mail_outline_rounded, size: 17),
                    label: const Text(
                      'Chat Klien',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13.5),
                    ),
                  ),
                ),
                if (booking.status == CounselingSessionStatus.scheduled) ...[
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
                      child: const Text(
                        'Selesaikan',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5),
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
