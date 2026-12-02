/// Komponen hero section profil konselor dan status sesi yang mewarisi [DefaultHeroSection].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counseling_booking.dart';
import '../../../widgets/common/pill.dart';
import '../../../widgets/common/profile_avatar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../counseling/widgets/counseling_status_pill.dart';

/// Bagian kepala halaman (*hero section*) yang menampilkan [ProfileAvatar] konselor,
/// nama, peran, lencana [CounselingStatusPill], serta nomor sesi opsional.
class CounselorSessionHeader extends DefaultHeroSection {
  /// Data pemesanan sesi konseling yang ditampilkan.
  final CounselingBooking booking;

  /// Menampilkan [Pill] nomor sesi di samping status sesi.
  final bool showSessionIdBadge;

  CounselorSessionHeader({
    super.key,
    required this.booking,
    this.showSessionIdBadge = true,
    super.backgroundColor = AppColors.forestGreen,
    super.metadataItems = const [],
    super.extraContent,
    super.padding,
    super.showBottomDivider = false,
  }) : super(
         leading: ProfileAvatar(
           avatarAsset: booking.primaryItem.counselor.avatarAsset,
           size: 62,
           borderColor: AppColors.sageGreen,
           borderWidth: 2,
         ),
         title: booking.primaryItem.counselor.name,
         subtitle: booking.primaryItem.counselor.role,
         statusPills: [
           CounselingStatusPill(
             status: booking.status,
             fontWeight: FontWeight.w700,
           ),
           if (showSessionIdBadge)
             Pill(
               label: 'Session ID: ${booking.sessionId}',
               backgroundColor: AppColors.pureWhite.withValues(alpha: 0.16),
               foregroundColor: AppColors.pureWhite,
             ),
         ],
       );
}
