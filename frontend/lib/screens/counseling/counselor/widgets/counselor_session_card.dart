/// Kartu sesi konseling klien pada portal konselor dengan pengingat tindak lanjut
/// serta tata letak tanggal dan waktu bertingkat yang jelas.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../models/counseling/counseling_session_status.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/display/profile_avatar.dart';

/// Model kecil untuk item pengingat pada [CounselorSessionCard].
class CounselorSessionReminder {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const CounselorSessionReminder({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });
}

class CounselorSessionCard extends StatelessWidget {
  final CounselingBooking booking;
  final UserProfile? clientProfile;
  final List<CounselorSessionReminder> reminders;
  final VoidCallback onTapDetail;
  final VoidCallback onTapMail;

  const CounselorSessionCard({
    super.key,
    required this.booking,
    this.clientProfile,
    this.reminders = const [],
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
    final (statusLabel, badgeBg, badgeFg) = _statusBadge(booking.status);

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      onTap: onTapDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Profil Klien & Status Sesi
          Row(
            children: [
              ProfileAvatar(
                avatarAsset:
                    clientProfile?.avatarAsset ??
                    'assets/images/profilepicture/male_1.jpg',
                size: 50,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clientProfile?.fullName ?? 'Klien #${booking.userId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '#${booking.sessionId}',
                      style: textTheme.labelSmall?.copyWith(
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

          // Daftar Pengingat Tindak Lanjut (jika ada)
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: reminders.asMap().entries.map((entry) {
                final isLast = entry.key == reminders.length - 1;
                final r = entry.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: r.backgroundColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(r.icon, size: 16, color: r.foregroundColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            r.label,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: r.foregroundColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 12),

          // Box Tanggal (Atas) & Waktu (Bawah) dengan Teks Lebih Besar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.forestGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        slot.formattedDateOnly,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: AppColors.forestGreen.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${slot.timeSlot} WIB',
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tombol Aksi
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTapMail,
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
                    'Pesan',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onTapDetail,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(21),
                    ),
                  ),
                  child: const Text(
                    'Lihat Klien',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
