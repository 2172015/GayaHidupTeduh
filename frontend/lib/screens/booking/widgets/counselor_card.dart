/// Kartu profil singkat dan pilihan slot jam konselor yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counselor.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/common/pill.dart';
import '../../../widgets/common/profile_avatar.dart';

/// Menampilkan kartu informasi [Counselor] beserta pilihan slot jam yang memenuhi
/// batas waktu minimal +24 jam serta pembatasan 1 konselor per checkout.
class CounselorCard extends DefaultCard {
  /// Data konselor yang ditampilkan.
  final Counselor counselor;

  /// Tanggal jadwal sesi yang sedang dilihat.
  final DateTime selectedDate;

  /// Daftar jam yang sudah dipilih di keranjang pada [selectedDate].
  final Set<String> selectedTimeSlots;

  /// Menandakan keranjang sudah berisi slot dari konselor lain sehingga kartu
  /// dan seluruh slot waktunya tampil dalam kondisi tidak aktif (*inactive*).
  final bool isLockedByOtherCounselor;

  /// Callback saat slot jam diketuk.
  final ValueChanged<String> onTimeSlotTapped;

  /// Callback saat pengguna mengetuk profil konselor.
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
    final availableSlots = counselor.availableTimeSlotsForDate(selectedDate);

    return Opacity(
      opacity: isLockedByOtherCounselor ? 0.62 : 1.0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kolom Kiri: Avatar, Rating, View Profile
          Column(
            children: [
              ProfileAvatar(
                avatarAsset: counselor.avatarAsset,
                size: 76,
                borderWidth: 1.5,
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
                    '${counselor.rating}',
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
                  'View Profile',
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

          // Kolom Kanan: Nama, Role, Spesialisasi, Slot Jam, Harga
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(counselor.name, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${counselor.role} • ${counselor.specialty}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 10),

                if (availableSlots.isEmpty)
                  Text(
                    'Tidak ada slot tersedia (< 24 jam sebelum sesi)',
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
                      final isBooked = counselor.isSlotBooked(slot);
                      final isSelected = selectedTimeSlots.contains(slot);
                      final isInactive = isBooked || isLockedByOtherCounselor;

                      return Opacity(
                        opacity: isBooked ? 0.55 : 1.0,
                        child: Pill(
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
                              ? const Color(0xFFBDBDBD)
                              : isSelected
                              ? AppColors.sageGreen
                              : AppColors.forestGreen,
                          borderRadius: 14,
                          fontSize: 12,
                          fontWeight: !isInactive && isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          onTap: isInactive
                              ? null
                              : () => onTimeSlotTapped(slot),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    counselor.formattedFeePerSession,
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
