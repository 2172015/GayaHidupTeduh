/// Komponen hero section profil konselor dan status sesi yang mewarisi [DefaultHeroSection].
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/display/profile_avatar.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../counseling/client/widgets/counseling_status_pill.dart';

class CounselorSessionHeader extends DefaultHeroSection {
  final CounselingBooking booking;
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
         title: booking.primaryItem.counselor.fullName,
         subtitle:
             booking.primaryItem.counselor.counselorDetail?.professionTitle ??
             booking.primaryItem.counselor.role.displayName,
         statusPills: [
           CounselingStatusPill(
             status: booking.status,
             fontWeight: FontWeight.w700,
           ),
           if (showSessionIdBadge)
             Pill(
               label: AppI18n.t(
                 'mail_session_id',
                 params: {'id': booking.sessionId},
               ),
               backgroundColor: AppColors.pureWhite.withValues(alpha: 0.16),
               foregroundColor: AppColors.pureWhite,
             ),
         ],
       );
}
