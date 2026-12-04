/// Pemilih foto profil (Kamera/Galeri) dan avatar preset menggunakan [ProfileAvatar].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/user/user_gender.dart';
import '../../../widgets/display/profile_avatar.dart';

/// Lencana ikon kamera melingkar sebagai penanda bahwa foto profil dapat diketuk.
class AvatarCameraBadge extends StatelessWidget {
  /// Diameter lencana kamera.
  final double size;

  const AvatarCameraBadge({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.warmIvory, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.camera_alt_rounded,
        size: size * 0.50,
        color: AppColors.pureWhite,
      ),
    );
  }
}

/// Menampilkan *bottom sheet* pilihan sumber foto profil (Kamera atau Galeri).
///
/// Sementara integrasi native Android belum dihubungkan, kedua opsi akan
/// menerapkan nilai [ProfileAvatar.customIconPrefix] agar menampilkan ikon pengguna.
Future<void> showAvatarPhotoSourceSheet(
  BuildContext context, {
  required ValueChanged<String> onPhotoSelected,
}) async {
  final textTheme = Theme.of(context).textTheme;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(0, 16, 0, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text('Ubah Foto Profil', style: textTheme.titleMedium),
            ),
            Divider(
              height: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.12),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.forestGreen,
                  size: 20,
                ),
              ),
              title: Text(
                'Ambil Foto (Kamera)',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Gunakan kamera perangkat untuk foto baru',
                style: textTheme.labelSmall,
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                onPhotoSelected(ProfileAvatar.customIconPrefix);
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.forestGreen,
                  size: 20,
                ),
              ),
              title: Text(
                'Pilih dari Galeri',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Unggah foto dari penyimpanan perangkat',
                style: textTheme.labelSmall,
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                onPhotoSelected(ProfileAvatar.customIconPrefix);
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Menampilkan pratinjau avatar aktif dengan lencana kamera (ketuk untuk
/// Kamera/Galeri) serta deretan preset avatar berdasarkan gender.
class AvatarPresetSelector extends StatelessWidget {
  final UserGender selectedGender;
  final String selectedAvatarAsset;
  final ValueChanged<String> onAvatarSelected;

  const AvatarPresetSelector({
    super.key,
    required this.selectedGender,
    required this.selectedAvatarAsset,
    required this.onAvatarSelected,
  });

  static const List<String> malePresets = [
    'assets/images/profilepicture/male_1.jpg',
    'assets/images/profilepicture/male_2.jpg',
  ];

  static const List<String> femalePresets = [
    'assets/images/profilepicture/female_1.jpg',
    'assets/images/profilepicture/female_2.jpg',
  ];

  List<String> get _availablePresets {
    switch (selectedGender) {
      case UserGender.male:
        return malePresets;
      case UserGender.female:
        return femalePresets;
      case UserGender.preferNotToSay:
        return [...malePresets, ...femalePresets];
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presets = _availablePresets;

    return Column(
      children: [
        ProfileAvatar(
          avatarAsset: selectedAvatarAsset,
          size: 110,
          borderColor: AppColors.warmIvory,
          borderWidth: 3.5,
          badge: const AvatarCameraBadge(size: 34),
          onTap: () => showAvatarPhotoSourceSheet(
            context,
            onPhotoSelected: onAvatarSelected,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Ketuk foto untuk Kamera/Galeri, atau pilih preset',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: presets.map((assetPath) {
            final isSelected = selectedAvatarAsset == assetPath;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.forestGreen
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ProfileAvatar(
                avatarAsset: assetPath,
                size: 52,
                borderWidth: 1,
                onTap: () => onAvatarSelected(assetPath),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
