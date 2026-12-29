/// Bagian identitas profil konselor (nama, verifikasi, profesi, username/email, bio, & tombol ubah).
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../widgets/display/pill.dart';

class CounselorIdentitySection extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onEditProfile;

  const CounselorIdentitySection({
    super.key,
    required this.profile,
    required this.onEditProfile,
  });

  String get _professionSubtitle {
    final detail = profile.counselorDetail;
    if (detail == null) return '';
    final prof = detail.professionTitle.trim();
    final spec = detail.specialty.trim();
    if (spec.isEmpty || spec.toLowerCase() == prof.toLowerCase()) {
      return prof;
    }
    return '$prof • $spec';
  }

  String get _bioText {
    final detailBio = profile.counselorDetail?.bio.trim() ?? '';
    return detailBio.isNotEmpty ? detailBio : profile.bio!.trim();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final professionLine = _professionSubtitle;
    final bioText = _bioText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  profile.fullName,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium,
                ),
              ),
              if (profile.isVerifiedCounselor) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  size: 22,
                  color: Color(0xFF1D9BF0),
                ),
              ],
            ],
          ),
          if (professionLine.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              professionLine,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Pill(
                label: '@${profile.username}',
                backgroundColor: AppColors.softMint,
                foregroundColor: AppColors.forestGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
              if (profile.email.trim().isNotEmpty)
                Pill(
                  icon: Icons.mail_outline_rounded,
                  label: profile.email,
                  backgroundColor: AppColors.pureWhite,
                  foregroundColor: AppColors.mutedText,
                  borderColor: AppColors.forestGreen.withValues(alpha: 0.2),
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
            ],
          ),
          if (bioText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              bioText,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.bodyText,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onEditProfile,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.pureWhite,
              foregroundColor: AppColors.forestGreen,
              minimumSize: const Size(180, 42),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              side: const BorderSide(color: AppColors.forestGreen, width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: Text(context.tr('profil_ubah_tombol')),
          ),
        ],
      ),
    );
  }
}
