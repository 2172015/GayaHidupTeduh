/// Kartu ringkasan sesi konseling dari sudut pandang konselor.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counseling_booking.dart';
import '../../../models/counseling_session_status.dart';
import '../../../models/user_profile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/common/pill.dart';
import '../../../widgets/common/profile_avatar.dart';

class CounselorSessionCard extends StatelessWidget {
  final CounselingBooking booking;
  final UserProfile? clientProfile;
  final VoidCallback onTapDetail;
  final VoidCallback onTapMail;

  const CounselorSessionCard({
    super.key,
    required this.booking,
    this.clientProfile,
    required this.onTapDetail,
    required this.onTapMail,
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
    final clientName = clientProfile?.fullName ?? 'Klien #${booking.userId}';
    final clientAvatar =
        clientProfile?.avatarAsset ?? 'assets/images/profilepicture/male_1.jpg';
    final initialMessage = booking.counselorMessages[slot.counselor.id];
    final (statusLabel, badgeBg, badgeFg) = _statusBadge(booking.status);

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      onTap: onTapDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProfileAvatar(
                avatarAsset: clientAvatar,
                size: 48,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.sessionId,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Pill(
                label: statusLabel,
                backgroundColor: badgeBg,
                foregroundColor: badgeFg,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: AppColors.forestGreen,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${slot.formattedDateOnly} • ${slot.timeSlot}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (initialMessage != null && initialMessage.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Catatan awal klien: "$initialMessage"',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.bodyText,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTapMail,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.forestGreen,
                    side: const BorderSide(color: AppColors.forestGreen),
                    minimumSize: const Size(0, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.mail_outline_rounded, size: 17),
                  label: const Text('Pesan'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onTapDetail,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Lihat Klien'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
