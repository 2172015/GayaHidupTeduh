/// Bagian identitas utama pengguna terpusat yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/user/user_profile.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

class ProfileHeaderCard extends DefaultSection {
  final UserProfile profile;
  final VoidCallback onEditPressed;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
    required this.onEditPressed,
  }) : super(
         padding: const EdgeInsets.fromLTRB(24, 4, 24, 22),
         showBottomDivider: true,
       );

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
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
              if (profile.email.isNotEmpty)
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
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onEditPressed,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.pureWhite,
              foregroundColor: AppColors.forestGreen,
              minimumSize: const Size(180, 42),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              side: BorderSide(
                color: AppColors.forestGreen.withValues(alpha: 0.4),
                width: 1.4,
              ),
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
